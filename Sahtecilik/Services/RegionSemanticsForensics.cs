using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.Linq;
using Sahtecilik.Models;

namespace Sahtecilik.Services
{
    /// <summary>
    /// Tanımlı belge bölgeleri (foto, metin) ve tam sayfa üzerinde sahtecilik vekili sinyaller:
    /// kenar parlama, laminasyon bandı, portre çevresi doku, UV/IR alan karşıtlığı, arka plan deseni,
    /// satır içi yoğunluk tutarsızlığı. Güvenlik baskı ve substrat özellikleri (filigran, guilloche,
    /// laminat, UV/IR mürekkep) — Regula belge sözlüğü referans alınmıştır.
    /// </summary>
    public static class RegionSemanticsForensics
    {
        private const int NormFull = 256;

        /// <summary>
        /// Tüm bölgeler için semantik analizleri çalıştırır (VIS/UV/IR normalize edilmiş).
        /// </summary>
        public static List<ForensicTechniqueResult> RunAll(
            Bitmap refVis, Bitmap subVis,
            Bitmap refUv, Bitmap subUv,
            Bitmap refIr, Bitmap subIr,
            IList<DocumentRegion> regions)
        {
            var list = new List<ForensicTechniqueResult>();
            if (refVis == null || subVis == null || regions == null || !regions.Any())
                return list;

            int rvw = refVis.Width, rvh = refVis.Height;
            int svw = subVis.Width, svh = subVis.Height;

            using (var rV = NormalizeSquare(refVis, NormFull))
            using (var sV = NormalizeSquare(subVis, NormFull))
            {
                var rectsVis = regions.Select(dr => MapRegionToRect(dr, NormFull, NormFull, rvw, rvh)).ToList();

                list.Add(LaminationBandContinuity(rV, sV));
                list.Add(BackgroundPatternOutsideMask(rV, sV, rectsVis));

                Bitmap rU = null, sU = null, rI = null, sI = null;
                try
                {
                    if (refUv != null && subUv != null)
                    {
                        rU = NormalizeSquare(refUv, NormFull);
                        sU = NormalizeSquare(subUv, NormFull);
                        list.Add(UvGlobalIrregularity(rU, sU));
                    }
                    if (refIr != null && subIr != null)
                    {
                        rI = NormalizeSquare(refIr, NormFull);
                        sI = NormalizeSquare(subIr, NormFull);
                        list.Add(IrTonalPatchiness(rI, sI));
                    }

                    foreach (var dr in regions)
                    {
                        var rr = MapRegionToRect(dr, NormFull, NormFull, rvw, rvh);
                        var subDr = ScaleRegionVisToSubmitted(dr, rvw, rvh, svw, svh);
                        var sr = MapRegionToRect(subDr, NormFull, NormFull, svw, svh);

                        using (var refCrop = CropRect(rV, rr))
                        using (var subCrop = CropRect(sV, sr))
                        {
                            if (refCrop == null || subCrop == null) continue;

                            if (dr.RegionType == RegionType.Photo)
                            {
                                list.Add(PhotoEdgeGlareVsInterior(refCrop, subCrop));
                                list.Add(PhotoPeripheralTextureVsCenter(refCrop, subCrop));
                                list.Add(PhotoBorderFiberTextureBreak(refCrop, subCrop));

                                if (rU != null && sU != null && refUv != null && subUv != null)
                                {
                                    var uvRefPhys = MapVisRegionToOtherRect(dr, rvw, rvh, refUv.Width, refUv.Height);
                                    var uvSubPhys = MapVisRegionToOtherRect(subDr, svw, svh, subUv.Width, subUv.Height);
                                    var rUvNorm = PhysicalToNormRect(uvRefPhys, refUv.Width, refUv.Height);
                                    var sUvNorm = PhysicalToNormRect(uvSubPhys, subUv.Width, subUv.Height);
                                    list.Add(UvPortraitVsSurrounding(rU, sU, rUvNorm, sUvNorm));
                                }
                                if (rI != null && sI != null && refIr != null && subIr != null)
                                {
                                    var irRefPhys = MapVisRegionToOtherRect(dr, rvw, rvh, refIr.Width, refIr.Height);
                                    var irSubPhys = MapVisRegionToOtherRect(subDr, svw, svh, subIr.Width, subIr.Height);
                                    var rIrNorm = PhysicalToNormRect(irRefPhys, refIr.Width, refIr.Height);
                                    var sIrNorm = PhysicalToNormRect(irSubPhys, subIr.Width, subIr.Height);
                                    list.Add(IrPortraitContrastVsField(rI, sI, rIrNorm, sIrNorm));
                                }
                            }
                            else if (dr.RegionType == RegionType.PassportNumber
                                     || dr.RegionType == RegionType.BirthDate
                                     || dr.RegionType == RegionType.ExpiryDate)
                            {
                                list.Add(TextIntraLineIntensityUniformity(refCrop, subCrop, dr.RegionType));
                            }
                        }
                    }

                    // Güvenlik İpliği / Şerit Analizi
                    list.Add(SecurityThreadVisibleContinuity(rV, sV));
                    list.Add(SecurityThreadPageIntegrity(rV, sV));
                    list.Add(SecurityThreadHorizontalVisibleLine(rV, sV));
                    if (rU != null && sU != null)
                    {
                        list.Add(SecurityThreadUvReaction(rU, sU));
                        list.Add(SecurityThreadHorizontalUvFluorescence(rU, sU));
                    }
                }
                finally
                {
                    rU?.Dispose();
                    sU?.Dispose();
                    rI?.Dispose();
                    sI?.Dispose();
                }
            }

            return list.Where(x => x != null).ToList();
        }

