using System;
using System.Collections.Concurrent;
using System.Collections.Generic;
using System.Diagnostics;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;

namespace Sahtecilik.Services
{
    // ═══════════════════════════════════════════════════════════════════════
    //  RESULT MODELS
    // ═══════════════════════════════════════════════════════════════════════

    /// <summary>
    /// Tek bir metriğin ham değeri + bu metriğin manipülasyon şüphesine katkısı.
    /// </summary>
    public class MetricResult
    {
        public string Name { get; set; }
        public double RawScore { get; set; }   // 0-100: yüksek = sağlıklı
        public double ManipContrib { get; set; }   // 0-1: bu metriğin nihai risk skoruna katkısı
        public double Weight { get; set; }   // ağırlık katsayısı
        public string Interpretation { get; set; }   // insan okunabilir açıklama
    }

    /// <summary>
    /// Bölge tipi sınıflandırma sabitleri (adli analiz için).
    /// </summary>
    public static class ForensicRegionType
    {
        public const string CopyMove = "Kopyala-Yapistir";
        public const string PastedText = "Yapistirilan Metin";
        public const string RecompressedRegion = "Yeniden Sikistirilmis";
        public const string ArtificialSmoothing = "Yapay Duzelme";
        public const string InconsistentEdge = "Tutarsiz Kenar";
        public const string ClonedArea = "Klonlanmis Alan";
        public const string SuspiciousTexture = "Süpheli Doku";
        public const string ScannerNoise = "Tarayici Gürültüsü (Normal)";
        public const string NormalCompression = "JPEG Sikistirma (Normal)";
    }

    public class SuspiciousRegion
    {
        public int X { get; set; }
        public int Y { get; set; }
        public int Width { get; set; }
        public int Height { get; set; }
        public string Label { get; set; }
        public string RegionType { get; set; }
        public double RiskScore { get; set; }   // 0-100: yüksek = daha riskli
        public double Confidence { get; set; }   // 0-100: tespite olan güven
        public string HeatmapColor { get; set; }   // CSS rgba
        public bool IsFalsePositive { get; set; }   // normal artefakt olarak sınıflandı
    }

    public class OcrBlock
    {
        public string Text { get; set; }
        public double Confidence { get; set; }
        public int X { get; set; }
        public int Y { get; set; }
        public int Width { get; set; }
        public int Height { get; set; }
    }

    /// <summary>
    /// Sayfa bazlı tam analiz sonucu.
    /// </summary>
    public class PageAnalysisResult
    {
        // Ham metrikler (geriye dönük uyumluluk)
        public double SharpnessScore { get; set; }
        public double BlurScore { get; set; }
        public double NoiseScore { get; set; }
        public double ContrastScore { get; set; }
        public double EdgeDensityScore { get; set; }
        public double CompressionArtifact { get; set; }
        public double ResamplingScore { get; set; }

        // Confidence Engine çıktıları
        public double PageRiskScore { get; set; }   // 0-100, yüksek = riskli
        public double OverallRiskScore { get; set; }   // aynı, frontend uyumu için alias
        public double ConfidenceLevel { get; set; }   // 0 until statistical calibration is available
        public double ManipulationProb { get; set; }   // Legacy field: heuristic suspicion index, not a probability
        public string RiskBadge { get; set; }   // success/warning/danger
        public string RiskLabel { get; set; }   // insan okunabilir etiket

        // Detay
        public List<MetricResult> Metrics { get; set; } = new List<MetricResult>();
        public List<string> Findings { get; set; } = new List<string>();
        public List<SuspiciousRegion> SuspiciousRegions { get; set; } = new List<SuspiciousRegion>();
        public List<OcrBlock> OcrBlocks { get; set; } = new List<OcrBlock>();
        public List<HeatmapCell> Heatmap { get; set; } = new List<HeatmapCell>();

        // ML/ONNX altyapı için feature vector
        public double[] FeatureVector { get; set; }

        // Performans
        public long AnalysisDurationMs { get; set; }
    }

    /// <summary>
    /// Isı haritası hücresi (frontend Canvas overlay için).
    /// </summary>
    public class HeatmapCell
    {
        public int X { get; set; }
        public int Y { get; set; }
        public int W { get; set; }
        public int H { get; set; }
        public double Risk { get; set; }  // 0-1
        public string Color { get; set; }  // CSS rgba
    }

