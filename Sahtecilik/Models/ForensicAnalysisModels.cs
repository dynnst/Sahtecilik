using System.Collections.Generic;
using System.Linq;

namespace Sahtecilik.Models
{
    /// <summary>
    /// Tek bir adli analiz tekniğinin sonucu (bütün belge veya ROI için).
    /// </summary>
    public class ForensicTechniqueResult
    {
        public string TechniqueId { get; set; }
        public string Title { get; set; }
        public string Description { get; set; }
        public double ScorePercent { get; set; }
        public List<string> Findings { get; set; } = new List<string>();

        public string BadgeClass =>
            ScorePercent >= 80 ? "success" :
            ScorePercent >= 55 ? "warning" : "danger";

        public string StatusLabel =>
            ScorePercent >= 80 ? "Uyumlu" :
            ScorePercent >= 55 ? "Şüpheli" : "Yüksek sapma";
    }

    /// <summary>
    /// VIS / UV / IR kanalı için çalıştırılan tüm tekniklerin özeti.
    /// </summary>
    public class ChannelForensicBundle
    {
        public ImageChannel Channel { get; set; }
        public bool Available { get; set; }
        public List<ForensicTechniqueResult> Techniques { get; set; } = new List<ForensicTechniqueResult>();

        public double ChannelForensicScore =>
            Techniques.Any() ? Techniques.Average(t => t.ScorePercent) : 0;
    }

    public class ForensicProfessionalAssessment
    {
        public string RiskClass { get; set; }
        public string RiskBadgeClass { get; set; }
        public string ExecutiveSummary { get; set; }
        public double ConfidencePercent { get; set; }
        public List<string> CriticalFindings { get; set; } = new List<string>();
        public List<string> RecommendedActions { get; set; } = new List<string>();
        public List<string> EvidenceNotes { get; set; } = new List<string>();

        public string ConfidenceLabel =>
            ConfidencePercent >= 80 ? "Yuksek guven" :
            ConfidencePercent >= 55 ? "Orta guven" : "Sinirli guven";
    }

    /// <summary>
    /// Kanal analizi (mevcut VIS/UV/IR kartları) + çoklu adli teknikler.
    /// </summary>
    public class ComprehensiveForensicReport
    {
        public DocumentAnalysisReport ChannelAnalysis { get; set; }
        public List<ChannelForensicBundle> ForensicByChannel { get; set; } = new List<ChannelForensicBundle>();

        /// <summary>
        /// Bölge anlamı taşıyan kontroller (portre kenarı, laminasyon, UV/IR alan, metin satırı, arka plan).
        /// </summary>
        public List<ForensicTechniqueResult> SemanticTechniques { get; set; } = new List<ForensicTechniqueResult>();

        /// <summary>
        /// Faz-1 öncelik: filigran, hologram, OVI, güvenlik ipliği, mikrobaskı.
        /// </summary>
        public List<ForensicTechniqueResult> PriorityTechniques { get; set; } = new List<ForensicTechniqueResult>();

        /// <summary>
        /// Referans ile incelenen görsellerin boyut ve DPI uyumu.
        /// </summary>
        public DocumentGeometryValidation Geometry { get; set; }

        public ForensicProfessionalAssessment ProfessionalAssessment { get; set; }
            = new ForensicProfessionalAssessment();

        /// <summary>
        /// Piksel tabanlı kanal teknikleri ortalaması.
        /// </summary>
        public double ForensicAggregateScore =>
            ForensicByChannel.Any(c => c.Available && c.Techniques.Any())
                ? ForensicByChannel.Where(c => c.Available && c.Techniques.Any())
                    .Average(c => c.ChannelForensicScore)
                : 0;

        public double SemanticAggregateScore =>
            SemanticTechniques.Any() ? SemanticTechniques.Average(t => t.ScorePercent) : 0;

        public double PriorityAggregateScore =>
            PriorityTechniques.Any() ? PriorityTechniques.Average(t => t.ScorePercent) : 0;

        public bool GeometryValid => Geometry == null || Geometry.IsValid;

        /// <summary>
        /// Kanal teknikleri + bölgesel/anlamsal tekniklerin ağırlıklı birleşimi.
        /// </summary>
        public double BlendedForensicScore
        {
            get
            {
                if (!GeometryValid) return 0;

                double ch = ForensicAggregateScore;
                double sem = SemanticTechniques.Any() ? SemanticAggregateScore : -1;
                double pri = PriorityTechniques.Any() ? PriorityAggregateScore : -1;

                if (pri >= 0 && sem >= 0 && ch > 0)
                    return System.Math.Round(ch * 0.40 + sem * 0.30 + pri * 0.30, 1);
                if (pri >= 0 && sem >= 0)
                    return System.Math.Round(sem * 0.45 + pri * 0.55, 1);
                if (pri >= 0 && ch > 0)
                    return System.Math.Round(ch * 0.50 + pri * 0.50, 1);
                if (sem < 0) return ch;
                if (ch <= 0) return System.Math.Round(sem, 1);
                return System.Math.Round(ch * 0.58 + sem * 0.42, 1);
            }
        }

        /// <summary>
        /// Kanal genel skoru ile adli skorun birleşimi (operatör için tek sayı).
        /// </summary>
        public double CombinedOverallScore
        {
            get
            {
                if (!GeometryValid) return 0;

                double forensic = BlendedForensicScore;
                double channel = ChannelAnalysis?.OverallScore ?? 0;
                if (ChannelAnalysis == null || !ChannelAnalysis.Results.Any(r => r.ChannelAvailable))
                    return forensic;
                if (forensic <= 0)
                    return channel;
                return System.Math.Round((channel * 0.45 + forensic * 0.55), 1);
            }
        }

        public string CombinedVerdict
        {
            get
            {
                if (!GeometryValid)
                    return "Gerekli görseller eksik — karşılaştırma yapılamadı";
                if (Geometry != null && Geometry.AutoAligned && CombinedOverallScore >= 55)
                    return CombinedOverallScore >= 80
                        ? "Referans ile uyumlu (görseller referans boyutuna hizalandı)"
                        : "Detaylı kontrol önerilir (görseller referans boyutuna hizalandı)";
                return CombinedOverallScore >= 80 ? "Referans ile uyumlu (ön değerlendirme)"
                    : CombinedOverallScore >= 55 ? "Detaylı kontrol önerilir"
                    : "Belirgin farklılık / detaylı inceleme önerilir";
            }
        }

        public string CombinedBadge =>
            CombinedOverallScore >= 80 ? "success"
            : CombinedOverallScore >= 55 ? "warning" : "danger";
    }

    public enum ForensicAnalysisScope
    {
        FullDocument,
        SelectedRegion
    }
}