        /// <summary>
        /// Öncelikli güvenlik ipliği özeti (Faz-1): VIS süreklilik + sayfa bütünlüğü skorlarının birleşimi.
        /// </summary>
        public static ForensicTechniqueResult RunSecurityThreadPrioritySummary(Bitmap refVis, Bitmap subVis)
        {
            var glossary = DocumentSecurityGlossary.Find("DOC_SECURITY_THREAD");
            using (var rV = NormalizeSquare(refVis, NormFull))
            using (var sV = NormalizeSquare(subVis, NormFull))
            {
                var visCont = SecurityThreadVisibleContinuity(rV, sV);
                var visInteg = SecurityThreadPageIntegrity(rV, sV);
                double score = (visCont.ScorePercent + visInteg.ScorePercent) / 2.0;
                var t = new ForensicTechniqueResult
                {
                    TechniqueId = "DOC_SECURITY_THREAD",
                    Title = glossary?.TitleTr ?? "Güvenlik ipliği",
                    Description = glossary?.DescriptionTr ?? "Gömülü veya pencereli ipliğin konumu ve sürekliliği.",
                    ScorePercent = Math.Round(score, 1)
                };
                foreach (var f in visCont.Findings.Concat(visInteg.Findings).Take(4))
                    t.Findings.Add(f);
                if (!t.Findings.Any())
                    t.Findings.Add("Güvenlik ipliği VIS özet analizi referansla uyumlu.");
                return t;
            }
        }

        /// <summary>
        /// ROI yeniden analizinde sadece kırpılmış VIS çifti için hızlı anlamsal vekiller.
        /// </summary>
        public static List<ForensicTechniqueResult> RunForRoiCrops(RegionType regionType, Bitmap refCrop, Bitmap subCrop)
        {
            var list = new List<ForensicTechniqueResult>();
            if (refCrop == null || subCrop == null) return list;
            if (regionType == RegionType.Photo)
            {
                list.Add(PhotoEdgeGlareVsInterior(refCrop, subCrop));
                list.Add(PhotoPeripheralTextureVsCenter(refCrop, subCrop));
                list.Add(PhotoBorderFiberTextureBreak(refCrop, subCrop));
            }
            else if (regionType == RegionType.PassportNumber
                     || regionType == RegionType.BirthDate
                     || regionType == RegionType.ExpiryDate
                     || regionType == RegionType.MrzLine)
            {
                list.Add(TextIntraLineIntensityUniformity(refCrop, subCrop, regionType));
            }
            else if (regionType == RegionType.SewingThread)
            {
                list.Add(SecurityThreadHorizontalVisibleLine(refCrop, subCrop));
            }
            return list;
        }

        #region Yardımcı Metotlar

        private static DocumentRegion ScaleRegionVisToSubmitted(DocumentRegion r, int refVw, int refVh, int subW, int subH)
        {
            double sx = (double)subW / refVw;
            double sy = (double)subH / refVh;
            return new DocumentRegion
            {
                Id = r.Id,
                ReferenceDocumentId = r.ReferenceDocumentId,
                RegionType = r.RegionType,
                CustomRegionName = r.CustomRegionName,
                X = (int)Math.Round(r.X * sx),
                Y = (int)Math.Round(r.Y * sy),
                Width = Math.Max(2, (int)Math.Round(r.Width * sx)),
                Height = Math.Max(2, (int)Math.Round(r.Height * sy))
            };
        }

        private static Rectangle MapVisRegionToOtherRect(DocumentRegion dr, int visW, int visH, int otherW, int otherH)
        {
            double sx = (double)otherW / visW;
            double sy = (double)otherH / visH;
            int x = (int)Math.Round(dr.X * sx);
            int y = (int)Math.Round(dr.Y * sy);
            int w = Math.Max(2, (int)Math.Round(dr.Width * sx));
            int h = Math.Max(2, (int)Math.Round(dr.Height * sy));
            x = Math.Max(0, Math.Min(otherW - 1, x));
            y = Math.Max(0, Math.Min(otherH - 1, y));
            w = Math.Min(w, otherW - x);
            h = Math.Min(h, otherH - y);
            return new Rectangle(x, y, w, h);
        }

        private static Rectangle PhysicalToNormRect(Rectangle phys, int physW, int physH)
        {
            if (physW <= 0 || physH <= 0) return Rectangle.Empty;
            int x = (int)Math.Round(phys.X * (double)NormFull / physW);
            int y = (int)Math.Round(phys.Y * (double)NormFull / physH);
            int w = Math.Max(2, (int)Math.Round(phys.Width * (double)NormFull / physW));
            int h = Math.Max(2, (int)Math.Round(phys.Height * (double)NormFull / physH));
            x = Math.Max(0, Math.Min(NormFull - w, x));
            y = Math.Max(0, Math.Min(NormFull - h, y));
            return new Rectangle(x, y, w, h);
        }

        private static Rectangle MapRegionToRect(DocumentRegion r, int dstW, int dstH, int srcW, int srcH)
        {
            if (srcW <= 0 || srcH <= 0) return Rectangle.Empty;
            double sx = (double)dstW / srcW;
            double sy = (double)dstH / srcH;
            int x = (int)Math.Round(r.X * sx);
            int y = (int)Math.Round(r.Y * sy);
            int w = Math.Max(2, (int)Math.Round(r.Width * sx));
            int h = Math.Max(2, (int)Math.Round(r.Height * sy));
            x = Math.Max(0, Math.Min(dstW - w, x));
            y = Math.Max(0, Math.Min(dstH - h, y));
            return new Rectangle(x, y, w, h);
        }

        private static Bitmap NormalizeSquare(Bitmap src, int size)
        {
            var bmp = new Bitmap(size, size, PixelFormat.Format24bppRgb);
            using (var g = Graphics.FromImage(bmp))
            {
                g.InterpolationMode = InterpolationMode.HighQualityBicubic;
                g.PixelOffsetMode = PixelOffsetMode.HighQuality;
                g.DrawImage(src, 0, 0, size, size);
            }
            return bmp;
        }

        private static Bitmap CropRect(Bitmap src, Rectangle r)
        {
            r.Intersect(new Rectangle(0, 0, src.Width, src.Height));
            if (r.Width < 4 || r.Height < 4) return null;
            try { return src.Clone(r, src.PixelFormat); }
            catch { return null; }
        }

        #endregion

        #region Semantik Teknikler

