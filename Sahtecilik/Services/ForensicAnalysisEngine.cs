using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.IO;
using System.Linq;
using Sahtecilik.Models;

namespace Sahtecilik.Services
{
    /// <summary>
    /// Referans ve incelenen görsel çifti üzerinde çoklu adli teknikler (renk, kenar, gürültü,
    /// sıkıştırma artefaktı, yüksek frekans, baskı deseni ve tipografi vekili).
    /// </summary>
    public static class ForensicAnalysisEngine
    {
        private const int WorkSize = 256;
        private const int HistBins = 32;

        /// <summary>
        /// Dosya yollarından görsel çiftini yükleyip analiz eder.
        /// </summary>
        public static List<ForensicTechniqueResult> AnalyzePair(string refPath, string subPath, ImageChannel channel)
        {
            if (string.IsNullOrEmpty(refPath) || string.IsNullOrEmpty(subPath) || !File.Exists(refPath) || !File.Exists(subPath))
                return new List<ForensicTechniqueResult>();

            Bitmap refBmp = null, subBmp = null;
            try
            {
                refBmp = ProtectedReferenceImageService.LoadBitmapSafe(refPath);
                subBmp = ProtectedReferenceImageService.LoadBitmapSafe(subPath);
                return AnalyzeBitmapPair(refBmp, subBmp, channel);
            }
            finally
            {
                refBmp?.Dispose();
                subBmp?.Dispose();
            }
        }

        /// <summary>
        /// Bellekteki kırpılmış görseller üzerinde (ROI) tüm teknikleri çalıştırır.
        /// </summary>
        public static List<ForensicTechniqueResult> AnalyzeBitmapPair(Bitmap refBmp, Bitmap subBmp, ImageChannel channel)
        {
            if (refBmp == null || subBmp == null)
                return new List<ForensicTechniqueResult>();

            using (var refW = NormalizeSquare(refBmp, WorkSize))
            using (var subW = NormalizeSquare(subBmp, WorkSize))
            {
                return RunAllTechniques(refW, subW, channel);
            }
        }

        private static List<ForensicTechniqueResult> RunAllTechniques(Bitmap refW, Bitmap subW, ImageChannel channel)
        {
            var list = new List<ForensicTechniqueResult>
            {
                ColorHistogramAnalysis(refW, subW, channel),
                StructuralSsimAnalysis(refW, subW, channel),
                EdgeGradientAnalysis(refW, subW, channel),
                LaplacianTextureAnalysis(refW, subW, channel),
                BlockinessAnalysis(refW, subW, channel),
                HighFrequencyResidualAnalysis(refW, subW, channel),
                FineStructurePrintAnalysis(refW, subW, channel),
                GridAnisotropyAnalysis(refW, subW, channel),
                NativeMicroprintAnalysis(refW, subW),
                PhotoSplicingAnalysis(refW, subW)
            };

            if (channel == ImageChannel.UV)
                list.Add(UvFluorescencePatternAnalysis(refW, subW));
            if (channel == ImageChannel.IR)
                list.Add(IrAbsorptionPatternAnalysis(refW, subW));

            return list;
        }

        /// <summary>
        /// Görseli en-boy oranını bozmadan belirlenen çalışma boyutuna ortalayarak ölçekler.
        /// Bölge kırpıntılarının (ROI) ve mikrobaskı harflerinin ezilip bozulmasını engeller.
        /// </summary>
        private static Bitmap NormalizePreservingAspect(Bitmap src, int size)
        {
            var bmp = new Bitmap(size, size, PixelFormat.Format24bppRgb);
            using (var g = Graphics.FromImage(bmp))
            {
                var c1 = src.GetPixel(0, 0);
                var c2 = src.GetPixel(src.Width - 1, 0);
                var c3 = src.GetPixel(0, src.Height - 1);
                var c4 = src.GetPixel(src.Width - 1, src.Height - 1);
                g.Clear(Color.FromArgb(
                    (c1.R + c2.R + c3.R + c4.R) / 4,
                    (c1.G + c2.G + c3.G + c4.G) / 4,
                    (c1.B + c2.B + c3.B + c4.B) / 4));
                g.InterpolationMode = InterpolationMode.HighQualityBicubic;
                g.PixelOffsetMode = PixelOffsetMode.HighQuality;
                g.SmoothingMode = SmoothingMode.HighQuality;

                double scale = Math.Min((double)size / src.Width, (double)size / src.Height);
                int scaledW = Math.Max(1, (int)Math.Round(src.Width * scale));
                int scaledH = Math.Max(1, (int)Math.Round(src.Height * scale));
                int posX = (size - scaledW) / 2;
                int posY = (size - scaledH) / 2;

                g.DrawImage(src, posX, posY, scaledW, scaledH);
            }
            return bmp;
        }

