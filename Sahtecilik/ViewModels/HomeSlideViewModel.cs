using System;
using System.ComponentModel.DataAnnotations;
using System.Web;

namespace Sahtecilik.ViewModels
{
    public class HomeSlideForm
    {
        public int Id { get; set; }

        [Required(ErrorMessage = "Başlık gerekli.")]
        [StringLength(160, ErrorMessage = "Başlık en fazla 160 karakter olabilir.")]
        [Display(Name = "Başlık")]
        public string Title { get; set; }

        [Required(ErrorMessage = "Özet gerekli.")]
        [StringLength(500, ErrorMessage = "Özet en fazla 500 karakter olabilir.")]
        [Display(Name = "Özet")]
        public string Summary { get; set; }

        [StringLength(4000, ErrorMessage = "Metin en fazla 4000 karakter olabilir.")]
        [Display(Name = "Haber metni")]
        public string Body { get; set; }

        [StringLength(500, ErrorMessage = "Bağlantı en fazla 500 karakter olabilir.")]
        [Display(Name = "Bağlantı")]
        public string LinkUrl { get; set; }

        [Display(Name = "Yayında")]
        public bool IsPublished { get; set; }

        [Display(Name = "Sıra")]
        public int SortOrder { get; set; }

        [Required(ErrorMessage = "Yayın tarihi gerekli.")]
        [Display(Name = "Yayın tarihi")]
        public DateTime PublishedAt { get; set; }

        public string ExistingImagePath { get; set; }

        [Display(Name = "Görseli kaldır")]
        public bool RemoveImage { get; set; }

        [Display(Name = "Görsel")]
        public HttpPostedFileBase ImageFile { get; set; }
    }
}