        private static ForensicTechniqueResult PhotoEdgeGlareVsInterior(Bitmap refB, Bitmap subB)
        {
            var t = new ForensicTechniqueResult
            {
                TechniqueId = "SEM_PHOTO_EDGE_GLARE",
                Title = "Portre kenarı parlama / yansıma dengesi",
                Description = "Holder’s portrait çevresinde speküler vekili: kenar halka ile iç bölge parlaklık ve yüksek frekans oranı. Laminat, foto değişimi veya yeniden tarama farkı."
            };
            double rEdge = EdgeRingHighFreqRatio(refB, out double rIn);
            double sEdge = EdgeRingHighFreqRatio(subB, out double sIn);
            double d1 = Math.Abs(rEdge - sEdge);
            double d2 = Math.Abs((rEdge / (rIn + 1e-6)) - (sEdge / (sIn + 1e-6)));
            t.ScorePercent = Math.Round(Math.Max(0, 100 - (d1 * 85 + d2 * 45)), 1);
            if (d1 > 0.12 || d2 > 0.25)
                t.Findings.Add("Fotoğraf kenarında iç bölgeye göre parlama/yansıma profili referanstan sapıyor — yapıştırılmış foto, laminasyon hattı veya farklı ışık koşulu olabilir.");
            if (t.ScorePercent < 55)
                t.Findings.Add("Güçlü kenar parlama uyumsuzluğu (Regula sözlüğü: laminate / photographic process farkları ile uyumlu inceleme önerilir).");
            if (!t.Findings.Any()) t.Findings.Add("Kenar–iç parlaklık profili referansla uyumlu.");
            return t;
        }

        private static double EdgeRingHighFreqRatio(Bitmap bmp, out double innerHf)
        {
            int w = bmp.Width, h = bmp.Height;
            var g = GrayArray(bmp);
            innerHf = 1;
            double ringHf = 0, ringN = 0, inHf = 0, inN = 0;
            int border = Math.Max(2, Math.Min(w, h) / 12);
            for (int y = 1; y < h - 1; y++)
            {
                for (int x = 1; x < w - 1; x++)
                {
                    int d = Math.Min(Math.Min(x, w - 1 - x), Math.Min(y, h - 1 - y));
                    double lap = Math.Abs(
                        -4 * g[y * w + x]
                        + g[(y - 1) * w + x] + g[(y + 1) * w + x] + g[y * w + x - 1] + g[y * w + x + 1]);
                    if (d < border) { ringHf += lap; ringN++; }
                    else if (d > border + Math.Max(3, border / 2)) { inHf += lap; inN++; }
                }
            }
            innerHf = inN > 0 ? inHf / inN : 1;
            return ringN > 0 ? ringHf / ringN : 0;
        }

        private static ForensicTechniqueResult PhotoPeripheralTextureVsCenter(Bitmap refB, Bitmap subB)
        {
            var t = new ForensicTechniqueResult
            {
                TechniqueId = "SEM_PHOTO_HALO_TEXTURE",
                Title = "Yüz çevresi doku (halka vs merkez)",
                Description = "Portre çevresinde Lif/fiber ve baskı dokusu vekili: Laplacian varyans halka–merkez oranı."
            };
            double rR = RingVsCenterLapVar(refB);
            double sR = RingVsCenterLapVar(subB);
            double rel = Math.Abs(rR - sR) / (Math.Max(rR, sR) + 1e-6);
            t.ScorePercent = Math.Round(Math.Max(0, 100 - rel * 95), 1);
            if (rel > 0.35)
                t.Findings.Add("Portre çevresinde doku karakteri referanstan farklı — security fibres / substrate veya foto alanı montajı şüphesi.");
            if (!t.Findings.Any()) t.Findings.Add("Çevre–merkez doku profili uyumlu.");
            return t;
        }

        private static double RingVsCenterLapVar(Bitmap bmp)
        {
            int w = bmp.Width, h = bmp.Height;
            var g = GrayArray(bmp);
            int cx = w / 2, cy = h / 2, rad = Math.Min(w, h) / 2;
            var ringL = new List<double>();
            var cenL = new List<double>();
            int rIn = (int)(rad * 0.45);
            int rRingLo = (int)(rad * 0.72);
            int rRingHi = (int)(rad * 0.98);
            for (int y = 1; y < h - 1; y++)
            {
                for (int x = 1; x < w - 1; x++)
                {
                    int dx = x - cx, dy = y - cy;
                    int d = (int)Math.Sqrt(dx * dx + dy * dy);
                    double lap = -4 * g[y * w + x] + g[(y - 1) * w + x] + g[(y + 1) * w + x] + g[y * w + x - 1] + g[y * w + x + 1];
                    if (d <= rIn) cenL.Add(lap);
                    else if (d >= rRingLo && d <= rRingHi) ringL.Add(lap);
                }
            }
            double Var(List<double> a)
            {
                if (!a.Any()) return 0;
                double m = a.Average();
                return a.Sum(v => (v - m) * (v - m)) / a.Count;
            }
            double vC = Var(cenL);
            double vR = Var(ringL);
            return vR / (vC + 1e-6);
        }

        private static ForensicTechniqueResult PhotoBorderFiberTextureBreak(Bitmap refB, Bitmap subB)
        {
            var t = new ForensicTechniqueResult
            {
                TechniqueId = "SEM_PHOTO_BORDER_FIBER",
                Title = "Portre çevresi lif / kesinti vekili",
                Description = "Dar kenar şeritte gradyan yönü tutarsızlığı — arf çevresinde lif bozulması veya keskin kesim vekili."
            };
            double br = BorderGradientIncoherence(refB);
            double bs = BorderGradientIncoherence(subB);
            double rel = Math.Abs(br - bs) / (br + bs + 1e-6);
            t.ScorePercent = Math.Round(Math.Max(0, 100 - rel * 110), 1);
            if (rel > 0.3)
                t.Findings.Add("Portre sınırında mikro yapı tutarsızlığı artmış — kağıt lif düzeni veya kenar retüşü olası.");
            if (!t.Findings.Any()) t.Findings.Add("Kenar mikro yapı referansla uyumlu.");
            return t;
        }

        private static double BorderGradientIncoherence(Bitmap bmp)
        {
            int w = bmp.Width, h = bmp.Height;
            if (h < 5 || w < 5) return 0;
            var g = GrayArray(bmp);
            double sumDiff = 0;
            int n = 0;
            void ScanEdge(bool top)
            {
                int y = top ? 1 : h - 2;
                for (int x = 2; x < w - 2; x++)
                {
                    double gx = g[y * w + x + 1] - g[y * w + x - 1];
                    double gy = top ? g[(y + 1) * w + x] - g[(y - 1) * w + x] : g[(y - 1) * w + x] - g[(y + 1) * w + x];
                    double ang = Math.Atan2(gy, gx);
                    double gx2 = g[y * w + x + 2] - g[y * w + x - 2];
                    double gy2 = top ? g[(y + 1) * w + x + 1] - g[(y - 1) * w + x - 1] : g[(y - 1) * w + x + 1] - g[(y + 1) * w + x - 1];
                    double ang2 = Math.Atan2(gy2, gx2);
                    sumDiff += Math.Abs(ang - ang2);
                    n++;
                }
            }
            ScanEdge(true);
            ScanEdge(false);
            return n > 0 ? sumDiff / n : 0;
        }

