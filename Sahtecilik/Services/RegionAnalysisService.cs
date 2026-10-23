using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Imaging;
using System.IO;
using System.Linq;
using Sahtecilik.Models;

namespace Sahtecilik.Services
{
    /// <summary>
    /// Referans bölgeleri için otomatik ROI analizi ve kırpıntı üretimi (Compare sayfası).
    /// </summary>
    public static class RegionAnalysisService
    {
        public static IList<RegionComparisonResult> AnalyzeAllReferenceRegions(
            int inspectionId,
            ReferenceDocument refDoc,
            InspectionCase inspection,
            Func<string, string> mapPath)
        {
            var results = new List<RegionComparisonResult>();
            if (refDoc?.Regions == null || !refDoc.Regions.Any())
                return results;

            string refVis = mapPath(refDoc.VisibleImagePath);
            string subVis = mapPath(inspection.SubmittedImagePath);
            if (string.IsNullOrEmpty(refVis) || !File.Exists(refVis)
                || string.IsNullOrEmpty(subVis) || !File.Exists(subVis))
                return results;

            string refUv = mapPath(refDoc.UvImagePath);
            string subUv = mapPath(inspection.SubmittedUvImagePath);
            string refIr = mapPath(refDoc.IrImagePath);
            string subIr = mapPath(inspection.SubmittedIrImagePath);

            int refW, refH, subW, subH;
            DocumentImageAlignmentService.GetImageSize(refVis, out refW, out refH);
            DocumentImageAlignmentService.GetImageSize(subVis, out subW, out subH);

            var forensicSvc = new ForensicAnalysisService();

            foreach (var region in refDoc.Regions)
            {
                if (region.Width <= 0 || region.Height <= 0) continue;

                var subRegion = DocumentImageAlignmentService.MapRegionFromReferenceToSubmitted(
                    region, refW, refH, subW, subH);

                var forensic = forensicSvc.AnalyzeRegion(
                    refVis, subVis, refUv, subUv, refIr, subIr,
                    region, subRegion, inspectionId);

                var item = new RegionComparisonResult
                {
                    RegionId = region.Id,
                    RegionType = region.RegionType,
                    SimilarityPercent = Math.Round(forensic.AggregateScore, 1),
                    Findings = BuildFindings(forensic)
                };

                TryAttachCrops(refVis, subVis, region, subRegion, inspectionId, item);
                results.Add(item);
            }

            return results;
        }

        private static List<string> BuildFindings(RegionalForensicResult forensic)
        {
            var list = new List<string>();
            foreach (var t in forensic.AllTechniques().OrderBy(x => x.ScorePercent).Take(6))
            {
                var finding = (t.Findings != null && t.Findings.Any())
                    ? t.Findings.First()
                    : $"{t.Title}: %{t.ScorePercent:F1}";
                list.Add(finding);
            }
            if (!list.Any())
                list.Add("Bölge analizi tamamlandı; belirgin sapma raporlanmadı.");
            return list;
        }

        private static void TryAttachCrops(
            string refVis, string subVis,
            DocumentRegion refRegion, DocumentRegion subRegion,
            int inspectionId, RegionComparisonResult item)
        {
            try
            {
                int refW, refH, origSubW, origSubH;
                DocumentImageAlignmentService.GetImageSize(refVis, out refW, out refH);
                DocumentImageAlignmentService.GetImageSize(subVis, out origSubW, out origSubH);
                var scaledSub = DocumentImageAlignmentService.MapRegionToReferenceSpace(
                    subRegion, origSubW, origSubH, refW, refH);

                using (var refBmp = ProtectedReferenceImageService.LoadBitmapSafe(refVis))
                {
                    item.RefCropBase64 = CropToBase64(refBmp, refRegion);
                }

                using (var aligned = DocumentImageAlignmentService.AlignAll(inspectionId, refVis, subVis))
                {
                    string alignedSub = aligned.SubVis ?? subVis;
                    if (File.Exists(alignedSub))
                    {
                        using (var subBmp = ProtectedReferenceImageService.LoadBitmapSafe(alignedSub))
                            item.SubCropBase64 = CropToBase64(subBmp, scaledSub);
                    }
                }
            }
            catch
            {
                // Kırpıntı isteğe bağlı
            }
        }

        private static string CropToBase64(Bitmap src, DocumentRegion r)
        {
            if (src == null || r == null) return null;
            int x = Math.Max(0, r.X);
            int y = Math.Max(0, r.Y);
            int w = Math.Min(r.Width, src.Width - x);
            int h = Math.Min(r.Height, src.Height - y);
            if (w <= 1 || h <= 1) return null;

            using (var crop = src.Clone(new Rectangle(x, y, w, h), src.PixelFormat))
            using (var ms = new MemoryStream())
            {
                crop.Save(ms, ImageFormat.Jpeg);
                return "data:image/jpeg;base64," + Convert.ToBase64String(ms.ToArray());
            }
        }
    }
}
