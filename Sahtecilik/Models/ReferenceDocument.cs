using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;
using System.Linq;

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

        /// <summary>
        /// Dinamik eklenen ek spektral ve optik görseller (Koaksiyel, Teğet, UV 254nm vb.).
        /// </summary>
        public virtual ICollection<ReferenceDocumentImage> AdditionalImages { get; set; } = new List<ReferenceDocumentImage>();

        /// <summary>
        /// Tüm spektral ve optik görselleri (mevcut 5 sabit kanal + dinamik eklenen ek kanallar)
        /// tek bir liste halinde döndürür. Eski kayıtlarla %100 uyumludur; veri kaybı veya hata oluşturmaz.
        /// </summary>
        [NotMapped]
        public IEnumerable<ReferenceDocumentImage> AllImages
        {
            get
            {
                var list = new List<ReferenceDocumentImage>();

                if (!string.IsNullOrWhiteSpace(VisibleImagePath))
                    list.Add(new ReferenceDocumentImage
                    {
                        ReferenceDocumentId = Id,
                        ChannelType = SpectralChannelType.Visible,
                        Title = "Görünür Beyaz Işık (VIS)",
                        ImagePath = VisibleImagePath,
                        SortOrder = 1,
                        Description = "Standart beyaz ışık altında genel belge yüzeyi ve kişiselleştirme alanı"
                    });

                if (!string.IsNullOrWhiteSpace(UvImagePath))
                    list.Add(new ReferenceDocumentImage
                    {
                        ReferenceDocumentId = Id,
                        ChannelType = SpectralChannelType.Uv365,
                        Title = "Uzun Dalga UV (365 nm)",
                        ImagePath = UvImagePath,
                        WavelengthOrAngle = "365 nm",
                        SortOrder = 2,
                        Description = "UV-A 365 nm altında floresan güvenlik lifleri ve görünmez baskı reaksiyonları"
                    });

                if (!string.IsNullOrWhiteSpace(IrImagePath))
                    list.Add(new ReferenceDocumentImage
                    {
                        ReferenceDocumentId = Id,
                        ChannelType = SpectralChannelType.Infrared,
                        Title = "Kızılötesi (IR / 850 nm)",
                        ImagePath = IrImagePath,
                        WavelengthOrAngle = "850 nm",
                        SortOrder = 3,
                        Description = "Kızılötesi emici/geçirgen mürekkepler ve tahrifat kontrolü"
                    });

                if (!string.IsNullOrWhiteSpace(WatermarkImagePath))
                    list.Add(new ReferenceDocumentImage
                    {
                        ReferenceDocumentId = Id,
                        ChannelType = SpectralChannelType.Watermark,
                        Title = "Filigran / İletilen Işık",
                        ImagePath = WatermarkImagePath,
                        SortOrder = 4,
                        Description = "Kağıt hamuruna gömülü filigran ve emniyet şeridi"
                    });

                if (!string.IsNullOrWhiteSpace(MicroPrintImagePath))
                    list.Add(new ReferenceDocumentImage
                    {
                        ReferenceDocumentId = Id,
                        ChannelType = SpectralChannelType.Microprint,
                        Title = "Mikrobaskı Detayı",
                        ImagePath = MicroPrintImagePath,
                        SortOrder = 5,
                        Description = "Yüksek optik büyütmeyle mikrometin ve ince giyos çizgileri"
                    });

                if (AdditionalImages != null && AdditionalImages.Any())
                {
                    list.AddRange(AdditionalImages);
                }

                return list.OrderBy(x => x.SortOrder).ToList();
            }
        }
    }
}