        private static ForensicTechniqueResult LaminationBandContinuity(Bitmap refB, Bitmap subB)
        {
            var t = new ForensicTechniqueResult
            {
                TechniqueId = "SEM_LAMINATION_BAND",
                Title = "Laminasyon / üst şerit sürekliliği (tam sayfa)",
                Description = "Üst ve alt marjda yatay gradyan tutarlılığı — laminate, rainbow on laminate veya baskı bandı kesintisi vekili."
            };
            double dr = HorizontalBandCoherence(refB);
            double ds = HorizontalBandCoherence(subB);
            double rel = Math.Abs(dr - ds) / (dr + ds + 1e-6);
            t.ScorePercent = Math.Round(Math.Max(0, 100 - rel * 100), 1);
            if (rel > 0.28)
                t.Findings.Add("Üst/alt bantta yatay yapı referanstan sapıyor — laminasyon çizgisi kesintisi, yeniden laminasyon veya tarama kayması olabilir.");
            if (!t.Findings.Any()) t.Findings.Add("Üst/alt marj bant profili uyumlu.");
            return t;
        }

        private static double HorizontalBandCoherence(Bitmap bmp)
        {
            int w = bmp.Width, h = bmp.Height;
            var g = GrayArray(bmp);
            int band = Math.Max(2, h / 35);
            double ScoreBand(int y0, int y1)
            {
                double rowStdSum = 0;
                int rows = 0;
                for (int y = y0; y < y1 && y < h - 1; y++)
                {
                    var row = new double[w - 2];
                    for (int x = 1; x < w - 1; x++)
                        row[x - 1] = Math.Abs(g[y * w + x + 1] - g[y * w + x - 1]);
                    if (row.Length > 0)
                    {
                        double m = row.Average();
                        rowStdSum += Math.Sqrt(row.Sum(v => (v - m) * (v - m)) / row.Length);
                        rows++;
                    }
                }
                return rows > 0 ? rowStdSum / rows : 0;
            }
            double top = ScoreBand(1, band);
            double bot = ScoreBand(Math.Max(1, h - band - 1), h - 1);
            return (top + bot) / 2;
        }

        private static ForensicTechniqueResult BackgroundPatternOutsideMask(Bitmap refB, Bitmap subB, List<Rectangle> excludeNormalized)
        {
            var t = new ForensicTechniqueResult
            {
                TechniqueId = "SEM_BACKGROUND_GUILLOCHE",
                Title = "Arka plan deseni sürekliliği (guilloche / baskı)",
                Description = "Maskelenmiş portre/metin dışında blok bazlı yapı — background pattern, see-through register veya baskı kopması vekili."
            };
            int w = refB.Width, step = Math.Max(12, w / 20);
            double SumDiff = 0;
            int cnt = 0;
            for (int y = 0; y + step <= refB.Height; y += step)
            {
                for (int x = 0; x + step <= refB.Width; x += step)
                {
                    var cell = new Rectangle(x, y, step, step);
                    if (excludeNormalized.Any(er => er.IntersectsWith(cell))) continue;
                    double mr = BlockMeanGrad(refB, cell);
                    double ms = BlockMeanGrad(subB, cell);
                    SumDiff += Math.Abs(mr - ms) / (mr + ms + 1e-6);
                    cnt++;
                }
            }
            double avg = cnt > 0 ? SumDiff / cnt : 0;
            t.ScorePercent = Math.Round(Math.Max(0, 100 - avg * 130), 1);
            if (avg > 0.22)
                t.Findings.Add("Arka plan bölgelerinde yapı referanstan kopuk — guilloche / offset baskı sürekliliği bozulmuş olabilir.");
            if (!t.Findings.Any()) t.Findings.Add("Arka plan desen alanlarında yapısal uyum iyi.");
            return t;
        }

        private static double BlockMeanGrad(Bitmap bmp, Rectangle cell)
        {
            var g = GrayArray(bmp);
            double s = 0;
            int n = 0;
            for (int y = cell.Top + 1; y < cell.Bottom - 1 && y < bmp.Height - 1; y++)
            {
                for (int x = cell.Left + 1; x < cell.Right - 1 && x < bmp.Width - 1; x++)
                {
                    s += Math.Abs(g[y * bmp.Width + x + 1] - g[y * bmp.Width + x - 1])
                        + Math.Abs(g[(y + 1) * bmp.Width + x] - g[(y - 1) * bmp.Width + x]);
                    n++;
                }
            }
            return n > 0 ? s / n : 0;
        }

        private static ForensicTechniqueResult TextIntraLineIntensityUniformity(Bitmap refB, Bitmap subB, RegionType rt)
        {
            string label = rt == RegionType.PassportNumber ? "numara" : rt == RegionType.BirthDate ? "doğum tarihi" : "son kullanma";
            var t = new ForensicTechniqueResult
            {
                TechniqueId = "SEM_TEXT_LINE_" + rt,
                Title = "Aynı satırda karakter yoğunluğu (" + label + ")",
                Description = "Satır bazlı parlaklık yayılımı — dot matrix / laser / inkjet karışımı veya seçmeli tahrif vekili."
            };
            double vr = LineIntensitySpread(refB);
            double vs = LineIntensitySpread(subB);
            double rel = Math.Abs(vr - vs) / (Math.Max(vr, vs) + 1e-6);
            t.ScorePercent = Math.Round(Math.Max(0, 100 - rel * 90), 1);
            if (rel > 0.35)
                t.Findings.Add("Aynı metin satırında karakterler arası yoğunluk tutarsızlığı referanstan farklı — üst üste baskı veya rakam değişimi şüphesi.");
            if (!t.Findings.Any()) t.Findings.Add("Satır içi yoğunluk dağılımı referansla uyumlu.");
            return t;
        }