        private static Bitmap NormalizeSquare(Bitmap src, int size)
        {
            // Keep the historical method name for callers, but do not distort document geometry.
            return NormalizePreservingAspect(src, size);
        }

        #region Teknik Metodlar

        private static ForensicTechniqueResult ColorHistogramAnalysis(Bitmap refB, Bitmap subB, ImageChannel channel)
        {
            var r = new ForensicTechniqueResult
            {
                TechniqueId = "COLOR_HISTOGRAM",
                Title = "Renk dağılımı ve kanal uyumu",
                Description = "RGB histogram benzerliği (Bhattacharyya). Farklı baskı, kağıt veya dijital müdahale sinyali."
            };
            double bc = HistogramBhattacharyyaRgb(refB, subB);
            r.ScorePercent = Math.Round(bc * 100, 1);
            if (bc < 0.92)
                r.Findings.Add($"Renk histogramı referanstan sapıyor (uygunluk %{r.ScorePercent:F1}). Farklı mürekkep, renk profili veya dijital renk düzeltmesi olabilir.");
            if (bc < 0.75)
                r.Findings.Add("Güçlü renk dağılımı farkı — tahrifat veya farklı üretim kaynağı ihtimali yüksek.");
            if (!r.Findings.Any())
                r.Findings.Add("Renk dağılımı referansla tutarlı.");
            return r;
        }

        private static ForensicTechniqueResult StructuralSsimAnalysis(Bitmap refB, Bitmap subB, ImageChannel channel)
        {
            var r = new ForensicTechniqueResult
            {
                TechniqueId = "STRUCTURAL_SSIM",
                Title = "Global yapısal benzerlik göstergesi",
                Description = "Görüntünün tamamından hesaplanan global SSIM-benzeri istatistik. Yerel pencere veya ROI tabanlı tahrifat tespiti değildir."
            };
            double ssim = ComputeSsimGray(refB, subB);
            r.ScorePercent = Math.Round(Math.Max(0, Math.Min(100, ssim * 100)), 1);
            if (ssim < 0.85)
                r.Findings.Add($"Yapısal uyum düşük (SSIM %{r.ScorePercent:F1}). Bölgesel montaj, yeniden sıkıştırma veya netlik farkı düşünülmeli.");
            if (ssim < 0.65)
                r.Findings.Add("Belirgin yapısal bozulma — içerik değişimi veya ağır görüntü işleme olası.");
            if (!r.Findings.Any())
                r.Findings.Add("Yapısal olarak referansla uyumlu.");
            return r;
        }

        private static ForensicTechniqueResult EdgeGradientAnalysis(Bitmap refB, Bitmap subB, ImageChannel channel)
        {
            var r = new ForensicTechniqueResult
            {
                TechniqueId = "EDGE_GRADIENT",
                Title = "Kenar ve çizgi tutarlılığı",
                Description = "Sobel gradyan yoğunluğu — yazı kenarları, güvenlik çizgileri ve baskı keskinliği."
            };
            double mRef = MeanSobelMagnitude(refB);
            double mSub = MeanSobelMagnitude(subB);
            double denom = mRef + mSub + 1e-6;
            double rel = Math.Abs(mRef - mSub) / denom;
            r.ScorePercent = Math.Round(Math.Max(0, 100 - rel * 120), 1);
            if (rel > 0.18)
                r.Findings.Add($"Kenar yoğunluğu farklı (referans ort. {mRef:F1}, incelenen {mSub:F1}). Farklı çözünürlük, baskı kalitesi veya dijital keskinleştirme olabilir.");
            if (rel > 0.35)
                r.Findings.Add("Kenar yapısı belirgin şekilde farklı — üst üste yazdırma veya splicing şüphesi.");
            if (!r.Findings.Any())
                r.Findings.Add("Kenar/gradyan profili referansla uyumlu.");
            return r;
        }

