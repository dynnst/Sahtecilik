using System.Collections.Generic;
using System.Drawing;
using System.IO;
using System.Linq;
using Sahtecilik.Models;

namespace Sahtecilik.Services
{
    /// <summary>
    /// Kanal analizi (VIS/UV/IR) ile çoklu adli teknikleri birleştirir.
    /// İncelenen görseller referans boyutuna otomatik hizalanır.
    /// </summary>
    public class ForensicAnalysisService
    {
        /// <summary>
        /// Tüm kanalları analiz eder. İncelenen katmanlar referans piksel boyutuna ölçeklenir.
        /// </summary>
        public ComprehensiveForensicReport BuildFullReport(
            string refVis, string refUv, string refIr,
            string subVis, string subUv, string subIr,
            IEnumerable<DocumentRegion> regions,
            string refWatermark = null, string subWatermark = null,
            string refMicro = null, string subMicro = null,
            int? alignmentSessionId = null)
        {
            var report = new ComprehensiveForensicReport
            {
                ChannelAnalysis = null,
                ForensicByChannel = new List<ChannelForensicBundle>(),
                SemanticTechniques = new List<ForensicTechniqueResult>(),
                PriorityTechniques = new List<ForensicTechniqueResult>(),
                Geometry = DocumentPairGeometryValidator.DescribeFromPaths(
                    refVis, subVis, refUv, subUv, refIr, subIr,
                    refWatermark, subWatermark, refMicro, subMicro)
            };

            if (!report.Geometry.IsValid)
            {
                report.ProfessionalAssessment = ForensicProfessionalAssessmentService.Build(report);
                return report;
            }

            using (var aligned = DocumentImageAlignmentService.AlignAll(
                alignmentSessionId,
                refVis, subVis, refUv, subUv, refIr, subIr,
                refWatermark, subWatermark, refMicro, subMicro))
            {
                if (aligned.AnyAligned)
                    report.Geometry.AutoAligned = true;

                string aSubVis = aligned.SubVis ?? subVis;
                string aSubUv = aligned.SubUv ?? subUv;
                string aSubIr = aligned.SubIr ?? subIr;
                string aSubWm = aligned.SubWatermark ?? subWatermark;
                string aSubMc = aligned.SubMicro ?? subMicro;

                AddChannelBundle(report, ImageChannel.Visible, refVis, aSubVis);
                AddChannelBundle(report, ImageChannel.UV, refUv, aSubUv);
                AddChannelBundle(report, ImageChannel.IR, refIr, aSubIr);

                report.PriorityTechniques = PriorityDocumentForensics.RunAll(
                    refVis, aSubVis, refUv, aSubUv,
                    refWatermark, aSubWm, refMicro, aSubMc,
                    refIr, aSubIr);

                if (regions != null && regions.Any() && PathsOk(refVis, aSubVis))
                {
                    Bitmap rv = null, sv = null, ruv = null, suv = null, rir = null, sir = null;
                    try
                    {
                        rv = SafeLoad(refVis);
                        sv = SafeLoad(aSubVis);
                        if (rv != null && sv != null)
                        {
                            if (PathsOk(refUv, aSubUv)) { ruv = SafeLoad(refUv); suv = SafeLoad(aSubUv); }
                            if (PathsOk(refIr, aSubIr)) { rir = SafeLoad(refIr); sir = SafeLoad(aSubIr); }
                            report.SemanticTechniques = RegionSemanticsForensics.RunAll(
                                rv, sv, ruv, suv, rir, sir, regions.ToList());
                        }
                    }
                    finally
                    {
                        rv?.Dispose(); sv?.Dispose();
                        ruv?.Dispose(); suv?.Dispose();
                        rir?.Dispose(); sir?.Dispose();
                    }
                }
            }

            report.ProfessionalAssessment = ForensicProfessionalAssessmentService.Build(report);
            return report;
        }

        private void AddChannelBundle(ComprehensiveForensicReport report, ImageChannel channel, string refPath, string subPath)
        {
            bool available = PathsOk(refPath, subPath);
            var bundle = new ChannelForensicBundle { Channel = channel, Available = available };
            if (available)
                bundle.Techniques = ForensicAnalysisEngine.AnalyzePair(refPath, subPath, channel);
            report.ForensicByChannel.Add(bundle);
        }