    // ═══════════════════════════════════════════════════════════════════════
    //  NORMAL ARTEFACT PROFILE  (False-Positive Azaltma için referans)
    // ═══════════════════════════════════════════════════════════════════════

    internal static class NormalArtefactProfile
    {
        // Tarayıcı/faks/düşük DPI görüntülerinde beklenen değer aralıkları.
        public static readonly (double Min, double Max) AcceptableSharpness = (15, 100);
        public static readonly (double Min, double Max) AcceptableNoise = (25, 100);
        public static readonly (double Min, double Max) AcceptableCompression = (20, 100);
        public static readonly (double Min, double Max) AcceptableResampling = (20, 100);

        public const int MultiMetricAlarmThreshold = 3;
        public const double SingleMetricAlarmMargin = 0.30;
    }

    // ═══════════════════════════════════════════════════════════════════════
    //  ANA SERVİS
    // ═══════════════════════════════════════════════════════════════════════

    /// <summary>
    /// Adli belge analiz motoru.
    /// Multi-pass, confidence tabanlı, false-positive azaltmalı, heatmap destekli.
    /// Thread-safe, CancellationToken destekli, GDI leak-free.
    /// </summary>
    public class ImageAnalysisService
    {
        private const int FastPassSize = 256;
        private const int DeepPassSize = 512;
        private const int HeatGridN = 12;

        /// <summary>
        /// İki geçişli (fast + deep) analizi async olarak çalıştırır.
        /// </summary>
        public Task<PageAnalysisResult> AnalyzeAsync(Bitmap source, CancellationToken ct = default)
        {
            if (source == null) throw new ArgumentNullException(nameof(source));
            return Task.Run(() => RunMultiPassAnalysis(source, ct), ct);
        }

        private PageAnalysisResult RunMultiPassAnalysis(Bitmap source, CancellationToken ct)
        {
            var sw = Stopwatch.StartNew();
            var result = new PageAnalysisResult();

            // Geçiş 1: Hızlı tarama
            float[,,] fastPx;
            using (var fast = Normalize(source, FastPassSize, FastPassSize))
                fastPx = ExtractPixels(fast);

            ct.ThrowIfCancellationRequested();

            var fastMetrics = ComputeAllMetrics(fastPx, ct);

            // Geçiş 2: Derin analiz (sadece gerekirse)
            bool needsDeep = NeedsDeepAnalysis(fastMetrics);
            float[,,] deepPx;
            if (needsDeep)
            {
                ct.ThrowIfCancellationRequested();
                using (var deep = Normalize(source, DeepPassSize, DeepPassSize))
                    deepPx = ExtractPixels(deep);
            }
            else
            {
                deepPx = fastPx;
            }

            ct.ThrowIfCancellationRequested();

            ApplyMetricsToResult(result, fastMetrics);

            var (pageRisk, confidence, manipProb) = ComputeConfidenceRisk(fastMetrics);
            result.PageRiskScore = pageRisk;
            result.OverallRiskScore = pageRisk;
            result.ConfidenceLevel = confidence;
            result.ManipulationProb = manipProb;

            (result.RiskBadge, result.RiskLabel) = ClassifyRisk(pageRisk, manipProb);

            ct.ThrowIfCancellationRequested();
            result.SuspiciousRegions = DetectAndClassifyRegions(deepPx, source.Width, source.Height, ct);
            result.Heatmap = BuildHeatmap(deepPx, source.Width, source.Height);
            result.OcrBlocks = DetectTextRegions(deepPx, source.Width, source.Height);
            result.Findings = BuildFindings(result, fastMetrics);
            result.FeatureVector = BuildFeatureVector(fastMetrics, result);
            result.Metrics = fastMetrics;
            result.AnalysisDurationMs = sw.ElapsedMilliseconds;

            return result;
        }

        #region Metric Computations

        private List<MetricResult> ComputeAllMetrics(float[,,] px, CancellationToken ct)
        {
            var bag = new ConcurrentBag<MetricResult>();
            var actions = new Action[]
            {
                () => bag.Add(MetricSharpness(px)),
                () => bag.Add(MetricNoise(px)),
                () => bag.Add(MetricContrast(px)),
                () => bag.Add(MetricEdgeDensity(px)),
                () => bag.Add(MetricCompression(px)),
                () => bag.Add(MetricResampling(px)),
                () => bag.Add(MetricLocalVarianceUniformity(px)),
                () => bag.Add(MetricEdgeConsistency(px)),
            };

            Parallel.ForEach(actions, new ParallelOptions { CancellationToken = ct }, action => action());
            return bag.ToList();
        }