        private static ForensicTechniqueResult LaplacianTextureAnalysis(Bitmap refB, Bitmap subB, ImageChannel channel)
        {
            var r = new ForensicTechniqueResult
            {
                TechniqueId = "LAPLACIAN_TEXTURE",
                Title = "Doku ve gürültü (Laplacian varyans)",
                Description = "Kağıt fiber, baskı rasteri ve yerel gürültü seviyesi; düzleştirilmiş veya yeniden örneklenmiş alanlar."
            };
            double vRef = LaplacianVariance(refB);
            double vSub = LaplacianVariance(subB);
            double ratio = vRef > 1e-6 ? vSub / vRef : (vSub > 1e-6 ? 10 : 1);
            double sym = Math.Min(ratio, 1 / Math.Max(ratio, 1e-6));
            r.ScorePercent = Math.Round(Math.Min(100, sym * 100), 1);
            if (sym < 0.65)
                r.Findings.Add($"Doku/gürültü karakteri farklı (Laplacian varyans oranı {ratio:F2}). Alan bazlı bulanıklık, yeniden JPEG veya farklı tarama olabilir.");
            if (sym < 0.45)
                r.Findings.Add("Güçlü doku uyumsuzluğu — kopyala-yapıştır veya ayrı kaynak birleştirme ihtimali.");
            if (!r.Findings.Any())
                r.Findings.Add("Doku ve yerel gürültü referansla uyumlu.");
            return r;
        }

        private static ForensicTechniqueResult BlockinessAnalysis(Bitmap refB, Bitmap subB, ImageChannel channel)
        {
            var r = new ForensicTechniqueResult
            {
                TechniqueId = "BLOCK_ARTIFACT",
                Title = "Blok / sıkıştırma artefaktı",
                Description = "8×8 blok bazlı parlaklık varyans dağılımı — JPEG benzeri blok sınırları veya düşük kalite yeniden kayıt."
            };
            double sRef = BlockVarianceStd(refB, 8);
            double sSub = BlockVarianceStd(subB, 8);
            double rel = Math.Abs(sRef - sSub) / (Math.Max(sRef, sSub) + 1e-6);
            r.ScorePercent = Math.Round(Math.Max(0, 100 - rel * 90), 1);
            if (rel > 0.35)
                r.Findings.Add("Blok yapısı referanstan farklı — farklı sıkıştırma seviyesi veya dijital yeniden kayıt.");
            if (rel > 0.55)
                r.Findings.Add("Belirgin blok artefakt farkı — çoklu sıkıştırma veya farklı dijital kaynak güçlü sinyal.");
            if (!r.Findings.Any())
                r.Findings.Add("Blok artefakt profili referansla uyumlu.");
            return r;
        }

        private static ForensicTechniqueResult HighFrequencyResidualAnalysis(Bitmap refB, Bitmap subB, ImageChannel channel)
        {
            var r = new ForensicTechniqueResult
            {
                TechniqueId = "HIGH_FREQ_RESIDUAL",
                Title = "Yüksek frekans / filigran vekili",
                Description = "Düşük geçiren çıkarım sonrası kalan enerji — hafif filigran, güvenlik baskısı ve ince çizgiler."
            };
            double eRef = HighPassEnergy(refB);
            double eSub = HighPassEnergy(subB);
            double rel = Math.Abs(eRef - eSub) / (eRef + eSub + 1e-6);
            r.ScorePercent = Math.Round(Math.Max(0, 100 - rel * 100), 1);
            if (rel > 0.28)
                r.Findings.Add($"İnce detay enerjisi farklı (yüksek frekans oranı). Filigran, mikro yazı veya baskı çözünürlüğü değişmiş olabilir.");
            if (rel > 0.45)
                r.Findings.Add("Yüksek frekans içeriğinde güçlü fark — güvenlik baskısı eksikliği veya görüntü düzleştirme.");
            if (!r.Findings.Any())
                r.Findings.Add("Yüksek frekans içeriği referansla uyumlu.");
            return r;
        }

        private static ForensicTechniqueResult FineStructurePrintAnalysis(Bitmap refB, Bitmap subB, ImageChannel channel)
        {
            var r = new ForensicTechniqueResult
            {
                TechniqueId = "FINE_PRINT_STRUCTURE",
                Title = "İnce baskı ve tipografi vekili",
                Description = "İnce çizgi ve stroke yoğunluğu — mürekkep pütürü, lazer/inkjet farkı, karakter kenarları."
            };
            double dRef = FineLineDensity(refB);
            double dSub = FineLineDensity(subB);
            double rel = Math.Abs(dRef - dSub) / (dRef + dSub + 1e-6);
            r.ScorePercent = Math.Round(Math.Max(0, 100 - rel * 110), 1);
            if (rel > 0.22)
                r.Findings.Add("İnce çizgi yapısı farklı — farklı yazıcı, üst üste baskı veya dijital metin ekleme olası.");
            if (!r.Findings.Any())
                r.Findings.Add("İnce baskı yapısı referansla uyumlu.");
            return r;
        }

