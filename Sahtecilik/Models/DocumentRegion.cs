using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace Sahtecilik.Models
{
    public enum RegionType
    {
        [Display(Name = "Fotoğraf")]
        Photo = 0,

        [Display(Name = "Pasaport No")]
        PassportNumber = 1,

        [Display(Name = "Doğum Tarihi")]
        BirthDate = 2,

        [Display(Name = "Son Kullanma")]
        ExpiryDate = 3,

        [Display(Name = "Dikiş İpliği")]
        SewingThread = 4,

        [Display(Name = "MRZ Satırı")]
        MrzLine = 5,

        [Display(Name = "Tüm Sayfa")]      // Yeni
        FullPage = 6,

        [Display(Name = "Manuel Bölge")]
        Custom = 7
    }

    public class DocumentRegion
    {
        public int Id { get; set; }

        [Required]
        public int ReferenceDocumentId { get; set; }

        [Required]
        [Display(Name = "Bölge Tipi")]
        public RegionType RegionType { get; set; }

        [StringLength(100)]
        [Display(Name = "Manuel Bölge Adı")]
        public string CustomRegionName { get; set; }

        [NotMapped]
        public string DisplayName => string.IsNullOrWhiteSpace(CustomRegionName)
            ? RegionType.ToString()
            : CustomRegionName;

        [Display(Name = "X Koordinatı")]
        public int X { get; set; }

        [Display(Name = "Y Koordinatı")]
        public int Y { get; set; }

        [Display(Name = "Genişlik")]
        public int Width { get; set; }

        [Display(Name = "Yükseklik")]
        public int Height { get; set; }

        [ForeignKey("ReferenceDocumentId")]
        public virtual ReferenceDocument ReferenceDocument { get; set; }
    }
}