        private MetricResult MetricSharpness(float[,,] px)
        {
            int h = px.GetLength(0), w = px.GetLength(1);
            double sumSq = 0;
            int n = 0;
            for (int y = 1; y < h - 1; y++)
                for (int x = 1; x < w - 1; x++)
                {
                    float g = Lum(px, y, x);
                    float lap = 4 * g - Lum(px, y - 1, x) - Lum(px, y + 1, x) - Lum(px, y, x - 1) - Lum(px, y, x + 1);
                    sumSq += lap * lap;
                    n++;
                }
            double variance = n > 0 ? sumSq / n : 0;
            double raw = Clamp(variance / 400.0 * 100.0, 0, 100);
            double contrib = raw < NormalArtefactProfile.AcceptableSharpness.Min
                ? (NormalArtefactProfile.AcceptableSharpness.Min - raw) / 100.0 * 0.5 : 0;
            return new MetricResult
            {
                Name = "Keskinlik (Laplacian)",
                RawScore = raw,
                ManipContrib = contrib,
                Weight = 0.10,
                Interpretation = raw >= 60 ? "Normal keskinlik"
                               : raw >= 30 ? "Düsük keskinlik (tarayici veya düsük DPI - normal olabilir)"
                               : "Cok düsük — ciddi bulaniklik"
            };
        }

        private MetricResult MetricNoise(float[,,] px)
        {
            int h = px.GetLength(0), w = px.GetLength(1);
            double diff = 0;
            int n = 0;
            for (int y = 1; y < h - 1; y++)
                for (int x = 1; x < w - 1; x++)
                {
                    float g = Lum(px, y, x);
                    float mean4 = (Lum(px, y - 1, x) + Lum(px, y + 1, x) + Lum(px, y, x - 1) + Lum(px, y, x + 1)) / 4f;
                    diff += Math.Abs(g - mean4);
                    n++;
                }
            double rawNoise = n > 0 ? diff / n : 0;
            double raw = Clamp(100.0 - rawNoise * 700.0, 0, 100);
            double contrib = 0;
            if (raw < 30) contrib = (30 - raw) / 100.0 * 0.8;
            else if (raw > 92) contrib = (raw - 92) / 100.0 * 0.6;
            return new MetricResult
            {
                Name = "Gürültü Profili",
                RawScore = raw,
                ManipContrib = contrib,
                Weight = 0.15,
                Interpretation = raw >= 45 && raw <= 90 ? "Normal gürültü profili (tarayici/faks normal)"
                               : raw < 45 ? "Yüksek gürültü — isleme izleri"
                               : "Gürültüsüz düzlük — yapay smoothing?"
            };
        }

        private MetricResult MetricContrast(float[,,] px)
        {
            int h = px.GetLength(0), w = px.GetLength(1);
            float min = 1f, max = 0f;
            for (int y = 0; y < h; y++)
                for (int x = 0; x < w; x++)
                {
                    float l = Lum(px, y, x);
                    if (l < min) min = l;
                    if (l > max) max = l;
                }
            double raw = Clamp((max - min) * 100.0, 0, 100);
            return new MetricResult
            {
                Name = "Kontrast Araligi",
                RawScore = raw,
                ManipContrib = raw < 20 ? (20 - raw) / 100.0 * 0.4 : 0,
                Weight = 0.08,
                Interpretation = raw >= 50 ? "Yeterli kontrast" : "Düsük kontrast (grayscale/eski belge normal olabilir)"
            };
        }

        private MetricResult MetricEdgeDensity(float[,,] px)
        {
            int h = px.GetLength(0), w = px.GetLength(1);
            double cnt = 0;
            for (int y = 1; y < h - 1; y++)
                for (int x = 1; x < w - 1; x++)
                {
                    float gx = Lum(px, y, x + 1) - Lum(px, y, x - 1);
                    float gy = Lum(px, y + 1, x) - Lum(px, y - 1, x);
                    if (Math.Sqrt(gx * gx + gy * gy) > 0.07) cnt++;
                }
            double raw = Clamp(cnt / ((h - 2.0) * (w - 2.0)) * 300.0, 0, 100);
            return new MetricResult
            {
                Name = "Kenar Yogunlugu",
                RawScore = raw,
                ManipContrib = raw < 10 ? (10 - raw) / 100.0 * 0.3 : 0,
                Weight = 0.12,
                Interpretation = raw >= 20 ? "Normal kenar yapisi" : "Cok az kenar — düz/bos sayfa veya asiri blur"
            };
        }

