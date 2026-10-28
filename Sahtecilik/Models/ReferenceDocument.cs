using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;

namespace Sahtecilik.Models
{
    public class ReferenceDocument
    {
        public int Id { get; set; }

        [Required, StringLength(100)]
        [Display(Name = "Belge Tipi")]
        public string DocumentType { get; set; }

        [Required, StringLength(100)]
        [Display(Name = "Ülke")]
        public string Country { get; set; }

        [StringLength(500)]
        [Display(Name = "Açıklama")]
        public string Description { get; set; }

        [Display(Name = "Görünür Işık Görseli")]
        public string VisibleImagePath { get; set; }

        [Display(Name = "UV Görsel")]
        public string UvImagePath { get; set; }

        [Display(Name = "IR Görsel")]
        public string IrImagePath { get; set; }

        [Display(Name = "Filigran Görseli")]
        public string WatermarkImagePath { get; set; }

        [Display(Name = "Mikrobaskı Görseli")]
        public string MicroPrintImagePath { get; set; }

        [Display(Name = "Oluşturma Tarihi")]
        public DateTime CreatedAt { get; set; } = DateTime.Now;

        [StringLength(200)]
        [Display(Name = "Ekleyen Kullanıcı")]
        public string CreatedBy { get; set; }

        [StringLength(50)]
        [Display(Name = "Ekleyen Sicil")]
        public string CreatedBySicil { get; set; }

        [StringLength(200)]
        [Display(Name = "Eklenen Hudut Kapısı")]
        public string CreatedGate { get; set; }

        [StringLength(50)]
        [Display(Name = "Görünürlük / Yetkilendirme")]
        public string SharingScope { get; set; } = "GateOnly";

        public virtual ICollection<DocumentRegion> Regions { get; set; } = new List<DocumentRegion>();
        public virtual ICollection<InspectionCase> InspectionCases { get; set; } = new List<InspectionCase>();
    }
}
