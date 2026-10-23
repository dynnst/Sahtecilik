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
    /// Faz-1 öncelikli belge güvenlik teknikleri: filigran, hologram, OVI, güvenlik ipliği, mikrobaskı.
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

        #region Görüntü metrikleri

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