        private MetricResult MetricCompression(float[,,] px)
        {
            int h = px.GetLength(0), w = px.GetLength(1);
            double bd = 0;
            int n = 0;
            for (int y = 8; y < h; y += 8)
                for (int x = 1; x < w - 1; x++)
                {
                    bd += Math.Abs(Lum(px, y, x) - Lum(px, y - 1, x));
                    n++;
                }
            double raw = Clamp(100.0 - (n > 0 ? bd / n : 0) * 1200.0, 0, 100);
            double contrib = raw < NormalArtefactProfile.AcceptableCompression.Min
                ? (NormalArtefactProfile.AcceptableCompression.Min - raw) / 100.0 * 0.7 : 0;
            return new MetricResult
            {
                Name = "JPEG Sikistirma Sagligi",
                RawScore = raw,
                ManipContrib = contrib,
                Weight = 0.20,
                Interpretation = raw >= 40 ? "Normal JPEG sikistirma (tek nesil)"
                               : "Agir blok artefakti — çok kez yeniden kaydedilmis veya bölgesel müdahale"
            };
        }

        private MetricResult MetricResampling(float[,,] px)
        {
            int h = px.GetLength(0), w = px.GetLength(1);
            double hD = 0, vD = 0;
            for (int y = 2; y < h - 2; y++)
                for (int x = 2; x < w - 2; x++)
                {
                    float g = Lum(px, y, x);
                    hD += Math.Abs(g - (Lum(px, y, x - 2) + Lum(px, y, x + 2)) / 2f);
                    vD += Math.Abs(g - (Lum(px, y - 2, x) + Lum(px, y + 2, x)) / 2f);
                }
            double raw = Clamp(100.0 - (hD + vD) / (2.0 * (h - 4) * (w - 4)) * 500.0, 0, 100);
            double contrib = raw < NormalArtefactProfile.AcceptableResampling.Min
                ? (NormalArtefactProfile.AcceptableResampling.Min - raw) / 100.0 * 0.9 : 0;
            return new MetricResult
            {
                Name = "Yeniden Örnekleme",
                RawScore = raw,
                ManipContrib = contrib,
                Weight = 0.20,
                Interpretation = raw >= 40 ? "Yeniden örnekleme izi yok"
                               : "Periorik interpolasyon deseni — ölcekleme/birlestirme izleri"
            };
        }

        private MetricResult MetricLocalVarianceUniformity(float[,,] px)
        {
            int h = px.GetLength(0), w = px.GetLength(1);
            int bs = 16;
            var variances = new List<double>();
            for (int by = 0; by < h - bs; by += bs)
                for (int bx = 0; bx < w - bs; bx += bs)
                {
                    double s = 0, ss = 0;
                    int n = 0;
                    for (int y = by; y < by + bs; y++)
                        for (int x = bx; x < bx + bs; x++)
                        {
                            double l = Lum(px, y, x);
                            s += l;
                            ss += l * l;
                            n++;
                        }
                    if (n > 0)
                    {
                        double m = s / n;
                        variances.Add(ss / n - m * m);
                    }
                }
            if (variances.Count < 2) return new MetricResult { Name = "Lokal Varyans", RawScore = 50, Weight = 0.08 };
            double mean = variances.Average();
            double stddev = Math.Sqrt(variances.Average(v => (v - mean) * (v - mean)));
            double cv = mean > 0.0001 ? stddev / mean : 0;
            double raw = Clamp(cv * 200.0, 0, 100);
            return new MetricResult
            {
                Name = "Lokal Varyans Düzenliligi",
                RawScore = raw,
                ManipContrib = raw < 15 ? (15 - raw) / 100.0 * 0.85 : 0,
                Weight = 0.08,
                Interpretation = raw >= 20 ? "Normal heterojen doku"
                               : "Asiri düzenli bloklar — klonlama/copy-paste süphesi"
            };
        }

