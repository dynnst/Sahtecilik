using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace Sahtecilik.Models
{
    public enum InspectionDecision
    {
        [Display(Name = "Uygun")]
        Approved,
        [Display(Name = "Manuel İnceleme")]
        ManualReview,
        [Display(Name = "Şüpheli")]
        Suspicious
    }

    public class InspectionCase
    {
        public int Id { get; set; }

        [Required]
        public int ReferenceDocumentId { get; set; }

        [Display(Name = "İncelenen Belge Görseli (VIS)")]
        public string SubmittedImagePath { get; set; }

        [Display(Name = "UV Görsel")]
        public string SubmittedUvImagePath { get; set; }

        [Display(Name = "IR Görsel")]
        public string SubmittedIrImagePath { get; set; }

        [Display(Name = "Filigran Görsel")]
        public string SubmittedWatermarkImagePath { get; set; }

        [Display(Name = "Mikrobaskı Görsel")]
        public string SubmittedMicroPrintImagePath { get; set; }

        [StringLength(50)]
        public string ImageSource { get; set; }

        [Display(Name = "Karar")]
        public InspectionDecision? Decision { get; set; }

        [StringLength(1000)]
        [Display(Name = "Operatör Notu")]
        public string OperatorNote { get; set; }

        [Display(Name = "İnceleme Tarihi")]
        public DateTime InspectedAt { get; set; } = DateTime.Now;

        [StringLength(200)]
        [Display(Name = "Operatör")]
        public string OperatorName { get; set; }

        /// <summary>
        /// İncelemeyi oluşturan kullanıcının sicil numarası.
        /// Yetki kontrollerinde OperatorName (serbest metin) yerine bu alan kullanılır.
        /// </summary>
        [StringLength(100)]
        [Display(Name = "Operatör Sicil")]
        public string OperatorSicil { get; set; }

        public virtual ICollection<InspectionCaseImage> AdditionalImages { get; set; }
            = new List<InspectionCaseImage>();

        [ForeignKey("ReferenceDocumentId")]
        public virtual ReferenceDocument ReferenceDocument { get; set; }
    }
}