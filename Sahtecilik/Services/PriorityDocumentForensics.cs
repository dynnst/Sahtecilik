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
    /// Faz-1 öncelikli belge güvenlik teknikleri: filigran, hologram, OVI, güvenlik ipliği, mikrobaskı,
    /// UV kağıt matlığı (UV-dull substrate) ve IR B900 metamerik mürekkep analizleri.
    /// </summary>
    public static class PriorityDocumentForensics
    {
        private const int WorkSize = 256;

        public static List<ForensicTechniqueResult> RunAll(
            string refVis, string subVis,
            string refUv, string subUv,
            string refWatermark, string subWatermark,
            string refMicro, string subMicro)
        {
            return RunAll(refVis, subVis, refUv, subUv, refWatermark, subWatermark, refMicro, subMicro, null, null);
        }

        public static List<ForensicTechniqueResult> RunAll(
            string refVis, string subVis,
            string refUv, string subUv,
            string refWatermark, string subWatermark,
            string refMicro, string subMicro,
            string refIr, string subIr)
        {
            var list = new List<ForensicTechniqueResult>();

            if (PathsOk(refWatermark, subWatermark))
            {
                using (var r = Load(refWatermark))
                using (var s = Load(subWatermark))
                    if (r != null && s != null)
                        list.Add(AnalyzeWatermarkLayer(r, s));
            }
            else
                list.Add(MissingLayerResult("DOC_WATERMARK", "Filigran katmanı yüklenmedi — filigran analizi atlandı."));

            if (PathsOk(refMicro, subMicro))
            {
                using (var r = Load(refMicro))
                using (var s = Load(subMicro))
                    if (r != null && s != null)
                        list.Add(AnalyzeMicroprintLayer(r, s));
            }
            else
                list.Add(MissingLayerResult("DOC_MICROPRINT", "Mikrobaskı katmanı yüklenmedi — mikrobaskı analizi atlandı."));

            if (PathsOk(refVis, subVis))
            {
                using (var r = Load(refVis))
                using (var s = Load(subVis))
                {
                    if (r != null && s != null)
                    {
                        list.Add(AnalyzeHologramProxy(r, s));
                        list.Add(RegionSemanticsForensics.RunSecurityThreadPrioritySummary(r, s));
                    }
                }
            }

            if (PathsOk(refVis, subVis) && PathsOk(refUv, subUv))
            {
                using (var rv = Load(refVis))
                using (var sv = Load(subVis))
                using (var ru = Load(refUv))
                using (var su = Load(subUv))
                {
                    if (rv != null && sv != null && ru != null && su != null)
                        list.Add(AnalyzeOviProxy(rv, sv, ru, su));
                }
            }
            else
                list.Add(MissingLayerResult("DOC_OVI", "OVI analizi için hem VIS hem UV katmanları gerekir."));

            // UV Kağıt Matlığı ve Optik Beyazlatıcı (OBA) Analizi
            if (PathsOk(refUv, subUv))
            {
                using (var ru = Load(refUv))
                using (var su = Load(subUv))
                {
                    if (ru != null && su != null)
                        list.Add(AnalyzeUvDullPaper(ru, su));
                }
            }
            else
                list.Add(MissingLayerResult("DOC_UV_DULL_PAPER", "UV kağıt matlığı analizi için UV katmanı gerekir."));

            // IR Metamerik ve B900 Drop-Out Analizi
            if (PathsOk(refVis, subVis) && PathsOk(refIr, subIr))
            {
                using (var rv = Load(refVis))
                using (var sv = Load(subVis))
                using (var ri = Load(refIr))
                using (var si = Load(subIr))
                {
                    if (rv != null && sv != null && ri != null && si != null)
                        list.Add(AnalyzeIrB900Metamerism(rv, ri, sv, si));
                }
            }
            else if (PathsOk(refIr, subIr))
            {
                list.Add(MissingLayerResult("DOC_IR_METAMERIC_INK", "IR metamerik analiz için hem VIS hem IR katmanları gerekir."));
            }

            return list.Where(x => x != null).ToList();
        }

        public static ForensicTechniqueResult AnalyzeWatermarkLayer(Bitmap refB, Bitmap subB)
        {
            var glossary = DocumentSecurityGlossary.Find("DOC_WATERMARK");
            var t = NewResult("DOC_WATERMARK", glossary);

            using (var rw = Normalize(refB, WorkSize))
            using (var sw = Normalize(subB, WorkSize))
            {
                double ssim = StructuralSimilarity(rw, sw);
                double corr = GrayCorrelation(rw, sw);
                double score = Math.Max(0, Math.Min(100, ssim * 55 + corr * 45));
                t.ScorePercent = Math.Round(score, 1);

                if (score < 55)
                    t.Findings.Add("Filigran deseni referanstan belirgin sapma gösteriyor — sahte kağıt veya dijital müdahale şüphesi.");
                if (corr < 0.72)
                    t.Findings.Add($"Filigran korelasyonu düşük ({corr:F2}) — konum veya yoğunluk kayması olabilir.");
                if (!t.Findings.Any())
                    t.Findings.Add("Filigran katmanı referans belgeyle uyumlu.");
            }

            return t;
        }

        public static ForensicTechniqueResult AnalyzeMicroprintLayer(Bitmap refB, Bitmap subB)
        {
            var glossary = DocumentSecurityGlossary.Find("DOC_MICROPRINT");
            var t = NewResult("DOC_MICROPRINT", glossary);

            using (var rw = Normalize(refB, WorkSize))
            using (var sw = Normalize(subB, WorkSize))
            {
                double hfRef = HighFrequencyEnergy(rw);
                double hfSub = HighFrequencyEnergy(sw);
                double hfRel = Math.Abs(hfRef - hfSub) / (Math.Max(hfRef, hfSub) + 1e-6);
                double edge = EdgeDensitySimilarity(rw, sw);
                double score = Math.Max(0, 100 - hfRel * 70 - (1 - edge) * 40);
                t.ScorePercent = Math.Round(score, 1);

                if (hfRel > 0.35)
                    t.Findings.Add("İnce çizgi enerjisi referanstan farklı — mikrobaskı bulanık, eksik veya düz baskı olabilir.");
                if (edge < 0.65)
                    t.Findings.Add("Mikrobaskı kenar keskinliği zayıf — fotokopi veya düşük çözünürlüklü baskı işareti.");
                if (score < 55)
                    t.Findings.Add("Mikrobaskı katmanında yüksek sapma — operatör büyütmeyle elle doğrulamalı.");
                if (!t.Findings.Any())
                    t.Findings.Add("Mikrobaskı yapısı referansla uyumlu.");
            }

            return t;
        }

        public static ForensicTechniqueResult AnalyzeHologramProxy(Bitmap refB, Bitmap subB)
        {
            var glossary = DocumentSecurityGlossary.Find("DOC_HOLOGRAM");
            var t = NewResult("DOC_HOLOGRAM", glossary);

            using (var rw = Normalize(refB, WorkSize))
            using (var sw = Normalize(subB, WorkSize))
            {
                double anisoRef = GradientAnisotropy(rw);
                double anisoSub = GradientAnisotropy(sw);
                double specRef = SpecularHighlightRatio(rw);
                double specSub = SpecularHighlightRatio(sw);
                double anisoDiff = Math.Abs(anisoRef - anisoSub) / (anisoRef + anisoSub + 1e-6);
                double specDiff = Math.Abs(specRef - specSub) / (specRef + specSub + 1e-6);
                double score = Math.Max(0, 100 - anisoDiff * 90 - specDiff * 50);
                t.ScorePercent = Math.Round(score, 1);

                if (anisoDiff > 0.28)
                    t.Findings.Add("Holografik alanda yönsel parlaklık dağılımı referanstan farklı — düz baskı veya yapıştırılmış holo şüphesi.");
                if (specDiff > 0.35)
                    t.Findings.Add("Parlak nokta (specular) yoğunluğu beklenenden sapıyor — hologram efekti zayıf veya sahte.");
                if (score < 55)
                    t.Findings.Add("Hologram vekili analizde belirgin uyumsuzluk — açılı ışıkta fiziksel kontrol önerilir.");
                if (!t.Findings.Any())
                    t.Findings.Add("Holografik yansıma özellikleri referansla uyumlu (yazılım vekili).");
            }

            return t;
        }

        public static ForensicTechniqueResult AnalyzeOviProxy(Bitmap refVis, Bitmap subVis, Bitmap refUv, Bitmap subUv)
        {
            var glossary = DocumentSecurityGlossary.Find("DOC_OVI");
            var t = NewResult("DOC_OVI", glossary);

            using (var rv = Normalize(refVis, WorkSize))
            using (var sv = Normalize(subVis, WorkSize))
            using (var ru = Normalize(refUv, WorkSize))
            using (var su = Normalize(subUv, WorkSize))
            {
                double ratioRef = UvVisBrightnessRatioProfile(rv, ru);
                double ratioSub = UvVisBrightnessRatioProfile(sv, su);
                double rel = Math.Abs(ratioRef - ratioSub) / (Math.Max(ratioRef, ratioSub) + 1e-6);
                double hueShift = SaturatedHueShiftDifference(rv, sv, ru, su);
                double score = Math.Max(0, 100 - rel * 75 - hueShift * 35);
                t.ScorePercent = Math.Round(score, 1);

                if (rel > 0.22)
                    t.Findings.Add("OVI bölgelerinde UV/VIS parlaklık oranı referanstan farklı — optik değişken mürekkep tepkisi zayıf.");
                if (hueShift > 0.18)
                    t.Findings.Add("Doygun bölgelerde renk kayması referansla uyuşmuyor — OVI veya UV mürekkep uyumsuzluğu.");
                if (score < 55)
                    t.Findings.Add("OVI vekili analizde yüksek sapma — farklı açı/ışıkta operatör kontrolü gerekir.");
                if (!t.Findings.Any())
                    t.Findings.Add("OVI tepkisi (VIS↔UV) referans belgeyle uyumlu.");
            }

            return t;
        }

        public static ForensicTechniqueResult AnalyzeUvDullPaper(Bitmap refUv, Bitmap subUv)
        {
            var glossary = DocumentSecurityGlossary.Find("DOC_UV_DULL_PAPER") ?? DocumentSecurityGlossary.Find("COURSE_UV_HILITES");
            var t = NewResult("DOC_UV_DULL_PAPER", glossary);
            t.Title = "UV Kağıt Matlığı (UV-Dull Substrate & OBA)";
            t.Description = "Resmi pasaport kağıdı optik beyazlatıcı (OBA) içermez ve 365 nm UV altında mat/karanlık kalır; ticari sahte kağıtlar ise yoğun mavi/camgöbeği ışıma yapar.";

            using (var rw = Normalize(refUv, WorkSize))
            using (var sw = Normalize(subUv, WorkSize))
            {
                double refLuma = AverageLuminance(rw);
                double subLuma = AverageLuminance(sw);
                double refBlueRatio = BlueDominanceRatio(rw);
                double subBlueRatio = BlueDominanceRatio(sw);
                double refBrightFrac = BrightFractionVal(rw, 0.40);
                double subBrightFrac = BrightFractionVal(sw, 0.40);

                bool subGlows = subLuma > 55.0 || (subBrightFrac > 0.25 && subBlueRatio > 0.38);
                bool refDull = refLuma < 45.0;

                double score;
                if (subGlows && refDull)
                {
                    double diff = Math.Max(subLuma - refLuma, (subBrightFrac - refBrightFrac) * 100);
                    score = Math.Max(10, 100 - diff * 1.5 - (subBlueRatio - refBlueRatio) * 60);
                    t.ScorePercent = Math.Round(Math.Min(45, score), 1);
                    t.Findings.Add($"KRİTİK GÖSTERGE: Belge kağıdı 365 nm UV altında yoğun parlama veriyor (Substrat Luma: {subLuma:F1}, Mavi Oranı: %{subBlueRatio * 100:F1}). Optik beyazlatıcı (OBA) tespiti — Resmi pasaport kağıdı yerine standart ticari/fotokopi kağıdı kullanılmış olma riski çok yüksek.");
                }
                else
                {
                    double lumaDiff = Math.Abs(refLuma - subLuma);
                    double blueDiff = Math.Abs(refBlueRatio - subBlueRatio);
                    score = Math.Max(0, 100 - lumaDiff * 1.2 - blueDiff * 50);
                    t.ScorePercent = Math.Round(score, 1);

                    if (score >= 80)
                    {
                        t.Findings.Add("Belge kağıdı UV altında mat (UV-dull) — optik beyazlatıcı içermeyen resmi güvenlik kağıdı standardına uygun.");
                    }
                    else
                    {
                        t.Findings.Add($"UV zemin tepkisinde referanstan sapma ({refLuma:F1} vs {subLuma:F1}) — kağıt kalitesi veya kaplama farkı incelenmelidir.");
                    }
                }
            }

            return t;
        }

        public static ForensicTechniqueResult AnalyzeIrB900Metamerism(Bitmap refVis, Bitmap refIr, Bitmap subVis, Bitmap subIr)
        {
            var glossary = DocumentSecurityGlossary.Find("DOC_IR_B900") ?? DocumentSecurityGlossary.Find("DOC_IR_METAMERIC_INK");
            var t = NewResult("DOC_IR_METAMERISM", glossary);
            t.Title = "IR Metamerik ve B900 Mürekkep Analizi";
            t.Description = "870 nm IR ışığında pasaport numarası/MRZ gibi B900 mürekkeplerin kalması, arka plan desenlerinin ise şeffaflaşıp kaybolması (drop-out) referansla karşılaştırılır.";

            using (var rv = Normalize(refVis, WorkSize))
            using (var ri = Normalize(refIr, WorkSize))
            using (var sv = Normalize(subVis, WorkSize))
            using (var si = Normalize(subIr, WorkSize))
            {
                double refDropOut = CalculateDropOutRatio(rv, ri);
                double subDropOut = CalculateDropOutRatio(sv, si);
                double refPersistent = CalculateIrAbsorptionPersistence(rv, ri);
                double subPersistent = CalculateIrAbsorptionPersistence(sv, si);

                double dropDiff = Math.Abs(refDropOut - subDropOut);
                double persistDiff = Math.Abs(refPersistent - subPersistent);

                double score = Math.Max(0, 100 - (dropDiff * 120) - (persistDiff * 90));
                t.ScorePercent = Math.Round(score, 1);

                if (dropDiff > 0.15)
                {
                    if (subDropOut < refDropOut * 0.5)
                    {
                        t.Findings.Add($"KRİTİK GÖSTERGE: Referansta IR altında kaybolan zemin mürekkepleri şüpheli belgede IR ışığını emmeye devam ediyor (Drop-out farkı: %{dropDiff * 100:F1}). Güvenlikli IR geçirgen mürekkep yerine standart karbonlu ticari toner/mürekkep şüphesi.");
                    }
                    else
                    {
                        t.Findings.Add($"IR spektral geçirgenlik deseninde sapma tespit edildi (Drop-out: Ref %{refDropOut * 100:F1}, Şüpheli %{subDropOut * 100:F1}).");
                    }
                }

                if (persistDiff > 0.18)
                {
                    t.Findings.Add($"B900 soğurucu mürekkep yoğunluğu referanstan farklı (Kalıcılık farkı: %{persistDiff * 100:F1}) — MRZ veya numara mürekkebi IR standardını sağlamıyor olabilir.");
                }

                if (!t.Findings.Any())
                {
                    t.Findings.Add("IR (870 nm) metamerik mürekkep tepkisi ve B900 emilim profili referans belgeyle tam uyumlu.");
                }
            }

            return t;
        }

        #region Görüntü metrikleri

        private static double AverageLuminance(Bitmap b)
        {
            double sum = 0;
            int count = 0;
            for (int y = 0; y < b.Height; y += 4)
            {
                for (int x = 0; x < b.Width; x += 4)
                {
                    var c = b.GetPixel(x, y);
                    sum += Brightness(c);
                    count++;
                }
            }
            return count > 0 ? sum / count : 0;
        }

        private static double BlueDominanceRatio(Bitmap b)
        {
            double blueSum = 0;
            double totalSum = 0;
            for (int y = 0; y < b.Height; y += 4)
            {
                for (int x = 0; x < b.Width; x += 4)
                {
                    var c = b.GetPixel(x, y);
                    blueSum += c.B;
                    totalSum += (c.R + c.G + c.B);
                }
            }
            return totalSum > 0 ? blueSum / totalSum : 0.333;
        }

        private static double BrightFractionVal(Bitmap b, double thresh)
        {
            int bright = 0, total = 0;
            double tVal = thresh * 255.0;
            for (int y = 0; y < b.Height; y += 4)
            {
                for (int x = 0; x < b.Width; x += 4)
                {
                    var c = b.GetPixel(x, y);
                    if (Brightness(c) > tVal) bright++;
                    total++;
                }
            }
            return total > 0 ? (double)bright / total : 0;
        }

        private static double CalculateDropOutRatio(Bitmap vis, Bitmap ir)
        {
            int inkCount = 0;
            int dropOutCount = 0;
            for (int y = 0; y < vis.Height; y += 4)
            {
                for (int x = 0; x < vis.Width; x += 4)
                {
                    var cv = vis.GetPixel(x, y);
                    var ci = ir.GetPixel(x, y);
                    double bv = Brightness(cv);
                    double bi = Brightness(ci);

                    if (bv < 130.0)
                    {
                        inkCount++;
                        if (bi > 165.0)
                        {
                            dropOutCount++;
                        }
                    }
                }
            }
            return inkCount > 0 ? (double)dropOutCount / inkCount : 0;
        }

        private static double CalculateIrAbsorptionPersistence(Bitmap vis, Bitmap ir)
        {
            int inkCount = 0;
            int persistCount = 0;
            for (int y = 0; y < vis.Height; y += 4)
            {
                for (int x = 0; x < vis.Width; x += 4)
                {
                    var cv = vis.GetPixel(x, y);
                    var ci = ir.GetPixel(x, y);
                    double bv = Brightness(cv);
                    double bi = Brightness(ci);

                    if (bv < 130.0)
                    {
                        inkCount++;
                        if (bi < 130.0)
                        {
                            persistCount++;
                        }
                    }
                }
            }
            return inkCount > 0 ? (double)persistCount / inkCount : 0;
        }

        private static double StructuralSimilarity(Bitmap a, Bitmap b)
        {
            double sum = 0;
            int n = 0;
            int w = Math.Min(a.Width, b.Width);
            int h = Math.Min(a.Height, b.Height);
            for (int y = 0; y < h; y += 2)
            {
                for (int x = 0; x < w; x += 2)
                {
                    var ca = a.GetPixel(x, y);
                    var cb = b.GetPixel(x, y);
                    double ga = 0.299 * ca.R + 0.587 * ca.G + 0.114 * ca.B;
                    double gb = 0.299 * cb.R + 0.587 * cb.G + 0.114 * cb.B;
                    double d = Math.Abs(ga - gb) / 255.0;
                    sum += 1.0 - d;
                    n++;
                }
            }
            return n > 0 ? sum / n : 0;
        }

        private static double GrayCorrelation(Bitmap a, Bitmap b)
        {
            var ra = new double[a.Width * a.Height];
            var rb = new double[b.Width * b.Height];
            int i = 0;
            for (int y = 0; y < a.Height && y < b.Height; y++)
                for (int x = 0; x < a.Width && x < b.Width; x++)
                {
                    var pa = a.GetPixel(x, y);
                    var pb = b.GetPixel(x, y);
                    ra[i] = 0.299 * pa.R + 0.587 * pa.G + 0.114 * pa.B;
                    rb[i] = 0.299 * pb.R + 0.587 * pb.G + 0.114 * pb.B;
                    i++;
                }
            if (i < 2) return 0;
            double ma = ra.Take(i).Average();
            double mb = rb.Take(i).Average();
            double num = 0, da = 0, db = 0;
            for (int k = 0; k < i; k++)
            {
                double va = ra[k] - ma;
                double vb = rb[k] - mb;
                num += va * vb;
                da += va * va;
                db += vb * vb;
            }
            return da > 0 && db > 0 ? num / Math.Sqrt(da * db) : 0;
        }

        private static double HighFrequencyEnergy(Bitmap bmp)
        {
            double sum = 0;
            int w = bmp.Width, h = bmp.Height;
            for (int y = 1; y < h - 1; y++)
                for (int x = 1; x < w - 1; x++)
                {
                    var c = bmp.GetPixel(x, y);
                    var r = bmp.GetPixel(x + 1, y);
                    var d = bmp.GetPixel(x, y + 1);
                    double g = 0.299 * c.R + 0.587 * c.G + 0.114 * c.B;
                    double gx = (0.299 * r.R + 0.587 * r.G + 0.114 * r.B) - g;
                    double gy = (0.299 * d.R + 0.587 * d.G + 0.114 * d.B) - g;
                    sum += gx * gx + gy * gy;
                }
            return sum / Math.Max(1, (w - 2) * (h - 2));
        }

        private static double EdgeDensitySimilarity(Bitmap a, Bitmap b)
        {
            double ea = EdgeDensity(a);
            double eb = EdgeDensity(b);
            return 1.0 - Math.Abs(ea - eb) / (ea + eb + 1e-6);
        }

        private static double EdgeDensity(Bitmap bmp)
        {
            int edges = 0, n = 0;
            for (int y = 1; y < bmp.Height - 1; y++)
                for (int x = 1; x < bmp.Width - 1; x++)
                {
                    var c = bmp.GetPixel(x, y);
                    var r = bmp.GetPixel(x + 1, y);
                    double g = 0.299 * c.R + 0.587 * c.G + 0.114 * c.B;
                    double gr = 0.299 * r.R + 0.587 * r.G + 0.114 * r.B;
                    if (Math.Abs(g - gr) > 28) edges++;
                    n++;
                }
            return n > 0 ? (double)edges / n : 0;
        }

        private static double GradientAnisotropy(Bitmap bmp)
        {
            double hEnergy = 0, vEnergy = 0;
            for (int y = 1; y < bmp.Height - 1; y++)
                for (int x = 1; x < bmp.Width - 1; x++)
                {
                    var c = bmp.GetPixel(x, y);
                    var r = bmp.GetPixel(x + 1, y);
                    var d = bmp.GetPixel(x, y + 1);
                    double g = 0.299 * c.R + 0.587 * c.G + 0.114 * c.B;
                    hEnergy += Math.Abs((0.299 * r.R + 0.587 * r.G + 0.114 * r.B) - g);
                    vEnergy += Math.Abs((0.299 * d.R + 0.587 * d.G + 0.114 * d.B) - g);
                }
            return Math.Abs(hEnergy - vEnergy) / (hEnergy + vEnergy + 1e-6);
        }

        private static double SpecularHighlightRatio(Bitmap bmp)
        {
            int bright = 0, n = bmp.Width * bmp.Height;
            for (int y = 0; y < bmp.Height; y++)
                for (int x = 0; x < bmp.Width; x++)
                {
                    var p = bmp.GetPixel(x, y);
                    if (p.R > 230 && p.G > 230 && p.B > 230) bright++;
                }
            return (double)bright / Math.Max(1, n);
        }

        private static double UvVisBrightnessRatioProfile(Bitmap vis, Bitmap uv)
        {
            double sum = 0;
            int n = 0;
            int w = Math.Min(vis.Width, uv.Width);
            int h = Math.Min(vis.Height, uv.Height);
            for (int y = 0; y < h; y += 3)
                for (int x = 0; x < w; x += 3)
                {
                    var pv = vis.GetPixel(x, y);
                    var pu = uv.GetPixel(x, y);
                    double bv = 0.299 * pv.R + 0.587 * pv.G + 0.114 * pv.B;
                    double bu = 0.299 * pu.R + 0.587 * pu.G + 0.114 * pu.B;
                    if (bv > 80 && bv < 220)
                    {
                        sum += bu / (bv + 1e-3);
                        n++;
                    }
                }
            return n > 0 ? sum / n : 0;
        }

        private static double SaturatedHueShiftDifference(Bitmap refVis, Bitmap subVis, Bitmap refUv, Bitmap subUv)
        {
            double diff = 0;
            int n = 0;
            int w = Math.Min(Math.Min(refVis.Width, subVis.Width), Math.Min(refUv.Width, subUv.Width));
            int h = Math.Min(Math.Min(refVis.Height, subVis.Height), Math.Min(refUv.Height, subUv.Height));
            for (int y = 0; y < h; y += 4)
                for (int x = 0; x < w; x += 4)
                {
                    var rv = refVis.GetPixel(x, y);
                    var sv = subVis.GetPixel(x, y);
                    if (!IsSaturated(rv) || !IsSaturated(sv)) continue;
                    var ru = refUv.GetPixel(x, y);
                    var su = subUv.GetPixel(x, y);
                    double br = Brightness(ru) - Brightness(rv);
                    double bs = Brightness(su) - Brightness(sv);
                    diff += Math.Abs(br - bs) / 255.0;
                    n++;
                }
            return n > 0 ? diff / n : 0;
        }

        private static bool IsSaturated(Color c)
        {
            int max = Math.Max(c.R, Math.Max(c.G, c.B));
            int min = Math.Min(c.R, Math.Min(c.G, c.B));
            return max > 60 && (max - min) > 40;
        }

        private static double Brightness(Color c) => 0.299 * c.R + 0.587 * c.G + 0.114 * c.B;

        #endregion

        #region Yardımcılar

        private static ForensicTechniqueResult NewResult(string id, DocumentSecurityGlossary.Entry glossary)
        {
            return new ForensicTechniqueResult
            {
                TechniqueId = id,
                Title = glossary?.TitleTr ?? id,
                Description = glossary?.DescriptionTr ?? ""
            };
        }

        private static ForensicTechniqueResult MissingLayerResult(string id, string message)
        {
            var glossary = DocumentSecurityGlossary.Find(id);
            return new ForensicTechniqueResult
            {
                TechniqueId = id,
                Title = glossary?.TitleTr ?? id,
                Description = glossary?.DescriptionTr ?? "",
                ScorePercent = 0,
                Findings = new List<string> { message }
            };
        }

        public static bool PathsOk(string a, string b) =>
            !string.IsNullOrEmpty(a) && !string.IsNullOrEmpty(b) && File.Exists(a) && File.Exists(b);

        public static Bitmap Load(string path)
        {
            try { return ProtectedReferenceImageService.LoadBitmapSafe(path); }
            catch { return null; }
        }

        private static Bitmap Normalize(Bitmap src, int size)
        {
            var bmp = new Bitmap(size, size, PixelFormat.Format24bppRgb);
            using (var g = Graphics.FromImage(bmp))
            {
                g.InterpolationMode = InterpolationMode.HighQualityBicubic;
                g.DrawImage(src, 0, 0, size, size);
            }
            return bmp;
        }

        #endregion
    }
}