        private MetricResult MetricEdgeConsistency(float[,,] px)
        {
            int h = px.GetLength(0), w = px.GetLength(1);
            var angles = new List<double>();
            for (int y = 2; y < h - 2; y += 4)
                for (int x = 2; x < w - 2; x += 4)
                {
                    float gx = Lum(px, y, x + 1) - Lum(px, y, x - 1);
                    float gy = Lum(px, y + 1, x) - Lum(px, y - 1, x);
                    float mag = (float)Math.Sqrt(gx * gx + gy * gy);
                    if (mag > 0.05) angles.Add(Math.Atan2(gy, gx));
                }
            if (angles.Count < 10) return new MetricResult { Name = "Kenar Tutarliligi", RawScore = 60, Weight = 0.07 };
            double meanA = angles.Average();
            double stdA = Math.Sqrt(angles.Average(a => (a - meanA) * (a - meanA)));
            double raw = Clamp(stdA / Math.PI * 100.0, 0, 100);
            return new MetricResult
            {
                Name = "Kenar Yönü Tutarliligi",
                RawScore = raw,
                ManipContrib = raw < 20 ? (20 - raw) / 100.0 * 0.6 : 0,
                Weight = 0.07,
                Interpretation = raw >= 30 ? "Dogal kenar dagilimi"
                               : "Tek yönlü kenar yigini — yapay ekleme olabilir"
            };
        }

        #endregion

        #region Confidence Engine

        private (double pageRisk, double confidence, double manipProb) ComputeConfidenceRisk(List<MetricResult> metrics)
        {
            double totalContrib = metrics.Sum(m => m.ManipContrib * m.Weight);
            double totalWeight = metrics.Sum(m => m.Weight);
            double weightedContrib = totalWeight > 0 ? totalContrib / totalWeight : 0;

            int deviatingMetrics = metrics.Count(m => m.ManipContrib > 0.1);

            double correlationMultiplier;
            if (deviatingMetrics == 0) correlationMultiplier = 0.0;
            else if (deviatingMetrics == 1) correlationMultiplier = 0.3;
            else if (deviatingMetrics == 2) correlationMultiplier = 0.65;
            else if (deviatingMetrics == 3) correlationMultiplier = 0.85;
            else correlationMultiplier = 1.0;

            double rawRisk = Clamp(weightedContrib * 200.0, 0, 100);
            double pageRisk = Clamp(rawRisk * correlationMultiplier, 0, 100);

            // No labelled validation corpus or calibration model is shipped with this engine.
            // Do not present image contrast as a statistical confidence estimate.
            double confidence = 0;

            bool hasResamplingSignal = metrics.Any(m => m.Name.Contains("Örnekleme") && m.ManipContrib > 0.25);
            bool hasCompressionSignal = metrics.Any(m => m.Name.Contains("Sikistirma") && m.ManipContrib > 0.3);
            bool hasCloneSignal = metrics.Any(m => m.Name.Contains("Varyans") && m.ManipContrib > 0.3);
            int hardSignals = (hasResamplingSignal ? 1 : 0) + (hasCompressionSignal ? 1 : 0) + (hasCloneSignal ? 1 : 0);
            double manipBonus = hardSignals * 10.0;
            double manipProb = Clamp(pageRisk * 0.8 + manipBonus, 0, 100);

            return (pageRisk, confidence, manipProb);
        }

        #endregion

        #region Region Detection

        private bool NeedsDeepAnalysis(List<MetricResult> metrics) => metrics.Count(m => m.ManipContrib > 0.1) >= 2;