        private static double LineIntensitySpread(Bitmap bmp)
        {
            int w = bmp.Width, h = bmp.Height;
            var g = GrayArray(bmp);
            var rowSpread = new List<double>();
            for (int y = 1; y < h - 1; y++)
            {
                var vals = new List<double>();
                for (int x = 0; x < w; x++)
                    vals.Add(g[y * w + x]);
                double m = vals.Average();
                double st = Math.Sqrt(vals.Sum(v => (v - m) * (v - m)) / vals.Count);
                if (st > 4) rowSpread.Add(st);
            }
            return rowSpread.Any() ? rowSpread.Max() - rowSpread.Min() : 0;
        }

        private static ForensicTechniqueResult UvPortraitVsSurrounding(Bitmap refUv, Bitmap subUv, Rectangle refRect, Rectangle subRect)
        {
            var t = new ForensicTechniqueResult
            {
                TechniqueId = "SEM_UV_PORTRAIT_FIELD",
                Title = "UV altında portre alanı vs yüzey (floresan)",
                Description = "UV fluorescent ink / hi-lites: portre kutusu içi–dışı parlaklık farkının referansla karşılaştırılması."
            };
            refRect.Intersect(new Rectangle(0, 0, refUv.Width, refUv.Height));
            subRect.Intersect(new Rectangle(0, 0, subUv.Width, subUv.Height));
            double dr = InsideOutsideMeanDiff(refUv, Inflate(refRect, refUv.Width, refUv.Height, 1.08));
            double ds = InsideOutsideMeanDiff(subUv, Inflate(subRect, subUv.Width, subUv.Height, 1.08));
            double rel = Math.Abs(dr - ds) / (Math.Abs(dr) + Math.Abs(ds) + 1e-6);
            t.ScorePercent = Math.Round(Math.Max(0, 100 - rel * 85), 1);
            if (rel > 0.35)
                t.Findings.Add("UV altında portre alanı geri kalan yüzeye göre beklenenden farklı davranıyor — UV mürekkep / floresan özellik uyumsuzluğu.");
            if (!t.Findings.Any()) t.Findings.Add("UV portre–alan kontrastı referansla uyumlu.");
            return t;
        }

        private static Rectangle Inflate(Rectangle r, int maxW, int maxH, double factor)
        {
            int cx = r.X + r.Width / 2;
            int cy = r.Y + r.Height / 2;
            int nw = (int)(r.Width * factor);
            int nh = (int)(r.Height * factor);
            int x = Math.Max(0, cx - nw / 2);
            int y = Math.Max(0, cy - nh / 2);
            nw = Math.Min(maxW - x, nw);
            nh = Math.Min(maxH - y, nh);
            return new Rectangle(x, y, nw, nh);
        }

        private static double InsideOutsideMeanDiff(Bitmap bmp, Rectangle inner)
        {
            inner.Intersect(new Rectangle(0, 0, bmp.Width, bmp.Height));
            var g = GrayArray(bmp);
            double sIn = 0;
            int cIn = 0;
            double sOut = 0;
            int cOut = 0;
            for (int y = 0; y < bmp.Height; y++)
            {
                for (int x = 0; x < bmp.Width; x++)
                {
                    double gv = g[y * bmp.Width + x];
                    if (inner.Contains(x, y)) { sIn += gv; cIn++; }
                    else { sOut += gv; cOut++; }
                }
            }
            if (cIn == 0 || cOut == 0) return 0;
            return sIn / cIn - sOut / cOut;
        }

        private static ForensicTechniqueResult IrPortraitContrastVsField(Bitmap refIr, Bitmap subIr, Rectangle refRect, Rectangle subRect)
        {
            var t = new ForensicTechniqueResult
            {
                TechniqueId = "SEM_IR_PORTRAIT_FIELD",
                Title = "IR altında portre kontrastı vs alan",
                Description = "IR fluorescent / metameric mürekkep ve kağıt emilimi: portre bölgesi lokal tonal fark vekili."
            };
            refRect.Intersect(new Rectangle(0, 0, refIr.Width, refIr.Height));
            subRect.Intersect(new Rectangle(0, 0, subIr.Width, subIr.Height));
            double dr = InsideOutsideMeanDiff(refIr, Inflate(refRect, refIr.Width, refIr.Height, 1.06));
            double ds = InsideOutsideMeanDiff(subIr, Inflate(subRect, subIr.Width, subIr.Height, 1.06));
            double rel = Math.Abs(dr - ds) / (Math.Abs(dr) + Math.Abs(ds) + 1e-6);
            t.ScorePercent = Math.Round(Math.Max(0, 100 - rel * 85), 1);
            if (rel > 0.35)
                t.Findings.Add("IR görüntüsünde portre bölgesi alanla beklenen kontrastı vermiyor — IR özellikli baskı veya foto değişimi olası.");
            if (!t.Findings.Any()) t.Findings.Add("IR portre–alan kontrastı referansla uyumlu.");
            return t;
        }

        private static ForensicTechniqueResult UvGlobalIrregularity(Bitmap refUv, Bitmap subUv)
        {
            var t = new ForensicTechniqueResult
            {
                TechniqueId = "SEM_UV_IRREGULAR",
                Title = "UV altında düzensiz kararma / parlama",
                Description = "Yerel UV yoğunluğu değişkenliği — düzensiz floresan, leke veya mürekkep homojenliği kaybı."
            };
            double vr = LocalVarianceSpread(refUv);
            double vs = LocalVarianceSpread(subUv);
            double rel = Math.Abs(vr - vs) / (Math.Max(vr, vs) + 1e-6);
            t.ScorePercent = Math.Round(Math.Max(0, 100 - rel * 95), 1);
            if (rel > 0.4)
                t.Findings.Add("UV yüzeyinde referansa göre düzensiz parlama/kararma deseni — lokal müdahale veya kağıt/mürekkep farkı.");
            if (!t.Findings.Any()) t.Findings.Add("UV homojenlik profili referansla uyumlu.");
            return t;
        }