        private static ForensicTechniqueResult GridAnisotropyAnalysis(Bitmap refB, Bitmap subB, ImageChannel channel)
        {
            var r = new ForensicTechniqueResult
            {
                TechniqueId = "GRID_ANISOTROPY",
                Title = "Yönsel baskı / tarama düzensizliği",
                Description = "Satır ve sütun yönünde yüksek frekans farkı — tarayıcı kayması, bantlama veya yeniden hizalama."
            };
            double aRef = RowColHighFreqAsymmetry(refB);
            double aSub = RowColHighFreqAsymmetry(subB);
            double rel = Math.Abs(aRef - aSub) / (Math.Max(Math.Abs(aRef), Math.Abs(aSub)) + 1e-6);
            r.ScorePercent = Math.Round(Math.Max(0, 100 - rel * 85), 1);
            if (rel > 0.4)
                r.Findings.Add("Satır/sütun yönsel enerji dengesi referanstan farklı — tarama artefaktı veya görüntü döndürme/ölçekleme.");
            if (!r.Findings.Any())
                r.Findings.Add("Yönsel yapı referansla uyumlu.");
            return r;
        }

        private static ForensicTechniqueResult UvFluorescencePatternAnalysis(Bitmap refB, Bitmap subB)
        {
            var r = new ForensicTechniqueResult
            {
                TechniqueId = "UV_FLUORESCENCE",
                Title = "UV floresans deseni",
                Description = "UV görüntüsünde parlak piksel oranı için heuristik benzerlik göstergesi. Dalga boyu, pozlama ve kamera profili kalibre edilmeden OBA veya floresan mürekkep doğrulaması değildir."
            };
            double br = BrightFraction(refB, 0.55);
            double bs = BrightFraction(subB, 0.55);
            double sim = 100 - Math.Min(100, Math.Abs(br - bs) * 180);
            r.ScorePercent = Math.Round(Math.Max(0, sim), 1);
            if (Math.Abs(br - bs) > 0.08)
                r.Findings.Add($"UV parlak alan oranı farklı (ref %{br * 100:F1}, incelenen %{bs * 100:F1}). Floresan mürekkep eksikliği veya farklı kağıt.");
            if (!r.Findings.Any())
                r.Findings.Add("UV parlaklık vekil ölçümü referansla benzer; floresan özellikler kalibre edilmiş UV kaynağı ve fiziksel kontrolle doğrulanmalıdır.");
            return r;
        }

        private static ForensicTechniqueResult IrAbsorptionPatternAnalysis(Bitmap refB, Bitmap subB)
        {
            var r = new ForensicTechniqueResult
            {
                TechniqueId = "IR_ABSORPTION",
                Title = "IR geçirgenlik deseni",
                Description = "IR görüntüsündeki koyu piksel oranı için heuristik benzerlik göstergesi. Sensör ve dalga boyu kalibrasyonu olmadan IR mürekkep veya güvenlik ipliği doğrulaması değildir."
            };
            double dr = DarkFraction(refB, 0.45);
            double ds = DarkFraction(subB, 0.45);
            double sim = 100 - Math.Min(100, Math.Abs(dr - ds) * 180);
            r.ScorePercent = Math.Round(Math.Max(0, sim), 1);
            if (Math.Abs(dr - ds) > 0.08)
                r.Findings.Add($"IR koyu alan oranı farklı (ref %{dr * 100:F1}, incelenen %{ds * 100:F1}). IR özellikli baskı veya kağıt farkı.");
            if (!r.Findings.Any())
                r.Findings.Add("IR koyuluk vekil ölçümü referansla benzer; IR mürekkep ve güvenlik ipliği fiziksel/kalibre edilmiş incelemeyle doğrulanmalıdır.");
            return r;
        }

        #endregion

        #region Metrik Hesaplamalar

