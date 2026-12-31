using System.ComponentModel.DataAnnotations;
using Sahtecilik.Models;

namespace Sahtecilik.ViewModels
{
    public class DocumentRegionViewModel
    {
        public int Id { get; set; }
        public int ReferenceDocumentId { get; set; }

        public string ImageType { get; set; }

        [Required]
        [Display(Name = "Bölge Tipi")]
        public RegionType RegionType { get; set; }

        [StringLength(100)]
        [Display(Name = "Manuel Bölge Adı")]
        public string CustomRegionName { get; set; }

        [Required, Range(0, 9999)]
        [Display(Name = "X")]
        public int X { get; set; }

        [Required, Range(0, 9999)]
        [Display(Name = "Y")]
        public int Y { get; set; }

        [Required, Range(1, 9999)]
        [Display(Name = "Genişlik")]
        public int Width { get; set; }

        [Required, Range(1, 9999)]
        [Display(Name = "Yükseklik")]
        public int Height { get; set; }
    }
}
