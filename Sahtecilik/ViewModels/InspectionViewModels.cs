using Sahtecilik.Models;
using Sahtecilik.Services;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Web;

namespace Sahtecilik.ViewModels
{
    public class InspectionCreateViewModel
    {
        [Required]
        public int ReferenceDocumentId { get; set; }

        // [Required] Kaldırıldı! Çünkü artık bilgiyi popup ile kullanıcıdan istemiyoruz, arka planda otomatik alıyoruz.
        [StringLength(200)]
        [Display(Name = "Operatör")]
        public string OperatorName { get; set; }

        public HttpPostedFileBase SubmittedImage { get; set; }

        public HttpPostedFileBase SubmittedUvImage { get; set; }
        public HttpPostedFileBase SubmittedIrImage { get; set; }

        public HttpPostedFileBase SubmittedWatermarkImage { get; set; }
        public HttpPostedFileBase SubmittedMicroPrintImage { get; set; }

                // Optik Okuyucudan doğrudan aktarılan görseller (Base64)
        public string SubmittedImageBase64 { get; set; }
        public string SubmittedUvImageBase64 { get; set; }
        public string SubmittedIrImageBase64 { get; set; }
        public string SubmittedWatermarkImageBase64 { get; set; }
        public string SubmittedMicroPrintImageBase64 { get; set; }
        public string SubmittedPhotoCropBase64 { get; set; }

        public string ImageSource { get; set; } = "upload";

        public IEnumerable<ReferenceDocument> AvailableDocuments { get; set; }
    }

    public class ComparisonViewModel
    {
        public InspectionCase Inspection { get; set; }
        public ReferenceDocument ReferenceDocument { get; set; }
        public IEnumerable<DocumentRegion> Regions { get; set; }

        // =========================
        // REFERANS GÖRSELLER
        // =========================
        public string ReferenceVisibleImageUrl { get; set; }
        public string ReferenceUvImageUrl { get; set; }
        public string ReferenceIrImageUrl { get; set; }
        public string ReferenceWatermarkImageUrl { get; set; }
        public string ReferenceMicroPrintImageUrl { get; set; }

        // =========================
        // İNCELEME GÖRSELLERİ
        // =========================
        public string SubmittedImageUrl { get; set; }
        public string SubmittedUvImageUrl { get; set; }
        public string SubmittedIrImageUrl { get; set; }
        public string SubmittedWatermarkImageUrl { get; set; }
        public string SubmittedMicroPrintImageUrl { get; set; }

        // =========================
        // KARAR & OPERATÖR
        // =========================
        public InspectionDecision SelectedDecision { get; set; }
        public string OperatorNote { get; set; }
        public string OperatorName { get; set; }

        // =========================
        // ANALİZ SONUÇLARI
        // =========================
        public IList<RegionComparisonResult> RegionResults { get; set; }
            = new List<RegionComparisonResult>();

        public double? OverallSimilarity { get; set; }

        public DocumentAnalysisReport AnalysisReport { get; set; }
        public ComprehensiveForensicReport ForensicReport { get; set; }
        public MrzExtractionResult MrzResult { get; set; }

        // =========================
        // UI HELPERS
        // =========================
        public string OverallBadgeClass
        {
            get
            {
                if (ForensicReport != null)
                    return ForensicReport.CombinedBadge;

                if (AnalysisReport != null)
                    return AnalysisReport.OverallBadge;

                if (!OverallSimilarity.HasValue)
                    return "secondary";

                return OverallSimilarity >= 80 ? "success"
                     : OverallSimilarity >= 50 ? "warning"
                     : "danger";
            }
        }

        public string OverallLabel
        {
            get
            {
                if (ForensicReport != null)
                    return ForensicReport.CombinedVerdict;

                if (AnalysisReport != null)
                    return AnalysisReport.OverallVerdict;

                if (!OverallSimilarity.HasValue)
                    return "Analiz Yok";

                return OverallSimilarity >= 80 ? "Uygun"
                     : OverallSimilarity >= 50 ? "Şüpheli"
                     : "Farklı";
            }
        }
    }

    public class InspectionHistoryViewModel
    {
        public List<InspectionCase> Cases { get; set; } = new List<InspectionCase>();
        public bool HasCases => Cases != null && Cases.Count > 0;
    }
}