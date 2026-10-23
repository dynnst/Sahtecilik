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
    /// Görünür ışık, UV ve IR kanallarında hızlı piksel tabanlı benzerlik analizi yapar.
    /// Not: Bu servis, ForensicAnalysisEngine ile aynı işlevlerin bir kısmını tekrarlar.
    /// İleri düzey adli teknikler için ForensicAnalysisService kullanılması önerilir.
    /// </summary>
    public class ImageComparisonService : IImageComparisonService
    {
        private const int NormSize = 120;
        private const int ColorTolerance = 30;
        private const int MaxShift = 3;

        public DocumentAnalysisReport Analyze(
            string refVisPath, string refUvPath, string refIrPath,
            string subVisPath, string subUvPath, string subIrPath,
            IEnumerable<DocumentRegion> regions)
        {
            var report = new DocumentAnalysisReport();

            var visResult = AnalyzeVisibleLight(refVisPath, subVisPath);
            if (visResult.ChannelAvailable) report.Results.Add(visResult);

            var uvResult = AnalyzeUvLight(refUvPath, subUvPath);
            if (uvResult.ChannelAvailable) report.Results.Add(uvResult);

            var irResult = AnalyzeIrImage(refIrPath, subIrPath);
            if (irResult.ChannelAvailable) report.Results.Add(irResult);

            return report;
        }

        public IList<RegionComparisonResult> Compare(
            string refImagePhysicalPath,
            string submittedImagePhysicalPath,
            IEnumerable<DocumentRegion> regions)
        {
            var results = new List<RegionComparisonResult>();
            if (!Exists(refImagePhysicalPath) || !Exists(submittedImagePhysicalPath))
                return results;

            using (var refBmp = SafeLoad(refImagePhysicalPath))
            using (var subBmp = SafeLoad(submittedImagePhysicalPath))
            {
                if (refBmp == null || subBmp == null) return results;

                double scaleX = (double)subBmp.Width / refBmp.Width;
                double scaleY = (double)subBmp.Height / refBmp.Height;

                foreach (var region in regions)
                {
                    var scaledRegion = new DocumentRegion
                    {
                        Id = region.Id,
                        RegionType = region.RegionType,
                        CustomRegionName = region.CustomRegionName,
                        X = (int)Math.Round(region.X * scaleX),
                        Y = (int)Math.Round(region.Y * scaleY),
                        Width = (int)Math.Max(1, Math.Round(region.Width * scaleX)),
                        Height = (int)Math.Max(1, Math.Round(region.Height * scaleY))
                    };

                    using (var rc = CropRegion(refBmp, region))
                    using (var sc = CropRegion(subBmp, scaledRegion))
                    {
                        if (rc == null || sc == null) continue;

                        string refBase64 = "", subBase64 = "";
                        using (var ms1 = new MemoryStream())
                        {
                            rc.Save(ms1, ImageFormat.Jpeg);
                            refBase64 = "data:image/jpeg;base64," + Convert.ToBase64String(ms1.ToArray());
                        }
                        using (var ms2 = new MemoryStream())
                        {
                            sc.Save(ms2, ImageFormat.Jpeg);
                            subBase64 = "data:image/jpeg;base64," + Convert.ToBase64String(ms2.ToArray());
                        }

                        using (var rn = Normalize(rc, NormSize, NormSize))
                        using (var sn = Normalize(sc, NormSize, NormSize))
                        {
                            double similarity = PixelSimilarityWithShift(rn, sn, ColorTolerance, MaxShift);
                            double rounded = Math.Round(similarity, 1);
                            results.Add(new RegionComparisonResult
                            {
                                RegionId = region.Id,
                                RegionType = region.RegionType,
                                SimilarityPercent = rounded,
                                RefCropBase64 = refBase64,
                                SubCropBase64 = subBase64,
                                Findings = BuildRegionFindings(region.RegionType, rounded)
                            });
                        }
                    }
                }
            }
            return results;
        }

        public RegionComparisonResult CompareCustomRegion(
            string refImagePhysicalPath,
            string submittedImagePhysicalPath,
            DocumentRegion refRegion,
            DocumentRegion userSelectedRegion)
        {
            if (!Exists(refImagePhysicalPath) || !Exists(submittedImagePhysicalPath))
                return null;

            using (var refBmp = SafeLoad(refImagePhysicalPath))
            using (var subBmp = SafeLoad(submittedImagePhysicalPath))
            {
                if (refBmp == null || subBmp == null) return null;

                using (var rc = CropRegion(refBmp, refRegion))
                using (var sc = CropRegion(subBmp, userSelectedRegion))
                {
                    if (rc == null || sc == null) return null;

                    string refBase64 = "", subBase64 = "";
                    using (var ms1 = new MemoryStream())
                    {
                        rc.Save(ms1, ImageFormat.Jpeg);
                        refBase64 = "data:image/jpeg;base64," + Convert.ToBase64String(ms1.ToArray());
                    }
                    using (var ms2 = new MemoryStream())
                    {
                        sc.Save(ms2, ImageFormat.Jpeg);
                        subBase64 = "data:image/jpeg;base64," + Convert.ToBase64String(ms2.ToArray());
                    }

                    using (var rn = Normalize(rc, NormSize, NormSize))
                    using (var sn = Normalize(sc, NormSize, NormSize))
                    {
                        double similarity = PixelSimilarityWithShift(rn, sn, ColorTolerance, MaxShift);
                        double rounded = Math.Round(similarity, 1);
                        return new RegionComparisonResult
                        {
                            RegionId = refRegion.Id,
                            RegionType = refRegion.RegionType,
                            SimilarityPercent = rounded,
                            RefCropBase64 = refBase64,
                            SubCropBase64 = subBase64,
                            Findings = BuildRegionFindings(refRegion.RegionType, rounded)
                        };
                    }
                }
            }
        }

        #region Kanallara özel analizler

        private ChannelAnalysisResult AnalyzeVisibleLight(string refPath, string subPath)
        {
            var result = MakeResult(AnalysisType.InkJetPrint, "Görünür Işık (VIS)",
                "Görünür ışık altında belge uyuşmazlığı ve renk tutarlılığı", ImageChannel.Visible);

            if (!LoadBoth(refPath, subPath, out var refBmp, out var subBmp))
            {
                result.ChannelAvailable = false;
                return result;
            }

            using (refBmp) using (subBmp)
            using (var rn = Normalize(refBmp, NormSize, NormSize))
            using (var sn = Normalize(subBmp, NormSize, NormSize))
            {
                var refStats = GetColorStatsLockBits(rn);
                var subStats = GetColorStatsLockBits(sn);
                double sim = PixelSimilarityWithShift(rn, sn, ColorTolerance, MaxShift);
                result.SimilarityPercent = Math.Round(sim, 1);

                double brightDiff = Math.Abs(refStats.Brightness - subStats.Brightness);
                if (brightDiff > 25)
                    result.Findings.Add($"Parlaklık farkı: Referans {refStats.Brightness:F0}, İncelenen {subStats.Brightness:F0}");

                double satDiff = Math.Abs(refStats.Saturation - subStats.Saturation);
                if (satDiff > 20)
                    result.Findings.Add($"Renk doygunluğu farkı: {satDiff:F0} birim");

                DescribeColorShift(refStats, subStats, result.Findings);

                if (sim < 80)
                    result.Findings.Add($"Piksel uyuşmazlığı tespit edildi: %{100 - sim:F1} farklılık");

                if (!result.Findings.Any())
                    result.Findings.Add("Görünür ışık altında belge referansla uyumlu");
            }
            return result;
        }

        private ChannelAnalysisResult AnalyzeUvLight(string refPath, string subPath)
        {
            var result = MakeResult(AnalysisType.UvLight, "UV Işık",
                "UV floresan mürekkep reaktivitesi", ImageChannel.UV);

            if (!LoadBoth(refPath, subPath, out var refBmp, out var subBmp))
            {
                result.ChannelAvailable = false;
                return result;
            }

            using (refBmp) using (subBmp)
            using (var refGray = ToGrayscale(refBmp))
            using (var subGray = ToGrayscale(subBmp))
            using (var rn = Normalize(refGray, NormSize, NormSize))
            using (var sn = Normalize(subGray, NormSize, NormSize))
            {
                double refGlow = BrightPixelRatioOtsu(rn);
                double subGlow = BrightPixelRatioOtsu(sn);
                double sim = PixelSimilarityWithShift(rn, sn, ColorTolerance, MaxShift);
                result.SimilarityPercent = Math.Round(sim, 1);

                double glowDiff = Math.Abs(refGlow - subGlow);
                if (glowDiff > 10)
                    result.Findings.Add($"UV floresans oranı farkı: Referans %{refGlow:F0}, İncelenen %{subGlow:F0} - UV mürekkep miktarı farklı");

                if (subGlow < refGlow - 15)
                    result.Findings.Add("UV reaktif alan belirgin şekilde daha düşük - UV güvenlik mürekkebi eksik veya sahte");

                if (sim < 80)
                    result.Findings.Add($"UV desen %{100 - sim:F1} oranında uyumsuz - UV güvenlik özelliği doğrulanamadı");

                if (!result.Findings.Any())
                    result.Findings.Add("UV floresan desen ve yoğunluk referans belge ile uyumlu");
            }
            return result;
        }

        private ChannelAnalysisResult AnalyzeIrImage(string refPath, string subPath)
        {
            var result = MakeResult(AnalysisType.IrImage, "IR Görüntü",
                "Kızılötesi geçirgenlik ve IR absorpsiyon deseni", ImageChannel.IR);

            if (!LoadBoth(refPath, subPath, out var refBmp, out var subBmp))
            {
                result.ChannelAvailable = false;
                return result;
            }

            using (refBmp) using (subBmp)
            using (var refGray = ToGrayscale(refBmp))
            using (var subGray = ToGrayscale(subBmp))
            using (var rn = Normalize(refGray, NormSize, NormSize))
            using (var sn = Normalize(subGray, NormSize, NormSize))
            {
                double refIrDensity = BrightPixelRatioOtsu(rn);
                double subIrDensity = BrightPixelRatioOtsu(sn);
                double sim = PixelSimilarityWithShift(rn, sn, 20, MaxShift);
                result.SimilarityPercent = Math.Round(sim, 1);

                double irDiff = Math.Abs(refIrDensity - subIrDensity);
                if (irDiff > 10)
                    result.Findings.Add($"IR geçirgenlik farkı: Referans %{refIrDensity:F0}, İncelenen %{subIrDensity:F0} - kağıt veya mürekkep IR özelliği farklı");

                if (subIrDensity > refIrDensity + 15)
                    result.Findings.Add("IR absorpsiyon beklenenden düşük - IR bloklayan güvenlik mürekkebi eksik");

                if (sim < 80)
                    result.Findings.Add($"IR desen %{100 - sim:F1} farklı - IR görünmez yazı veya güvenlik özelliği doğrulanamadı");

                if (!result.Findings.Any())
                    result.Findings.Add("IR absorpsiyon deseni referans belge ile uyumlu");
            }
            return result;
        }

        #endregion

        #region Yardımcı metotlar

        private static ChannelAnalysisResult MakeResult(AnalysisType type, string label, string description, ImageChannel channel)
        {
            return new ChannelAnalysisResult
            {
                Type = type,
                TypeLabel = label,
                TypeDescription = description,
                RequiredChannel = channel,
                ChannelAvailable = true
            };
        }

        private static bool LoadBoth(string p1, string p2, out Bitmap b1, out Bitmap b2)
        {
            b1 = b2 = null;
            if (!Exists(p1) || !Exists(p2)) return false;
            b1 = SafeLoad(p1);
            b2 = SafeLoad(p2);
            if (b1 == null || b2 == null)
            {
                b1?.Dispose();
                b2?.Dispose();
                return false;
            }
            return true;
        }

        private static List<string> BuildRegionFindings(RegionType regionType, double similarity)
        {
            var findings = new List<string>();
            double diff = 100 - similarity;

            if (similarity >= 80)
            {
                switch (regionType)
                {
                    case RegionType.Photo: findings.Add("Fotoğraf referans belgeyle uyumlu."); break;
                    case RegionType.PassportNumber: findings.Add("Pasaport numarası alanı referansla eşleşiyor."); break;
                    case RegionType.BirthDate: findings.Add("Doğum tarihi alanı referansla uyumlu."); break;
                    case RegionType.ExpiryDate: findings.Add("Son kullanma tarihi alanı referansla uyumlu."); break;
                    default: findings.Add("Bölge referansla uyumlu."); break;
                }
                return findings;
            }

            findings.Add($"Bölge %{diff:F1} oranında referanstan farklı.");

            switch (regionType)
            {
                case RegionType.Photo:
                    if (similarity < 30)
                        findings.Add("Fotoğraftaki kişi referans belgedeki kişiyle uyuşmuyor — kimlik sahteciliği şüphesi.");
                    else if (similarity < 50)
                        findings.Add("Fotoğraf referansa göre önemli ölçüde farklı; fotoğraf değiştirilmiş olabilir.");
                    else
                        findings.Add("Fotoğraf kısmen farklı; ışık koşulları veya baskı kalitesi incelenmelidir.");
                    break;
                case RegionType.PassportNumber:
                    if (similarity < 50)
                        findings.Add("Pasaport numarası alanı referansla belirgin biçimde uyuşmuyor — numara değiştirilmiş olabilir.");
                    else
                        findings.Add("Pasaport numarası alanında kısmi farklılık tespit edildi; OCR veya baskı hatası olabilir.");
                    break;
                case RegionType.BirthDate:
                    if (similarity < 50)
                        findings.Add("Doğum tarihi alanı referanstan önemli ölçüde farklı — tarih değiştirilmiş olabilir.");
                    else
                        findings.Add("Doğum tarihi alanında kısmi uyuşmazlık; baskı veya yıpranma kaynaklı olabilir.");
                    break;
                case RegionType.ExpiryDate:
                    if (similarity < 50)
                        findings.Add("Son kullanma tarihi alanı referanstan önemli ölçüde farklı — tarih tahrif edilmiş olabilir.");
                    else
                        findings.Add("Son kullanma tarihi alanında kısmi uyuşmazlık; yıpranma veya üst yazma olabilir.");
                    break;
                default:
                    findings.Add("Bölgede belirgin uyuşmazlık tespit edildi.");
                    break;
            }

            if (similarity < 50)
                findings.Add("Manuel operatör incelemesi önerilir.");

            return findings;
        }

        private static bool Exists(string path) => !string.IsNullOrEmpty(path) && File.Exists(path);
        private static Bitmap SafeLoad(string path)
        {
            try { return ProtectedReferenceImageService.LoadBitmapSafe(path); }
            catch (Exception ex) { System.Diagnostics.Debug.WriteLine($"Resim yüklenemedi: {path} - {ex.Message}"); return null; }
        }

        private static Bitmap CropRegion(Bitmap src, DocumentRegion r)
        {
            try
            {
                int x = Math.Max(0, r.X);
                int y = Math.Max(0, r.Y);
                int w = Math.Min(r.Width, src.Width - x);
                int h = Math.Min(r.Height, src.Height - y);
                if (w <= 0 || h <= 0) return null;
                return src.Clone(new Rectangle(x, y, w, h), src.PixelFormat);
            }
            catch (Exception ex) { System.Diagnostics.Debug.WriteLine($"Kırpma hatası: {ex.Message}"); return null; }
        }

        private static Bitmap Normalize(Bitmap src, int w, int h)
        {
            var bmp = new Bitmap(w, h);
            using (var g = Graphics.FromImage(bmp))
            {
                g.InterpolationMode = InterpolationMode.HighQualityBicubic;
                g.DrawImage(src, 0, 0, w, h);
            }
            return bmp;
        }

        private static double PixelSimilarityWithShift(Bitmap b1, Bitmap b2, int tolerance, int maxShift)
        {
            if (b1.Width != b2.Width || b1.Height != b2.Height)
                return 0;

            int w = b1.Width, h = b1.Height;
            double bestSimilarity = 0;

            for (int dy = -maxShift; dy <= maxShift; dy++)
            {
                for (int dx = -maxShift; dx <= maxShift; dx++)
                {
                    int match = 0, total = 0;
                    var data1 = b1.LockBits(new Rectangle(0, 0, w, h), ImageLockMode.ReadOnly, b1.PixelFormat);
                    var data2 = b2.LockBits(new Rectangle(0, 0, w, h), ImageLockMode.ReadOnly, b2.PixelFormat);
                    unsafe
                    {
                        byte* ptr1 = (byte*)data1.Scan0;
                        byte* ptr2 = (byte*)data2.Scan0;
                        int bytesPerPixel = Image.GetPixelFormatSize(b1.PixelFormat) / 8;
                        for (int y = 0; y < h; y++)
                        {
                            int y2 = y + dy;
                            if (y2 < 0 || y2 >= h) continue;
                            for (int x = 0; x < w; x++)
                            {
                                int x2 = x + dx;
                                if (x2 < 0 || x2 >= w) continue;
                                byte* p1 = ptr1 + y * data1.Stride + x * bytesPerPixel;
                                byte* p2 = ptr2 + y2 * data2.Stride + x2 * bytesPerPixel;
                                int dr = Math.Abs(p1[2] - p2[2]);
                                int dg = Math.Abs(p1[1] - p2[1]);
                                int db = Math.Abs(p1[0] - p2[0]);
                                if (dr <= tolerance && dg <= tolerance && db <= tolerance)
                                    match++;
                                total++;
                            }
                        }
                    }
                    b1.UnlockBits(data1);
                    b2.UnlockBits(data2);
                    double sim = total == 0 ? 0 : (double)match / total * 100.0;
                    if (sim > bestSimilarity) bestSimilarity = sim;
                }
            }
            return bestSimilarity;
        }

        private static Bitmap ToGrayscale(Bitmap src)
        {
            var bmp = new Bitmap(src.Width, src.Height, PixelFormat.Format24bppRgb);
            var dataSrc = src.LockBits(new Rectangle(0, 0, src.Width, src.Height), ImageLockMode.ReadOnly, src.PixelFormat);
            var dataDst = bmp.LockBits(new Rectangle(0, 0, bmp.Width, bmp.Height), ImageLockMode.WriteOnly, bmp.PixelFormat);
            unsafe
            {
                byte* srcPtr = (byte*)dataSrc.Scan0;
                byte* dstPtr = (byte*)dataDst.Scan0;
                int srcStride = dataSrc.Stride;
                int dstStride = dataDst.Stride;
                int bytesPerPixel = 3;
                for (int y = 0; y < src.Height; y++)
                {
                    byte* srcRow = srcPtr + y * srcStride;
                    byte* dstRow = dstPtr + y * dstStride;
                    for (int x = 0; x < src.Width; x++)
                    {
                        byte r = srcRow[x * bytesPerPixel + 2];
                        byte g = srcRow[x * bytesPerPixel + 1];
                        byte b = srcRow[x * bytesPerPixel];
                        byte gray = (byte)(r * 0.299 + g * 0.587 + b * 0.114);
                        dstRow[x * bytesPerPixel] = gray;
                        dstRow[x * bytesPerPixel + 1] = gray;
                        dstRow[x * bytesPerPixel + 2] = gray;
                    }
                }
            }
            src.UnlockBits(dataSrc);
            bmp.UnlockBits(dataDst);
            return bmp;
        }

        private struct ColorStats
        {
            public double Brightness, Saturation, AvgR, AvgG, AvgB;
        }

        private static ColorStats GetColorStatsLockBits(Bitmap bmp)
        {
            long r = 0, g = 0, b = 0;
            int total = bmp.Width * bmp.Height;
            var data = bmp.LockBits(new Rectangle(0, 0, bmp.Width, bmp.Height), ImageLockMode.ReadOnly, bmp.PixelFormat);
            unsafe
            {
                byte* ptr = (byte*)data.Scan0;
                int stride = data.Stride;
                int bytesPerPixel = Image.GetPixelFormatSize(bmp.PixelFormat) / 8;
                for (int y = 0; y < bmp.Height; y++)
                {
                    byte* row = ptr + y * stride;
                    for (int x = 0; x < bmp.Width; x++)
                    {
                        byte* pixel = row + x * bytesPerPixel;
                        b += pixel[0];
                        g += pixel[1];
                        r += pixel[2];
                    }
                }
            }
            bmp.UnlockBits(data);
            double ar = (double)r / total;
            double ag = (double)g / total;
            double ab = (double)b / total;
            double brightness = (ar + ag + ab) / 3.0;
            double max = Math.Max(ar, Math.Max(ag, ab));
            double min = Math.Min(ar, Math.Min(ag, ab));
            double saturation = max == 0 ? 0 : (max - min) / max * 100.0;
            return new ColorStats { Brightness = brightness, Saturation = saturation, AvgR = ar, AvgG = ag, AvgB = ab };
        }

        private static void DescribeColorShift(ColorStats r, ColorStats s, List<string> findings)
        {
            double dr = Math.Abs(r.AvgR - s.AvgR);
            double dg = Math.Abs(r.AvgG - s.AvgG);
            double db = Math.Abs(r.AvgB - s.AvgB);
            double max = Math.Max(dr, Math.Max(dg, db));
            if (max < 15) return;
            if (dr == max)
                findings.Add($"Kırmızı kanal sapması: {dr:F0} birim - mürekkep renk dengesi farklı");
            else if (dg == max)
                findings.Add($"Yeşil kanal sapması: {dg:F0} birim - renk kalibrasyonu farklı");
            else
                findings.Add($"Mavi kanal sapması: {db:F0} birim - kağıt tonu veya baskı rengi farklı");
        }

        private static double BrightPixelRatioOtsu(Bitmap grayBmp)
        {
            int[] hist = new int[256];
            var data = grayBmp.LockBits(new Rectangle(0, 0, grayBmp.Width, grayBmp.Height), ImageLockMode.ReadOnly, grayBmp.PixelFormat);
            unsafe
            {
                byte* ptr = (byte*)data.Scan0;
                int stride = data.Stride;
                int bytesPerPixel = Image.GetPixelFormatSize(grayBmp.PixelFormat) / 8;
                for (int y = 0; y < grayBmp.Height; y++)
                {
                    byte* row = ptr + y * stride;
                    for (int x = 0; x < grayBmp.Width; x++)
                    {
                        byte intensity = row[x * bytesPerPixel];
                        hist[intensity]++;
                    }
                }
            }
            grayBmp.UnlockBits(data);

            int total = grayBmp.Width * grayBmp.Height;
            double sum = 0;
            for (int i = 0; i < 256; i++) sum += i * hist[i];
            double sumB = 0;
            int wB = 0, wF = 0;
            double varMax = 0;
            int threshold = 128;

            for (int t = 0; t < 256; t++)
            {
                wB += hist[t];
                if (wB == 0) continue;
                wF = total - wB;
                if (wF == 0) break;
                sumB += t * hist[t];
                double mB = sumB / wB;
                double mF = (sum - sumB) / wF;
                double between = wB * wF * (mB - mF) * (mB - mF);
                if (between > varMax)
                {
                    varMax = between;
                    threshold = t;
                }
            }

            int brightCount = 0;
            for (int i = threshold; i < 256; i++) brightCount += hist[i];
            return (double)brightCount / total * 100.0;
        }

        #endregion
    }
}