        private static double HistogramBhattacharyyaRgb(Bitmap b1, Bitmap b2)
        {
            var h1r = new int[HistBins]; var h1g = new int[HistBins]; var h1b = new int[HistBins];
            var h2r = new int[HistBins]; var h2g = new int[HistBins]; var h2b = new int[HistBins];
            AccumulateHist(b1, h1r, h1g, h1b);
            AccumulateHist(b2, h2r, h2g, h2b);
            double n1 = b1.Width * (double)b1.Height;
            double n2 = b2.Width * (double)b2.Height;
            double bcR = BhattacharyyaFromHist(h1r, h2r, n1, n2);
            double bcG = BhattacharyyaFromHist(h1g, h2g, n1, n2);
            double bcB = BhattacharyyaFromHist(h1b, h2b, n1, n2);
            return (bcR + bcG + bcB) / 3.0;
        }

        private static void AccumulateHist(Bitmap bmp, int[] hr, int[] hg, int[] hb)
        {
            var data = bmp.LockBits(new Rectangle(0, 0, bmp.Width, bmp.Height), ImageLockMode.ReadOnly, bmp.PixelFormat);
            try
            {
                int bpp = Image.GetPixelFormatSize(bmp.PixelFormat) / 8;
                unsafe
                {
                    byte* p0 = (byte*)data.Scan0;
                    for (int y = 0; y < bmp.Height; y++)
                    {
                        byte* row = p0 + y * data.Stride;
                        for (int x = 0; x < bmp.Width; x++)
                        {
                            byte* p = row + x * bpp;
                            int b = p[0], g = p[1], rr = p[2];
                            hr[Math.Min(HistBins - 1, rr * HistBins / 256)]++;
                            hg[Math.Min(HistBins - 1, g * HistBins / 256)]++;
                            hb[Math.Min(HistBins - 1, b * HistBins / 256)]++;
                        }
                    }
                }
            }
            finally { bmp.UnlockBits(data); }
        }

        private static double BhattacharyyaFromHist(int[] a, int[] b, double n1, double n2)
        {
            double sum = 0;
            for (int i = 0; i < a.Length; i++)
                sum += Math.Sqrt((a[i] / n1) * (b[i] / n2));
            return sum;
        }

        private static double ComputeSsimGray(Bitmap b1, Bitmap b2)
        {
            int n = b1.Width * b1.Height;
            double sumX = 0, sumY = 0, sumX2 = 0, sumY2 = 0, sumXY = 0;
            var d1 = b1.LockBits(new Rectangle(0, 0, b1.Width, b1.Height), ImageLockMode.ReadOnly, b1.PixelFormat);
            var d2 = b2.LockBits(new Rectangle(0, 0, b2.Width, b2.Height), ImageLockMode.ReadOnly, b2.PixelFormat);
            try
            {
                int bpp = 3;
                unsafe
                {
                    byte* p1 = (byte*)d1.Scan0;
                    byte* p2 = (byte*)d2.Scan0;
                    for (int y = 0; y < b1.Height; y++)
                    {
                        byte* r1 = p1 + y * d1.Stride;
                        byte* r2 = p2 + y * d2.Stride;
                        for (int x = 0; x < b1.Width; x++)
                        {
                            double gx = r1[x * bpp + 2] * 0.299 + r1[x * bpp + 1] * 0.587 + r1[x * bpp] * 0.114;
                            double gy = r2[x * bpp + 2] * 0.299 + r2[x * bpp + 1] * 0.587 + r2[x * bpp] * 0.114;
                            sumX += gx; sumY += gy;
                            sumX2 += gx * gx; sumY2 += gy * gy;
                            sumXY += gx * gy;
                        }
                    }
                }
            }
            finally
            {
                b1.UnlockBits(d1);
                b2.UnlockBits(d2);
            }

            double muX = sumX / n, muY = sumY / n;
            double sigmaX2 = sumX2 / n - muX * muX;
            double sigmaY2 = sumY2 / n - muY * muY;
            double sigmaXY = sumXY / n - muX * muY;
            double c1 = 6.5025, c2 = 58.5225;
            double num = (2 * muX * muY + c1) * (2 * sigmaXY + c2);
            double den = (muX * muX + muY * muY + c1) * (sigmaX2 + sigmaY2 + c2);
            if (den < 1e-12) return 1;
            return Math.Max(0, Math.Min(1, num / den));
        }