        private List<SuspiciousRegion> DetectAndClassifyRegions(float[,,] px, int origW, int origH, CancellationToken ct)
        {
            var regions = new ConcurrentBag<SuspiciousRegion>();
            int h = px.GetLength(0), w = px.GetLength(1);
            int grid = 10;
            int bh = h / grid, bw = w / grid;
            if (bh < 2 || bw < 2) return new List<SuspiciousRegion>();

            float sx = (float)origW / w, sy = (float)origH / h;

            Parallel.For(0, grid, new ParallelOptions { CancellationToken = ct }, by =>
            {
                for (int bx = 0; bx < grid; bx++)
                {
                    var (_, variance, edgeDens, compArt) = ComputeBlockStats(px, by * bh, bx * bw, bh, bw);
                    double stddev = Math.Sqrt(variance);

                    string rType = null;
                    double riskScore = 0;
                    double conf = 0;
                    bool isFP = false;

                    if (stddev < 0.018 && edgeDens < 0.03)
                    {
                        rType = variance < 0.005 ? ForensicRegionType.CopyMove : ForensicRegionType.ArtificialSmoothing;
                        riskScore = 70 + (0.018 - stddev) * 1500;
                        conf = 75;
                    }
                    else if (compArt > 0.06 && edgeDens > 0.15)
                    {
                        rType = ForensicRegionType.RecompressedRegion;
                        riskScore = 55 + compArt * 200;
                        conf = 65;
                    }
                    else if (stddev > 0.18 && edgeDens < 0.05)
                    {
                        rType = ForensicRegionType.ScannerNoise;
                        riskScore = 20;
                        conf = 80;
                        isFP = true;
                    }
                    else if (edgeDens > 0.25 && stddev < 0.04)
                    {
                        rType = ForensicRegionType.PastedText;
                        riskScore = 65;
                        conf = 60;
                    }

                    if (rType != null)
                    {
                        riskScore = Clamp(riskScore, 0, 100);
                        string color = BuildHeatColor(riskScore / 100.0, isFP);
                        regions.Add(new SuspiciousRegion
                        {
                            X = (int)(bx * bw * sx),
                            Y = (int)(by * bh * sy),
                            Width = (int)(bw * sx),
                            Height = (int)(bh * sy),
                            Label = rType,
                            RegionType = rType,
                            RiskScore = riskScore,
                            Confidence = conf,
                            HeatmapColor = color,
                            IsFalsePositive = isFP
                        });
                    }
                }
            });

            return regions.Where(r => !r.IsFalsePositive).OrderByDescending(r => r.RiskScore).ToList();
        }

        private List<HeatmapCell> BuildHeatmap(float[,,] px, int origW, int origH)
        {
            var cells = new List<HeatmapCell>();
            int h = px.GetLength(0), w = px.GetLength(1);
            int bh = Math.Max(1, h / HeatGridN), bw = Math.Max(1, w / HeatGridN);
            float sx = (float)origW / w, sy = (float)origH / h;

            for (int by = 0; by < HeatGridN; by++)
                for (int bx = 0; bx < HeatGridN; bx++)
                {
                    var (_, variance, edgeDens, compArt) = ComputeBlockStats(px, by * bh, bx * bw, bh, bw);
                    double stddev = Math.Sqrt(variance);

                    double blockRisk = 0;
                    if (stddev < 0.02) blockRisk += 0.40;
                    if (compArt > 0.05) blockRisk += 0.35;
                    if (edgeDens > 0.20 && stddev < 0.04) blockRisk += 0.25;
                    blockRisk = Clamp(blockRisk, 0, 1);

                    cells.Add(new HeatmapCell
                    {
                        X = (int)(bx * bw * sx),
                        Y = (int)(by * bh * sy),
                        W = (int)(bw * sx),
                        H = (int)(bh * sy),
                        Risk = blockRisk,
                        Color = BuildHeatColor(blockRisk, false)
                    });
                }
            return cells;
        }

        private List<OcrBlock> DetectTextRegions(float[,,] px, int origW, int origH)
        {
            var blocks = new List<OcrBlock>();
            int h = px.GetLength(0), w = px.GetLength(1);
            float scaleX = (float)origW / w, scaleY = (float)origH / h;
            int stripeH = Math.Max(1, h / 20);

            for (int row = 0; row < 20; row++)
            {
                int yS = row * stripeH, yE = Math.Min(yS + stripeH, h);
                double edges = 0;
                int total = 0;
                for (int y = yS + 1; y < yE - 1; y++)
                    for (int x = 1; x < w - 1; x++)
                    {
                        float gx = Lum(px, y, x + 1) - Lum(px, y, x - 1);
                        float gy = Lum(px, y + 1, x) - Lum(px, y - 1, x);
                        if (Math.Sqrt(gx * gx + gy * gy) > 0.10) edges++;
                        total++;
                    }
                double density = total > 0 ? edges / total : 0;
                if (density > 0.07)
                {
                    blocks.Add(new OcrBlock
                    {
                        Text = "[Metin Bolgesi ~Satir " + (row + 1) + "]",
                        Confidence = Clamp(density * 450, 40, 95),
                        X = 0,
                        Y = (int)(yS * scaleY),
                        Width = origW,
                        Height = (int)(stripeH * scaleY)
                    });
                }
            }
            return blocks;
        }