        /// <summary>
        /// ROI analizi; incelenen tam sayfa görseli referans boyutuna hizalanır, ROI koordinatları ölçeklenir.
        /// </summary>
        public RegionalForensicResult AnalyzeRegion(
            string refVis, string subVis,
            string refUv, string subUv,
            string refIr, string subIr,
            DocumentRegion refRegion,
            DocumentRegion subRegion,
            int? alignmentSessionId = null)
        {
            var result = new RegionalForensicResult();

            int origSubW, origSubH;
            DocumentImageAlignmentService.GetImageSize(subVis, out origSubW, out origSubH);

            int refW, refH;
            DocumentImageAlignmentService.GetImageSize(refVis, out refW, out refH);

            using (var aligned = DocumentImageAlignmentService.AlignAll(
                alignmentSessionId, refVis, subVis, refUv, subUv, refIr, subIr))
            {
                string aSubVis = aligned.SubVis ?? subVis;
                string aSubUv = aligned.SubUv ?? subUv;
                string aSubIr = aligned.SubIr ?? subIr;

                var scaledSubRegion = DocumentImageAlignmentService.MapRegionToReferenceSpace(
                    subRegion, origSubW, origSubH, refW, refH);

                using (var refVisBmp = SafeLoad(refVis))
                using (var subVisBmp = SafeLoad(aSubVis))
                {
                    if (refVisBmp == null || subVisBmp == null)
                        return result;

                    Bitmap rcBmp = null, scBmp = null;
                    try
                    {
                        rcBmp = Crop(refVisBmp, refRegion);
                        scBmp = Crop(subVisBmp, scaledSubRegion);
                        if (rcBmp != null && scBmp != null)
                        {
                            result.VisibleTechniques = ForensicAnalysisEngine.AnalyzeBitmapPair(
                                rcBmp, scBmp, ImageChannel.Visible);
                            result.SemanticTechniques = RegionSemanticsForensics.RunForRoiCrops(
                                refRegion.RegionType, rcBmp, scBmp);
                        }
                    }
                    finally
                    {
                        rcBmp?.Dispose();
                        scBmp?.Dispose();
                    }

                    if (PathsOk(refUv, aSubUv))
                    {
                        using (var refUvBmp = SafeLoad(refUv))
                        using (var subUvBmp = SafeLoad(aSubUv))
                        {
                            if (refUvBmp != null && subUvBmp != null)
                            {
                                var rUv = MapRegion(refRegion, refVisBmp.Width, refVisBmp.Height, refUvBmp.Width, refUvBmp.Height);
                                var sUv = MapRegion(scaledSubRegion, subVisBmp.Width, subVisBmp.Height, subUvBmp.Width, subUvBmp.Height);
                                using (var rc = Crop(refUvBmp, rUv))
                                using (var sc = Crop(subUvBmp, sUv))
                                {
                                    if (rc != null && sc != null)
                                        result.UvTechniques = ForensicAnalysisEngine.AnalyzeBitmapPair(rc, sc, ImageChannel.UV);
                                }
                            }
                        }
                    }

                    if (PathsOk(refIr, aSubIr))
                    {
                        using (var refIrBmp = SafeLoad(refIr))
                        using (var subIrBmp = SafeLoad(aSubIr))
                        {
                            if (refIrBmp != null && subIrBmp != null)
                            {
                                var rIr = MapRegion(refRegion, refVisBmp.Width, refVisBmp.Height, refIrBmp.Width, refIrBmp.Height);
                                var sIr = MapRegion(scaledSubRegion, subVisBmp.Width, subVisBmp.Height, subIrBmp.Width, subIrBmp.Height);
                                using (var rc = Crop(refIrBmp, rIr))
                                using (var sc = Crop(subIrBmp, sIr))
                                {
                                    if (rc != null && sc != null)
                                        result.IrTechniques = ForensicAnalysisEngine.AnalyzeBitmapPair(rc, sc, ImageChannel.IR);
                                }
                            }
                        }
                    }
                }
            }

            var allTechs = result.AllTechniques().ToList();
            result.AggregateScore = allTechs.Any() ? allTechs.Average(t => t.ScorePercent) : 0;
            return result;
        }

        private static bool PathsOk(string a, string b) =>
            !string.IsNullOrEmpty(a) && !string.IsNullOrEmpty(b) && File.Exists(a) && File.Exists(b);

        private static Bitmap SafeLoad(string path)
        {
            try
            {
                return ProtectedReferenceImageService.LoadBitmapSafe(path);
            }
            catch { return null; }
        }

        private static Bitmap Crop(Bitmap src, DocumentRegion r)
        {
            if (src == null || r == null) return null;
            int x = System.Math.Max(0, r.X);
            int y = System.Math.Max(0, r.Y);
            int w = System.Math.Min(r.Width, src.Width - x);
            int h = System.Math.Min(r.Height, src.Height - y);
            if (w <= 1 || h <= 1) return null;
            try
            {
                return src.Clone(new System.Drawing.Rectangle(x, y, w, h), src.PixelFormat);
            }
            catch { return null; }
        }

        private static DocumentRegion MapRegion(DocumentRegion r, int srcW, int srcH, int dstW, int dstH)
        {
            if (r == null || srcW <= 0 || srcH <= 0 || dstW <= 0 || dstH <= 0) return r;
            double sx = (double)dstW / srcW;
            double sy = (double)dstH / srcH;
            return new DocumentRegion
            {
                Id = r.Id,
                ReferenceDocumentId = r.ReferenceDocumentId,
                RegionType = r.RegionType,
                CustomRegionName = r.CustomRegionName,
                X = (int)System.Math.Round(r.X * sx),
                Y = (int)System.Math.Round(r.Y * sy),
                Width = System.Math.Max(1, (int)System.Math.Round(r.Width * sx)),
                Height = System.Math.Max(1, (int)System.Math.Round(r.Height * sy))
            };
        }
    }

    public class RegionalForensicResult
    {
        public List<ForensicTechniqueResult> VisibleTechniques { get; set; } = new List<ForensicTechniqueResult>();
        public List<ForensicTechniqueResult> UvTechniques { get; set; } = new List<ForensicTechniqueResult>();
        public List<ForensicTechniqueResult> IrTechniques { get; set; } = new List<ForensicTechniqueResult>();
        public List<ForensicTechniqueResult> SemanticTechniques { get; set; } = new List<ForensicTechniqueResult>();
        public double AggregateScore { get; set; }

        public IEnumerable<ForensicTechniqueResult> AllTechniques() =>
            VisibleTechniques
                .Concat(UvTechniques)
                .Concat(IrTechniques)
                .Concat(SemanticTechniques);
    }
}