        private static double MeanSobelMagnitude(Bitmap bmp)
        {
            int w = bmp.Width, h = bmp.Height;
            var gray = new double[w * h];
            FillGray(bmp, gray);
            double sum = 0;
            int cnt = 0;
            for (int y = 1; y < h - 1; y++)
            {
                for (int x = 1; x < w - 1; x++)
                {
                    double gx = -gray[(y - 1) * w + x - 1] - 2 * gray[y * w + x - 1] - gray[(y + 1) * w + x - 1]
                               + gray[(y - 1) * w + x + 1] + 2 * gray[y * w + x + 1] + gray[(y + 1) * w + x + 1];
                    double gy = -gray[(y - 1) * w + x - 1] - 2 * gray[(y - 1) * w + x] - gray[(y - 1) * w + x + 1]
                               + gray[(y + 1) * w + x - 1] + 2 * gray[(y + 1) * w + x] + gray[(y + 1) * w + x + 1];
                    sum += Math.Sqrt(gx * gx + gy * gy);
                    cnt++;
                }
            }
            return cnt > 0 ? sum / cnt : 0;
        }

        private static void FillGray(Bitmap bmp, double[] gray)
        {
            var d = bmp.LockBits(new Rectangle(0, 0, bmp.Width, bmp.Height), ImageLockMode.ReadOnly, bmp.PixelFormat);
            try
            {
                int bpp = 3;
                unsafe
                {
                    byte* p0 = (byte*)d.Scan0;
                    int w = bmp.Width;
                    for (int y = 0; y < bmp.Height; y++)
                    {
                        byte* row = p0 + y * d.Stride;
                        for (int x = 0; x < w; x++)
                        {
                            byte* p = row + x * bpp;
                            gray[y * w + x] = p[2] * 0.299 + p[1] * 0.587 + p[0] * 0.114;
                        }
                    }
                }
            }
            finally { bmp.UnlockBits(d); }
        }

        private static double LaplacianVariance(Bitmap bmp)
        {
            int w = bmp.Width, h = bmp.Height;
            var g = new double[w * h];
            FillGray(bmp, g);
            var lap = new List<double>();
            for (int y = 1; y < h - 1; y++)
            {
                for (int x = 1; x < w - 1; x++)
                {
                    double l = g[(y - 1) * w + x] + g[(y + 1) * w + x] + g[y * w + x - 1] + g[y * w + x + 1]
                              - 4 * g[y * w + x];
                    lap.Add(l);
                }
            }
            if (!lap.Any()) return 0;
            double mean = lap.Average();
            return lap.Sum(v => (v - mean) * (v - mean)) / lap.Count;
        }

        private static double BlockVarianceStd(Bitmap bmp, int block)
        {
            int w = bmp.Width, h = bmp.Height;
            var vars = new List<double>();
            for (int y = 0; y + block <= h; y += block)
            {
                for (int x = 0; x + block <= w; x += block)
                {
                    double sum = 0, sum2 = 0;
                    int n = 0;
                    for (int dy = 0; dy < block; dy++)
                    {
                        for (int dx = 0; dx < block; dx++)
                        {
                            Color c = bmp.GetPixel(x + dx, y + dy);
                            double lum = c.R * 0.299 + c.G * 0.587 + c.B * 0.114;
                            sum += lum;
                            sum2 += lum * lum;
                            n++;
                        }
                    }
                    double mean = sum / n;
                    double var = sum2 / n - mean * mean;
                    vars.Add(Math.Max(0, var));
                }
            }
            if (vars.Count < 2) return 0;
            double m = vars.Average();
            return Math.Sqrt(vars.Sum(v => (v - m) * (v - m)) / vars.Count);
        }

        private static double HighPassEnergy(Bitmap bmp)
        {
            int w = bmp.Width, h = bmp.Height;
            var g = new double[w * h];
            FillGray(bmp, g);
            double sum = 0;
            int n = 0;
            for (int y = 1; y < h - 1; y++)
            {
                for (int x = 1; x < w - 1; x++)
                {
                    double blur = (
                        g[(y - 1) * w + x - 1] + g[(y - 1) * w + x] + g[(y - 1) * w + x + 1]
                        + g[y * w + x - 1] + g[y * w + x] + g[y * w + x + 1]
                        + g[(y + 1) * w + x - 1] + g[(y + 1) * w + x] + g[(y + 1) * w + x + 1]) / 9.0;
                    sum += Math.Abs(g[y * w + x] - blur);
                    n++;
                }
            }
            return n > 0 ? sum / n : 0;
        }