        #endregion

        #region Helpers

        private List<string> BuildFindings(PageAnalysisResult r, List<MetricResult> metrics)
        {
            var findings = new List<string>();
            int deviating = metrics.Count(m => m.ManipContrib > 0.1);

            if (deviating == 0)
            {
                findings.Add("Tüm metrikler normal aralikta — belirgin manipülasyon sinyali yok.");
                return findings;
            }

            foreach (var m in metrics.Where(x => x.ManipContrib > 0.1).OrderByDescending(x => x.ManipContrib))
                findings.Add(m.Interpretation + " [Katki: " + (m.ManipContrib * 100).ToString("F0") + "%]");

            if (deviating < NormalArtefactProfile.MultiMetricAlarmThreshold)
                findings.Add("NOT: Sapan metrik sayisi (" + deviating + ") esik alti — yüksek ihtimalle normal tarayici/JPEG artefakti.");

            if (r.SuspiciousRegions.Count > 0)
                findings.Add(r.SuspiciousRegions.Count + " bölge anomali sinifi aldi: "
                    + string.Join(", ", r.SuspiciousRegions.Select(x => x.RegionType).Distinct()));

            if (r.ManipulationProb > 60)
                findings.Add("UYARI: Heuristik manipülasyon şüphe puanı yüksek (" + r.ManipulationProb.ToString("F1") + "/100) — bu değer kalibre edilmiş olasılık değildir; fiziksel inceleme önerilir.");

            return findings;
        }

        private double[] BuildFeatureVector(List<MetricResult> metrics, PageAnalysisResult r)
        {
            return new[]
            {
                metrics.FirstOrDefault(m => m.Name.Contains("Laplacian"))?.RawScore / 100.0 ?? 0,
                metrics.FirstOrDefault(m => m.Name.Contains("Gürültü"))?.RawScore / 100.0 ?? 0,
                metrics.FirstOrDefault(m => m.Name.Contains("Kontrast"))?.RawScore / 100.0 ?? 0,
                metrics.FirstOrDefault(m => m.Name.Contains("Kenar Yog"))?.RawScore / 100.0 ?? 0,
                metrics.FirstOrDefault(m => m.Name.Contains("Sikistirma"))?.RawScore / 100.0 ?? 0,
                metrics.FirstOrDefault(m => m.Name.Contains("Örnekleme"))?.RawScore / 100.0 ?? 0,
                metrics.FirstOrDefault(m => m.Name.Contains("Varyans"))?.RawScore / 100.0 ?? 0,
                metrics.FirstOrDefault(m => m.Name.Contains("Tutarlilik"))?.RawScore / 100.0 ?? 0,
                r.PageRiskScore / 100.0,
                r.ConfidenceLevel / 100.0,
                r.ManipulationProb / 100.0,
                (double)r.SuspiciousRegions.Count / 20.0
            };
        }

        private (double mean, double variance, double edgeDens, double compArt) ComputeBlockStats(float[,,] px, int y0, int x0, int bh, int bw)
        {
            int h = px.GetLength(0), w = px.GetLength(1);
            double s = 0, ss = 0;
            int n = 0;
            double edgeCnt = 0, compDiff = 0;
            int ec = 0;

            for (int y = y0; y < Math.Min(y0 + bh, h); y++)
                for (int x = x0; x < Math.Min(x0 + bw, w); x++)
                {
                    float l = Lum(px, y, x);
                    s += l;
                    ss += l * l;
                    n++;
                    if (y > y0 + 1 && x > x0 + 1 && y < h - 1 && x < w - 1)
                    {
                        float gx = Lum(px, y, x + 1) - Lum(px, y, x - 1);
                        float gy = Lum(px, y + 1, x) - Lum(px, y - 1, x);
                        if (Math.Sqrt(gx * gx + gy * gy) > 0.07) edgeCnt++;
                        ec++;
                        if ((y - y0) % 8 == 0)
                            compDiff += Math.Abs(l - Lum(px, y - 1, x));
                    }
                }
            double mn = n > 0 ? s / n : 0;
            double vr = n > 0 ? ss / n - mn * mn : 0;
            double ed = ec > 0 ? edgeCnt / ec : 0;
            double ca = ec > 0 ? compDiff / ec : 0;
            return (mn, Math.Max(0, vr), ed, ca);
        }

