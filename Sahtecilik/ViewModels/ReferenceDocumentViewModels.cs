using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Web;
using System.Web.Mvc;
using Sahtecilik.Models;

namespace Sahtecilik.ViewModels
{
    public class ReferenceDocumentCreateViewModel
    {
        [Required(ErrorMessage = "Belge tipi zorunludur.")]
        [StringLength(100)]
        [Display(Name = "Belge Tipi")]
        public string DocumentType { get; set; }

        [Required(ErrorMessage = "Ülke zorunludur.")]
        [StringLength(100)]
        [Display(Name = "Ülke")]
        public string Country { get; set; }

        [StringLength(500)]
        [Display(Name = "Açıklama")]
        public string Description { get; set; }

        [Display(Name = "Görünür Işık Görseli")]
        public HttpPostedFileBase VisibleImage { get; set; }

        [Display(Name = "UV Görsel")]
        public HttpPostedFileBase UvImage { get; set; }

        [Display(Name = "IR Görsel")]
        public HttpPostedFileBase IrImage { get; set; }

        [Display(Name = "Filigran Görseli")]
        public HttpPostedFileBase WatermarkImage { get; set; }

        [Display(Name = "Mikrobaskı Görseli")]
        public HttpPostedFileBase MicroPrintImage { get; set; }

        public string VisibleImageUrl { get; set; }
        public string UvImageUrl { get; set; }
        public string IrImageUrl { get; set; }
        public string WatermarkImageUrl { get; set; }
        public string MicroPrintImageUrl { get; set; }

        public string VisibleImageBase64 { get; set; }
        public string UvImageBase64 { get; set; }
        public string IrImageBase64 { get; set; }
        public string WatermarkImageBase64 { get; set; }
        public string MicroPrintImageBase64 { get; set; }
        public string PhotoCropBase64 { get; set; }

        public string PackageRegionsJson { get; set; }

        [Display(Name = "PDF Sayfası")]
        [Range(1, 9999, ErrorMessage = "PDF sayfa numarası 1 veya daha büyük olmalıdır.")]
        public int PdfSelectedPage { get; set; } = 1;

        // Oturumdan otomatik doldurulur
        [StringLength(200)]
        [Display(Name = "Ekleyen Kullanıcı")]
        public string CreatedBy { get; set; }

        [StringLength(50)]
        [Display(Name = "Ekleyen Sicil")]
        public string CreatedBySicil { get; set; }

        [StringLength(200)]
        [Display(Name = "Eklenen Hudut Kapısı")]
        public string CreatedGate { get; set; }

        [Display(Name = "Görünürlük ve Yetkilendirme")]
        public string SharingScope { get; set; } = "GateOnly";

        public IEnumerable<SelectListItem> CountryList { get; set; }
        public IEnumerable<SelectListItem> DocumentTypeList { get; set; }
        public IEnumerable<SelectListItem> SharingScopeList { get; set; }
    }

    public class ReferenceDocumentEditViewModel : ReferenceDocumentCreateViewModel
    {
        public int Id { get; set; }
        public string ExistingVisibleImagePath { get; set; }
        public string ExistingUvImagePath { get; set; }
        public string ExistingIrImagePath { get; set; }
        public string ExistingWatermarkImagePath { get; set; }
        public string ExistingMicroPrintImagePath { get; set; }

        public bool RemoveVisibleImage { get; set; }
        public bool RemoveUvImage { get; set; }
        public bool RemoveIrImage { get; set; }
        public bool RemoveWatermarkImage { get; set; }
        public bool RemoveMicroPrintImage { get; set; }
    }

    public class ReferenceDocumentDetailsViewModel
    {
        public ReferenceDocument Document { get; set; }
        public IEnumerable<DocumentRegion> Regions { get; set; }
        public bool CanEdit { get; set; }
        public bool IsStudent { get; set; }
        public string SharingScopeDisplay { get; set; }
        public string SharingScopeBadgeClass { get; set; }
        public string SharingScopeIcon { get; set; }
    }
}