        private static double FineLineDensity(Bitmap bmp)
        {
            int w = bmp.Width, h = bmp.Height;
            var g = new double[w * h];
            FillGray(bmp, g);
            int strong = 0, total = 0;
            for (int y = 1; y < h - 1; y++)
            {
                for (int x = 1; x < w - 1; x++)
                {
                    double gx = Math.Abs(g[y * w + x + 1] - g[y * w + x - 1]);
                    double gy = Math.Abs(g[(y + 1) * w + x] - g[(y - 1) * w + x]);
                    if (gx + gy > 28) strong++;
                    total++;
                }
            }
            return total > 0 ? (double)strong / total : 0;
        }

        private static double RowColHighFreqAsymmetry(Bitmap bmp)
        {
            int w = bmp.Width, h = bmp.Height;
            var g = new double[w * h];
            FillGray(bmp, g);
            double rowE = 0, colE = 0;
            for (int y = 0; y < h; y++)
            {
                for (int x = 1; x < w; x++)
                    rowE += Math.Abs(g[y * w + x] - g[y * w + x - 1]);
            }
            for (int x = 0; x < w; x++)
            {
                for (int y = 1; y < h; y++)
                    colE += Math.Abs(g[y * w + x] - g[(y - 1) * w + x]);
            }
            double denom = rowE + colE + 1e-6;
            return (rowE - colE) / denom;
        }

        private static double BrightFraction(Bitmap bmp, double quantileApprox)
        {
            int w = bmp.Width, h = bmp.Height;
            var vals = new int[w * h];
            var d = bmp.LockBits(new Rectangle(0, 0, w, h), ImageLockMode.ReadOnly, bmp.PixelFormat);
            try
            {
                int bpp = 3;
                unsafe
                {
                    byte* p0 = (byte*)d.Scan0;
                    int i = 0;
                    for (int y = 0; y < h; y++)
                    {
                        byte* row = p0 + y * d.Stride;
                        for (int x = 0; x < w; x++)
                        {
                            byte* p = row + x * bpp;
                            vals[i++] = (p[2] + p[1] + p[0]) / 3;
                        }
                    }
                }
            }
            finally { bmp.UnlockBits(d); }
            Array.Sort(vals);
            int thresh = vals[(int)((vals.Length - 1) * quantileApprox)];
            return vals.Count(v => v >= thresh) / (double)vals.Length;
        }

        private static double DarkFraction(Bitmap bmp, double quantileApprox)
        {
            int w = bmp.Width, h = bmp.Height;
            var vals = new int[w * h];
            var d = bmp.LockBits(new Rectangle(0, 0, w, h), ImageLockMode.ReadOnly, bmp.PixelFormat);
            try
            {
                int bpp = 3;
                unsafe
                {
                    byte* p0 = (byte*)d.Scan0;
                    int i = 0;
                    for (int y = 0; y < h; y++)
                    {
                        byte* row = p0 + y * d.Stride;
                        for (int x = 0; x < w; x++)
                        {
                            byte* p = row + x * bpp;
                            vals[i++] = (p[2] + p[1] + p[0]) / 3;
                        }
                    }
                }
            }
            finally { bmp.UnlockBits(d); }
            Array.Sort(vals);
            int thresh = vals[(int)((vals.Length - 1) * quantileApprox)];
            return vals.Count(v => v <= thresh) / (double)vals.Length;
        }

        private static ForensicTechniqueResult NativeMicroprintAnalysis(Bitmap refB, Bitmap subB)
        {
            var r = new ForensicTechniqueResult
            {
                TechniqueId = "MICROPRINT_SHARPNESS",
                Title = "Genel ince detay keskinliği (mikrobaskı ROI testi değildir)",
                Description = "Tam görüntüdeki kenar keskinliği referansla karşılaştırılır. Ayrılmış mikrobaskı ROI alanını veya karakter okunabilirliğini doğrulamaz."
            };

            double refSharpness = CalculateStrokeSharpness(refB);
            double subSharpness = CalculateStrokeSharpness(subB);

            double ratio = refSharpness > 1e-6 ? subSharpness / refSharpness : 1.0;
            double score = Math.Min(100.0, Math.Max(0.0, (1.0 - Math.Abs(1.0 - ratio) * 0.85) * 100.0));
            r.ScorePercent = Math.Round(score, 1);

            if (ratio < 0.65)
                r.Findings.Add($"Genel kenar keskinliği referanstan belirgin düşük (oran: {ratio:F2}); bu ölçüm tek başına mikrobaskı doğrulaması değildir.");
            else if (ratio > 1.45)
                r.Findings.Add("Aşırı yapay kenar sertliği — dijital keskinleştirme (sharpening) uygulanmış olabilir.");
            else
                r.Findings.Add("Genel ince detay keskinliği referansla uyumlu; mikrobaskı ayrıca bölgesel incelemeyle doğrulanmalıdır.");

            return r;
        }

