namespace Sahtecilik.ViewModels
{
    using System.ComponentModel.DataAnnotations;
    using System.Web;
    using System.Collections.Generic;
    using System.Web.Mvc;

    public class OfflineReferencePackageViewModel
    {
        public string PackageKey { get; set; }
        public string PackageId { get; set; }
        public string Source { get; set; }
        public string SourceDocumentDetailsId { get; set; }
        public string CountryTr { get; set; }
        public string DocumentTypeTr { get; set; }
        public string Note { get; set; }
        public string VisibleImageFile { get; set; }
        public string UvImageFile { get; set; }
        public string IrImageFile { get; set; }
        public string WatermarkImageFile { get; set; }
        public string MicroPrintImageFile { get; set; }
        public int ImageCount { get; set; }
        public string PreviewUrl { get; set; }
        public bool AlreadyImported { get; set; }
    }

    public class OfflineReferencePackageCreateViewModel
    {
        [Required(ErrorMessage = "Kaynak zorunludur.")]
        [StringLength(100)]
        public string Source { get; set; } = "EdisonTD";

        [Required(ErrorMessage = "Kaynak belge ID zorunludur.")]
        [StringLength(50)]
        public string SourceDocumentDetailsId { get; set; }

        [Required(ErrorMessage = "Ülke zorunludur.")]
        [StringLength(100)]
        public string CountryTr { get; set; }

        [Required(ErrorMessage = "Belge tipi zorunludur.")]
        [StringLength(200)]
        public string DocumentTypeTr { get; set; }

        [StringLength(500)]
        public string Note { get; set; }

        public HttpPostedFileBase VisibleFrontImage { get; set; }

        public HttpPostedFileBase[] AutoImages { get; set; }
        public string AutoImageAssignmentsJson { get; set; }

        public HttpPostedFileBase VisibleBackImage { get; set; }
        public HttpPostedFileBase UvFrontImage { get; set; }
        public HttpPostedFileBase IrImage { get; set; }
        public HttpPostedFileBase WatermarkImage { get; set; }
        public HttpPostedFileBase MicroPrintImage { get; set; }
        public HttpPostedFileBase DetailDataAreaImage { get; set; }
        public HttpPostedFileBase DetailPortraitImage { get; set; }

        public IEnumerable<SelectListItem> CountryList { get; set; }
        public IEnumerable<SelectListItem> DocumentTypeList { get; set; }
    }

    public class OfflineReferencePackageEditViewModel
    {
        [Required]
        public string PackageKey { get; set; }

        public string PackageId { get; set; }

        [Required(ErrorMessage = "Kaynak zorunludur.")]
        [StringLength(100)]
        public string Source { get; set; }

        [Required(ErrorMessage = "Kaynak belge ID zorunludur.")]
        [StringLength(50)]
        public string SourceDocumentDetailsId { get; set; }

        [Required(ErrorMessage = "Ülke zorunludur.")]
        [StringLength(100)]
        public string CountryTr { get; set; }

        [Required(ErrorMessage = "Belge tipi zorunludur.")]
        [StringLength(200)]
        public string DocumentTypeTr { get; set; }

        [StringLength(500)]
        public string Note { get; set; }

        public string VisibleFrontFile { get; set; }
        public string VisibleBackFile { get; set; }
        public string UvFrontFile { get; set; }
        public string IrFile { get; set; }
        public string WatermarkFile { get; set; }
        public string MicroPrintFile { get; set; }

        public HttpPostedFileBase VisibleFrontImage { get; set; }
        public HttpPostedFileBase VisibleBackImage { get; set; }
        public HttpPostedFileBase UvFrontImage { get; set; }
        public HttpPostedFileBase IrImage { get; set; }
        public HttpPostedFileBase WatermarkImage { get; set; }
        public HttpPostedFileBase MicroPrintImage { get; set; }
        public HttpPostedFileBase DetailDataAreaImage { get; set; }
        public HttpPostedFileBase DetailPortraitImage { get; set; }

        public IEnumerable<SelectListItem> CountryList { get; set; }
        public IEnumerable<SelectListItem> DocumentTypeList { get; set; }
    }
}