        private static double LocalVarianceSpread(Bitmap bmp)
        {
            int w = bmp.Width, h = bmp.Height, rad = 2;
            var g = GrayArray(bmp);
            var vars = new List<double>();
            for (int y = rad; y < h - rad; y += 2)
            {
                for (int x = rad; x < w - rad; x += 2)
                {
                    var vals = new List<double>();
                    for (int dy = -rad; dy <= rad; dy++)
                        for (int dx = -rad; dx <= rad; dx++)
                            vals.Add(g[(y + dy) * w + x + dx]);
                    double m = vals.Average();
                    vars.Add(vals.Sum(v => (v - m) * (v - m)) / vals.Count);
                }
            }
            if (!vars.Any()) return 0;
            return vars.Max() - vars.Min();
        }

        private static ForensicTechniqueResult IrTonalPatchiness(Bitmap refIr, Bitmap subIr)
        {
            var t = new ForensicTechniqueResult
            {
                TechniqueId = "SEM_IR_TONAL",
                Title = "IR yerel tonal parçalılık",
                Description = "Büyük blok ortalamalarının yayılımı — lokal emilim farkı, güvenlik baskı katmanları."
            };
            double vr = BlockMeanSpread(refIr, 14);
            double vs = BlockMeanSpread(subIr, 14);
            double rel = Math.Abs(vr - vs) / (Math.Max(vr, vs) + 1e-6);
            t.ScorePercent = Math.Round(Math.Max(0, 100 - rel * 90), 1);
            if (rel > 0.38)
                t.Findings.Add("IR görüntüsünde lokal tonal parçalanma referanstan farklı — bölgesel tahrif veya farklı IR geçirgenliği.");
            if (!t.Findings.Any()) t.Findings.Add("IR tonal yapı referansla uyumlu.");
            return t;
        }

        private static double BlockMeanSpread(Bitmap bmp, int block)
        {
            int w = bmp.Width, h = bmp.Height;
            var g = GrayArray(bmp);
            var means = new List<double>();
            for (int y = 0; y + block <= h; y += block)
            {
                for (int x = 0; x + block <= w; x += block)
                {
                    double s = 0;
                    for (int dy = 0; dy < block; dy++)
                        for (int dx = 0; dx < block; dx++)
                            s += g[(y + dy) * w + x + dx];
                    means.Add(s / (block * block));
                }
            }
            if (means.Count < 2) return 0;
            return means.Max() - means.Min();
        }

        #endregion

        #region Güvenlik İpliği Analizleri

        private static ForensicTechniqueResult SecurityThreadVisibleContinuity(Bitmap refB, Bitmap subB)
        {
            var t = new ForensicTechniqueResult
            {
                TechniqueId = "SEM_THREAD_VIS_CONTINUITY",
                Title = "Güvenlik ipliği — VIS süreklilik ve konum",
                Description = "Dikey yüksek kontrast şerit enerjisi (embedded/windowed thread, metallic stripe). İplik kesintisi, kayması veya yokluğu sinyal verir."
            };

            double[] rProf = VerticalStripEnergyProfile(refB);
            double[] sProf = VerticalStripEnergyProfile(subB);

            int rPeak = PeakIndex(rProf);
            int sPeak = PeakIndex(sProf);
            double rPeakVal = rProf.Length > 0 ? rProf[rPeak] : 0;
            double sPeakVal = sProf.Length > 0 ? sProf[sPeak] : 0;

            double posShift = Math.Abs(rPeak - sPeak) / (double)Math.Max(1, rProf.Length);
            double powDiff = Math.Abs(rPeakVal - sPeakVal) / (rPeakVal + sPeakVal + 1e-6);
            double rCont = ThreadContinuity(rProf, rPeak);
            double sCont = ThreadContinuity(sProf, sPeak);
            double contDiff = Math.Abs(rCont - sCont);

            double score = Math.Max(0, 100 - posShift * 120 - powDiff * 60 - contDiff * 80);
            t.ScorePercent = Math.Round(score, 1);

            if (posShift > 0.06)
                t.Findings.Add($"İplik konumu referanstan kaymış (normalise fark {posShift:F2}) — iplik yerleşimi veya belge hizası farklı.");
            if (powDiff > 0.30)
                t.Findings.Add($"İplik kontrast gücü referanstan farklı (%{powDiff * 100:F0} sapma) — metalik/holografik şerit beklenen yoğunluğu vermiyor.");
            if (contDiff > 0.35)
                t.Findings.Add("İplik sürekliliği bozuk — windowed thread pencere dizisi veya embedded thread kopuk görünüyor.");
            if (score < 55)
                t.Findings.Add("Güvenlik ipliği VIS analizinde belirgin uyumsuzluk — operatör elle kontrol etmeli.");
            if (!t.Findings.Any())
                t.Findings.Add("Güvenlik ipliği VIS konumu ve sürekliliği referansla uyumlu.");
            return t;
        }

        private static ForensicTechniqueResult SecurityThreadPageIntegrity(Bitmap refB, Bitmap subB)
        {
            var t = new ForensicTechniqueResult
            {
                TechniqueId = "SEM_THREAD_PAGE_INTEGRITY",
                Title = "Güvenlik ipliği — sayfa entegrasyon bütünlüğü",
                Description = "İplik kenarı boyunca kağıt lif/doku geçiş tutarlılığı. Sahte yapıştırma veya baskı uygulamalarında iplik–kağıt sınırında mikro doku kopar."
            };

            double[] rProf = VerticalStripEnergyProfile(refB);
            double[] sProf = VerticalStripEnergyProfile(subB);
            int rPeak = PeakIndex(rProf);
            int sPeak = PeakIndex(sProf);

            double rInteg = ThreadPageTransitionScore(refB, rPeak, rProf.Length);
            double sInteg = ThreadPageTransitionScore(subB, sPeak, sProf.Length);

            double rel = Math.Abs(rInteg - sInteg) / (Math.Max(rInteg, sInteg) + 1e-6);
            t.ScorePercent = Math.Round(Math.Max(0, 100 - rel * 110), 1);

            if (rel > 0.28)
                t.Findings.Add("İplik–kağıt geçiş bölgesinde mikro doku tutarsızlığı — iplik basılmış veya yapıştırılmış olabilir (embedded değil).");
            if (rel > 0.50)
                t.Findings.Add("Güçlü geçiş bütünlüğü bozulması — ipliğin kağıda entegre olmadığı (surface application) kuvvetle şüpheleniliyor.");
            if (!t.Findings.Any())
                t.Findings.Add("İplik–sayfa geçiş bütünlüğü referansla uyumlu.");
            return t;
        }

