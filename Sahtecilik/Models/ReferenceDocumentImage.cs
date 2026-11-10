using System;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace Sahtecilik.Models
{
    /// <summary>
    /// Adli belge inceleme optik ve spektral ışık kanalları.
    /// VSC, Regula ve EdisonTD laboratuvar standartlarına uygundur.
    /// </summary>
    public enum SpectralChannelType
    {
        [Display(Name = "Görünür Beyaz Işık (VIS)")]
        Visible = 0,

        [Display(Name = "Uzun Dalga UV (365 nm)")]
        Uv365 = 1,

        [Display(Name = "Kısa Dalga UV (254 nm)")]
        Uv254 = 2,

        [Display(Name = "Orta Dalga UV (313 nm)")]
        Uv313 = 3,

        [Display(Name = "Kızılötesi (IR / 850 nm)")]
        Infrared = 4,

        [Display(Name = "Filigran / İletilen Işık (Watermark / Transmitted)")]
        Watermark = 5,

        [Display(Name = "Mikrobaskı / Optik Büyütme (Microprint)")]
        Microprint = 6,

        [Display(Name = "Koaksiyel Işık (Coaxial / Retroreflective)")]
        Coaxial = 7,

        [Display(Name = "Yan / Teğet Işık (Oblique / Raking - Kabartma)")]
        Oblique = 8,

        [Display(Name = "Kızılötesi Işıma (IR Luminescence / IRL)")]
        IrLuminescence = 9,

        [Display(Name = "Anti-Stokes / Up-Converter (980 nm IR)")]
        AntiStokes = 10,

        [Display(Name = "Açılı OVD / Hologram (+15°/-15°)")]
        OvdAngle = 11,

        [Display(Name = "Kapak (Cover)")]
        Cover = 12,

        [Display(Name = "Arka Yüz (Back / Rear)")]
        Back = 13,

        [Display(Name = "Cilt Dikiş İpliği (Binding / Stitching)")]
        Binding = 14,

        [Display(Name = "Diğer Adli Güvenlik Görseli")]
        Other = 99
    }

    /// <summary>
    /// Bir referans belgeye ait dinamik ve sınırsız spektral görsel katmanlarını temsil eder.
    /// Mevcut 5 sabit kanala ek olarak istenen sayıda yeni optik kanal eklenebilir.
    /// </summary>
    [Table("ReferenceDocumentImages")]
    public class ReferenceDocumentImage
    {
        public int Id { get; set; }

        [Required]
        public int ReferenceDocumentId { get; set; }

        [ForeignKey("ReferenceDocumentId")]
        public virtual ReferenceDocument ReferenceDocument { get; set; }

        [Display(Name = "Kanal Türü")]
        public SpectralChannelType ChannelType { get; set; } = SpectralChannelType.Visible;

        [Required, StringLength(150)]
        [Display(Name = "Görsel Başlığı")]
        public string Title { get; set; }

        [Required, StringLength(500)]
        [Display(Name = "Görsel Yolu")]
        public string ImagePath { get; set; }

        [StringLength(500)]
        [Display(Name = "Adli Açıklama")]
        public string Description { get; set; }

        [StringLength(100)]
        [Display(Name = "Dalga Boyu / Işık Açısı")]
        public string WavelengthOrAngle { get; set; }

        [Display(Name = "Sıralama")]
        public int SortOrder { get; set; } = 0;

        [Display(Name = "Eklenme Tarihi")]
        public DateTime CreatedAt { get; set; } = DateTime.Now;
    }
}