        private (string badge, string label) ClassifyRisk(double pageRisk, double manipProb)
        {
            if (pageRisk >= 65 && manipProb >= 50) return ("danger", "Yüksek Risk — Fiziksel Inceleme Onerilir");
            if (pageRisk >= 40 || manipProb >= 30) return ("warning", "Orta Risk — Dikkatli Incelensin");
            return ("success", "Düsük Risk — Normal");
        }

        private void ApplyMetricsToResult(PageAnalysisResult r, List<MetricResult> metrics)
        {
            r.SharpnessScore = metrics.FirstOrDefault(m => m.Name.Contains("Laplacian"))?.RawScore ?? 0;
            r.BlurScore = 100 - r.SharpnessScore;
            r.NoiseScore = metrics.FirstOrDefault(m => m.Name.Contains("Gürültü"))?.RawScore ?? 0;
            r.ContrastScore = metrics.FirstOrDefault(m => m.Name.Contains("Kontrast"))?.RawScore ?? 0;
            r.EdgeDensityScore = metrics.FirstOrDefault(m => m.Name.Contains("Kenar Yog"))?.RawScore ?? 0;
            r.CompressionArtifact = metrics.FirstOrDefault(m => m.Name.Contains("Sikistirma"))?.RawScore ?? 0;
            r.ResamplingScore = metrics.FirstOrDefault(m => m.Name.Contains("Örnekleme"))?.RawScore ?? 0;
        }

        private string BuildHeatColor(double risk, bool isFP)
        {
            if (isFP) return "rgba(34,197,94,0.25)";
            if (risk < 0.3) return "rgba(34,197,94,0.20)";
            if (risk < 0.6) return "rgba(234,179,8,0.30)";
            if (risk < 0.80) return "rgba(249,115,22,0.40)";
            return "rgba(239,68,68,0.50)";
        }

        private static float[,,] ExtractPixels(Bitmap bmp)
        {
            int h = bmp.Height, w = bmp.Width;
            var px = new float[h, w, 3];
            var data = bmp.LockBits(new Rectangle(0, 0, w, h), ImageLockMode.ReadOnly, PixelFormat.Format24bppRgb);
            try
            {
                unsafe
                {
                    byte* ptr = (byte*)data.Scan0;
                    int stride = data.Stride;
                    for (int y = 0; y < h; y++)
                    {
                        byte* row = ptr + y * stride;
                        for (int x = 0; x < w; x++)
                        {
                            px[y, x, 2] = row[x * 3] / 255f;     // R
                            px[y, x, 1] = row[x * 3 + 1] / 255f; // G
                            px[y, x, 0] = row[x * 3 + 2] / 255f; // B
                        }
                    }
                }
            }
            finally
            {
                bmp.UnlockBits(data);
            }
            return px;
        }

        private static float Lum(float[,,] px, int y, int x)
            => 0.299f * px[y, x, 0] + 0.587f * px[y, x, 1] + 0.114f * px[y, x, 2];

        private static Bitmap Normalize(Bitmap src, int width, int height)
        {
            var bmp = new Bitmap(width, height, PixelFormat.Format24bppRgb);
            using (var g = Graphics.FromImage(bmp))
            {
                var c1 = src.GetPixel(0, 0);
                var c2 = src.GetPixel(src.Width - 1, 0);
                var c3 = src.GetPixel(0, src.Height - 1);
                var c4 = src.GetPixel(src.Width - 1, src.Height - 1);
                var background = Color.FromArgb(
                    (c1.R + c2.R + c3.R + c4.R) / 4,
                    (c1.G + c2.G + c3.G + c4.G) / 4,
                    (c1.B + c2.B + c3.B + c4.B) / 4);
                g.Clear(background);
                g.InterpolationMode = InterpolationMode.HighQualityBicubic;
                g.PixelOffsetMode = PixelOffsetMode.HighQuality;
                double scale = Math.Min((double)width / src.Width, (double)height / src.Height);
                int scaledWidth = Math.Max(1, (int)Math.Round(src.Width * scale));
                int scaledHeight = Math.Max(1, (int)Math.Round(src.Height * scale));
                int x = (width - scaledWidth) / 2;
                int y = (height - scaledHeight) / 2;
                g.DrawImage(src, x, y, scaledWidth, scaledHeight);
            }
            return bmp;
        }

        private static double Clamp(double v, double min, double max) => v < min ? min : v > max ? max : v;

        #endregion
    }
}