        private static ForensicTechniqueResult SecurityThreadUvReaction(Bitmap refUv, Bitmap subUv)
        {
            var t = new ForensicTechniqueResult
            {
                TechniqueId = "SEM_THREAD_UV_REACTION",
                Title = "Güvenlik ipliği — UV floresan tepkimesi",
                Description = "UV altında iplik şeridinin floresan yoğunluğu ve deseni. Orijinal thread karakteristik parlama/sönüklük gösterir; sahte veya yüzey baskısı bu tepkimeyi vermez."
            };

            double[] rProf = VerticalStripEnergyProfile(refUv);
            double[] sProf = VerticalStripEnergyProfile(subUv);
            int rPeak = PeakIndex(rProf);
            int sPeak = PeakIndex(sProf);

            double rUvInt = rProf.Length > 0 ? rProf[rPeak] : 0;
            double sUvInt = sProf.Length > 0 ? sProf[sPeak] : 0;
            double intDiff = Math.Abs(rUvInt - sUvInt) / (rUvInt + sUvInt + 1e-6);

            double corr = ProfileCorrelation(rProf, sProf);

            double score = Math.Max(0, 100 - intDiff * 70 - (1 - corr) * 60);
            t.ScorePercent = Math.Round(score, 1);

            if (intDiff > 0.25)
                t.Findings.Add($"UV iplik floresan yoğunluğu referanstan belirgin farklı (%{intDiff * 100:F0} sapma) — UV reaktif mürekkep eksikliği veya farklı materyal.");
            if (corr < 0.65)
                t.Findings.Add($"UV iplik desen korelasyonu düşük ({corr:F2}) — iplik UV karakteristiği referans belgeyle uyuşmuyor.");
            if (score < 55)
                t.Findings.Add("UV altında iplik tepkimesi yetersiz — güvenlik iplikleri (UV-fluorescing thread) doğrulanamadı.");
            if (!t.Findings.Any())
                t.Findings.Add("UV iplik floresan profili referansla uyumlu.");
            return t;
        }

        private static ForensicTechniqueResult SecurityThreadHorizontalVisibleLine(Bitmap refB, Bitmap subB)
        {
            var t = new ForensicTechniqueResult
            {
                TechniqueId = "SEM_THREAD_VIS_HORIZONTAL",
                Title = "Güvenlik ipliği — VIS yatay çizgi sürekliliği",
                Description = "Yatay güvenlik ipliği / dikişi: satır bazlı kenar enerjisi profili. Parlak yatay bant (UV fluorescent thread, metallic sewn thread) varlığı ve sürekliliği karşılaştırılır."
            };

            double[] rProf = HorizontalStripEnergyProfile(refB);
            double[] sProf = HorizontalStripEnergyProfile(subB);

            int rPeak = PeakIndex(rProf);
            int sPeak = PeakIndex(sProf);
            double rPeakVal = rProf.Length > 0 ? rProf[rPeak] : 0;
            double sPeakVal = sProf.Length > 0 ? sProf[sPeak] : 0;

            double posShift = Math.Abs(rPeak - sPeak) / (double)Math.Max(1, rProf.Length);
            double powDiff = Math.Abs(rPeakVal - sPeakVal) / (rPeakVal + sPeakVal + 1e-6);
            double rCont = ThreadContinuity(rProf, rPeak);
            double sCont = ThreadContinuity(sProf, sPeak);
            double contDiff = Math.Abs(rCont - sCont);

            double score = Math.Max(0, 100 - posShift * 120 - powDiff * 65 - contDiff * 80);
            t.ScorePercent = Math.Round(score, 1);

            if (posShift > 0.06)
                t.Findings.Add($"Yatay iplik konumu referanstan kaymış (fark {posShift:F2}) — dikişin yeri veya belge hizası farklı.");
            if (powDiff > 0.30)
                t.Findings.Add($"Yatay iplik/dikiş kontrast gücü referanstan farklı (%{powDiff * 100:F0} sapma) — UV-floresan veya metalik dikiş beklenen parlaklığı vermiyor.");
            if (contDiff > 0.30)
                t.Findings.Add("Yatay iplik sürekliliği bozuk — güvenlik dikişi kopuk veya eksik görünüyor.");
            if (score < 55)
                t.Findings.Add("Yatay güvenlik ipliği / dikişi VIS analizinde belirgin uyumsuzluk — UV altında floresan tepkimesi de kontrol edilmeli.");
            if (!t.Findings.Any())
                t.Findings.Add("Yatay güvenlik ipliği / dikişi VIS sürekliliği referansla uyumlu.");
            return t;
        }

        private static ForensicTechniqueResult SecurityThreadHorizontalUvFluorescence(Bitmap refUv, Bitmap subUv)
        {
            var t = new ForensicTechniqueResult
            {
                TechniqueId = "SEM_THREAD_UV_HORIZONTAL",
                Title = "Güvenlik ipliği — UV yatay floresan band",
                Description = "UV altında yatay parlak dikiş/iplik bandı: satır parlaklık profili. Gerçek UV-floresan güvenlik ipliği referansta belirgin ışıltı verir; sahtede bu tepkime yoktur veya çok zayıftır."
            };

            double[] rProf = HorizontalBrightnessProfile(refUv);
            double[] sProf = HorizontalBrightnessProfile(subUv);

            int rPeak = PeakIndex(rProf);
            int sPeak = PeakIndex(sProf);
            double rPeakVal = rProf.Length > 0 ? rProf[rPeak] : 0;
            double sPeakVal = sProf.Length > 0 ? sProf[sPeak] : 0;

            int searchY = rPeak;
            double sAtRef = (sProf.Length > searchY && searchY >= 0) ? sProf[searchY] : sPeakVal;
            double fluorDrop = (rPeakVal - sAtRef) / (rPeakVal + 1e-6);

            double posShift = Math.Abs(rPeak - sPeak) / (double)Math.Max(1, rProf.Length);
            double corr = ProfileCorrelation(rProf, sProf);

            double score = Math.Max(0, 100 - Math.Max(0, fluorDrop) * 90 - posShift * 60 - (1 - corr) * 40);
            t.ScorePercent = Math.Round(score, 1);

            if (fluorDrop > 0.35)
                t.Findings.Add($"UV'de yatay iplik floresan parlaklığı referanstan belirgin düşük (%{fluorDrop * 100:F0} kayıp) — UV-floresan güvenlik ipliği sahtede tepkime vermiyor.");
            if (fluorDrop > 0.60)
                t.Findings.Add("Kritik UV floresan kaybı: yatay güvenlik ipliği/dikişi UV altında neredeyse görünmüyor — sahtecilik güçlü şüphesi.");
            if (posShift > 0.07)
                t.Findings.Add($"UV yatay band konumu farklı (fark {posShift:F2}) — iplik pozisyonu veya belge hizası uyuşmuyor.");
            if (corr < 0.55)
                t.Findings.Add($"UV yatay profil korelasyonu düşük ({corr:F2}) — floresan desen referansla uyuşmuyor.");
            if (score < 55)
                t.Findings.Add("UV yatay floresan band analizi: belirgin uyumsuzluk tespit edildi — operatör UV altında fiziksel inceleme yapmalı.");
            if (!t.Findings.Any())
                t.Findings.Add("UV yatay floresan band referansla uyumlu.");
            return t;
        }