        private static ForensicTechniqueResult PhotoSplicingAnalysis(Bitmap refB, Bitmap subB)
        {
            var r = new ForensicTechniqueResult
            {
                TechniqueId = "SPLICING_EDGE_DISCONTINUITY",
                Title = "Referansa göre kenar süreksizliği",
                Description = "Görsel çerçevesindeki kenar gradyanı referans ile karşılaştırılır. Bu ölçüm tek başına fotoğraf montajı tespiti değildir."
            };

            double referenceDiscontinuity = CalculateEdgeDiscontinuity(refB);
            double submittedDiscontinuity = CalculateEdgeDiscontinuity(subB);
            double edgeDiscontinuity = Math.Abs(submittedDiscontinuity - referenceDiscontinuity);
            double score = Math.Max(0.0, Math.Min(100.0, 100.0 - edgeDiscontinuity * 120.0));
            r.ScorePercent = Math.Round(score, 1);

            if (edgeDiscontinuity > 0.45)
                r.Findings.Add("Çerçeve kenar gradyanı referanstan farklı; bu bulgu tek başına portre veya fotoğraf montajını kanıtlamaz.");
            else
                r.Findings.Add("Çerçeve kenar gradyanında referansa göre belirgin fark görülmedi; montaj olmadığı sonucunu tek başına desteklemez.");

            return r;
        }

        private static double CalculateStrokeSharpness(Bitmap bmp)
        {
            int w = bmp.Width, h = bmp.Height;
            var g = new double[w * h];
            FillGray(bmp, g);

            var gradMagnitudes = new List<double>(w * h / 4);
            for (int y = 1; y < h - 1; y += 2)
            {
                int yw = y * w;
                for (int x = 1; x < w - 1; x += 2)
                {
                    double gx = g[yw + x + 1] - g[yw + x - 1];
                    double gy = g[(y + 1) * w + x] - g[(y - 1) * w + x];
                    double mag = Math.Sqrt(gx * gx + gy * gy);
                    if (mag > 15) gradMagnitudes.Add(mag);
                }
            }

            if (gradMagnitudes.Count == 0) return 0;
            gradMagnitudes.Sort();
            // En keskin %20'lik kenarların ortalama dikliği
            int topCount = Math.Max(1, (int)(gradMagnitudes.Count * 0.2));
            double sum = 0;
            for (int i = gradMagnitudes.Count - topCount; i < gradMagnitudes.Count; i++)
                sum += gradMagnitudes[i];

            return sum / topCount;
        }

        private static double CalculateEdgeDiscontinuity(Bitmap bmp)
        {
            int w = bmp.Width, h = bmp.Height;
            var g = new double[w * h];
            FillGray(bmp, g);

            // Çerçeve kenarlarındaki ani renk/gradyan sıçramalarını ölç
            double borderGradSum = 0;
            int borderPixelCount = 0;

            int margin = Math.Max(2, Math.Min(w, h) / 15);

            for (int y = margin; y < h - margin; y++)
            {
                double leftGrad = Math.Abs(g[y * w + margin] - g[y * w + margin - 2]);
                double rightGrad = Math.Abs(g[y * w + w - margin] - g[y * w + w - margin + 2]);
                borderGradSum += leftGrad + rightGrad;
                borderPixelCount += 2;
            }

            for (int x = margin; x < w - margin; x++)
            {
                double topGrad = Math.Abs(g[margin * w + x] - g[(margin - 2) * w + x]);
                double bottomGrad = Math.Abs(g[(h - margin) * w + x] - g[(h - margin + 2) * w + x]);
                borderGradSum += topGrad + bottomGrad;
                borderPixelCount += 2;
            }

            double avgBorderGrad = borderPixelCount > 0 ? borderGradSum / borderPixelCount : 0;
            // Normalleştirilmiş süreksizlik oranı (0-1)
            return Math.Min(1.0, avgBorderGrad / 120.0);
        }

        #endregion
    }
}