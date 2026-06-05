using System.Collections.Generic;
using Sahtecilik.Models;

namespace Sahtecilik.Services
{
    public interface IImageComparisonService
    {
        IList<RegionComparisonResult> Compare(
            string refImagePhysicalPath,
            string submittedImagePhysicalPath,
            IEnumerable<DocumentRegion> regions);

        DocumentAnalysisReport Analyze(
            string refVisPath, string refUvPath, string refIrPath,
            string subVisPath, string subUvPath, string subIrPath,
            IEnumerable<DocumentRegion> regions);
    }

    public class RegionComparisonResult
    {
        public int RegionId { get; set; }
        public RegionType RegionType { get; set; }
        public double SimilarityPercent { get; set; }
        public string RefCropBase64 { get; set; }
        public string SubCropBase64 { get; set; }
        public List<string> Findings { get; set; } = new List<string>();

        public string StatusLabel
        {
            get
            {
                if (SimilarityPercent >= 80) return "Uygun";
                if (SimilarityPercent >= 50) return "Şüpheli";
                return "Farklı";
            }
        }

        public string BadgeClass
        {
            get
            {
                if (SimilarityPercent >= 80) return "success";
                if (SimilarityPercent >= 50) return "warning";
                return "danger";
            }
        }
    }
}