        #endregion

        #region Profil Hesaplamaları

        private static double[] VerticalStripEnergyProfile(Bitmap bmp)
        {
            int w = bmp.Width, h = bmp.Height;
            var g = GrayArray(bmp);
            var profile = new double[w];
            for (int x = 1; x < w - 1; x++)
            {
                double colEnergy = 0;
                for (int y = 1; y < h - 1; y++)
                {
                    double dx = Math.Abs(g[y * w + x + 1] - g[y * w + x - 1]);
                    double dy = Math.Abs(g[(y + 1) * w + x] - g[(y - 1) * w + x]);
                    colEnergy += Math.Sqrt(dx * dx + dy * dy);
                }
                profile[x] = colEnergy / (h - 2);
            }
            return profile;
        }

        private static double[] HorizontalStripEnergyProfile(Bitmap bmp)
        {
            int w = bmp.Width, h = bmp.Height;
            var g = GrayArray(bmp);
            var profile = new double[h];
            for (int y = 1; y < h - 1; y++)
            {
                double rowEnergy = 0;
                for (int x = 1; x < w - 1; x++)
                {
                    double dx = Math.Abs(g[y * w + x + 1] - g[y * w + x - 1]);
                    double dy = Math.Abs(g[(y + 1) * w + x] - g[(y - 1) * w + x]);
                    rowEnergy += Math.Sqrt(dx * dx + dy * dy);
                }
                profile[y] = rowEnergy / (w - 2);
            }
            return profile;
        }

        private static double[] HorizontalBrightnessProfile(Bitmap bmp)
        {
            int w = bmp.Width, h = bmp.Height;
            var g = GrayArray(bmp);
            var profile = new double[h];
            for (int y = 0; y < h; y++)
            {
                double sum = 0;
                for (int x = 0; x < w; x++)
                    sum += g[y * w + x];
                profile[y] = sum / w;
            }
            return profile;
        }

        private static int PeakIndex(double[] profile)
        {
            if (profile == null || profile.Length == 0) return 0;
            int best = 0;
            double bestVal = 0;
            int win = 5;
            for (int i = win; i < profile.Length - win; i++)
            {
                double s = 0;
                for (int j = -win; j <= win; j++) s += profile[i + j];
                double avg = s / (2 * win + 1);
                if (avg > bestVal) { bestVal = avg; best = i; }
            }
            return best;
        }

        private static double ThreadContinuity(double[] profile, int peak)
        {
            if (profile.Length < 3) return 0;
            double maxVal = profile.Max() + 1e-6;
            double threshold = maxVal * 0.5;
            int halfW = Math.Max(3, profile.Length / 20);
            int lo = Math.Max(0, peak - halfW);
            int hi = Math.Min(profile.Length - 1, peak + halfW);
            int above = 0;
            for (int i = lo; i <= hi; i++)
                if (profile[i] >= threshold) above++;
            return (double)above / (hi - lo + 1);
        }

        private static double ThreadPageTransitionScore(Bitmap bmp, int peakCol, int totalCols)
        {
            int w = bmp.Width, h = bmp.Height;
            var g = GrayArray(bmp);
            int halfW = Math.Max(2, w / 25);
            double score = 0;
            int n = 0;
            foreach (int edge in new[] { peakCol - halfW, peakCol + halfW })
            {
                if (edge < 1 || edge >= w - 1) continue;
                for (int y = 1; y < h - 1; y++)
                {
                    double lap = -4 * g[y * w + edge]
                                 + g[(y - 1) * w + edge] + g[(y + 1) * w + edge]
                                 + g[y * w + edge - 1] + g[y * w + edge + 1];
                    score += Math.Abs(lap);
                    n++;
                }
            }
            return n > 0 ? score / n : 0;
        }

        private static double ProfileCorrelation(double[] a, double[] b)
        {
            int len = Math.Min(a.Length, b.Length);
            if (len < 2) return 0;
            double ma = 0, mb = 0;
            for (int i = 0; i < len; i++) { ma += a[i]; mb += b[i]; }
            ma /= len; mb /= len;
            double num = 0, da = 0, db = 0;
            for (int i = 0; i < len; i++)
            {
                double ai = a[i] - ma, bi = b[i] - mb;
                num += ai * bi; da += ai * ai; db += bi * bi;
            }
            double denom = Math.Sqrt(da * db);
            return denom < 1e-10 ? 0 : Math.Max(0, Math.Min(1, num / denom));
        }

        private static unsafe double[] GrayArray(Bitmap bmp)
        {
            int w = bmp.Width, h = bmp.Height;
            var d = bmp.LockBits(new Rectangle(0, 0, w, h), ImageLockMode.ReadOnly, bmp.PixelFormat);
            var arr = new double[w * h];
            try
            {
                int bpp = Image.GetPixelFormatSize(bmp.PixelFormat) / 8;
                byte* p0 = (byte*)d.Scan0;
                for (int y = 0; y < h; y++)
                {
                    byte* row = p0 + y * d.Stride;
                    for (int x = 0; x < w; x++)
                    {
                        byte* p = row + x * bpp;
                        arr[y * w + x] = p[2] * 0.299 + p[1] * 0.587 + p[0] * 0.114;
                    }
                }
            }
            finally { bmp.UnlockBits(d); }
            return arr;
        }

        #endregion
    }
}
