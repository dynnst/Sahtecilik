using System.Collections.Generic;
using System.Linq;

namespace Sahtecilik.Models
{
    public enum AnalysisType
    {
        InkJetPrint    = 0,
        Watermark      = 1,
        BackgroundOffset = 2,
        UvLight        = 3,
        MicroText      = 4,
        IrImage        = 5,
        ThreadUv       = 6
    }

    public enum ImageChannel { Visible, UV, IR }

    public class ChannelAnalysisResult
    {
        public AnalysisType Type            { get; set; }
        public string       TypeLabel       { get; set; }
        public string       TypeDescription { get; set; }
        public ImageChannel RequiredChannel { get; set; }
        public bool         ChannelAvailable{ get; set; }
        public double       SimilarityPercent { get; set; }
        public List<string> Findings        { get; set; } = new List<string>();

        public string BadgeClass  => !ChannelAvailable ? "secondary"
                                   : SimilarityPercent >= 80 ? "success"
                                   : SimilarityPercent >= 50 ? "warning" : "danger";

        public string StatusLabel => !ChannelAvailable ? "Görsel Eksik"
                                   : SimilarityPercent >= 80 ? "Referans ile Uyumlu"
                                   : SimilarityPercent >= 50 ? "Kontrol Önerilir" : "Fark / Sapma";
    }

    public class DocumentAnalysisReport
    {
        public List<ChannelAnalysisResult> Results { get; set; } = new List<ChannelAnalysisResult>();

        public double OverallScore =>
            Results.Any(r => r.ChannelAvailable)
                ? Results.Where(r => r.ChannelAvailable).Average(r => r.SimilarityPercent)
                : 0;

        public string OverallVerdict =>
            OverallScore >= 80 ? "Referans ile Yüksek Uyum (Ön Bilgi)" :
            OverallScore >= 50 ? "Kontrollü İnceleme Önerilir"  : "Belirgin Sapma / İnceleme Gerekli";

        public string OverallBadge =>
            OverallScore >= 80 ? "success" :
            OverallScore >= 50 ? "warning" : "danger";

        public string OverallIcon =>
            OverallScore >= 80 ? "bi-shield-check" :
            OverallScore >= 50 ? "bi-shield-exclamation" : "bi-shield-x";
    }
}
