using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Linq;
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

    public class ReferenceDocumentLayerItem
    {
        public string TabId { get; set; }
        public string ImgId { get; set; }
        public string Layer { get; set; }
        public string Path { get; set; }
        public string Label { get; set; }
        public string Short { get; set; }
        public bool HasImage { get; set; }
        public string BadgeClass { get; set; }
        public string Icon { get; set; }
        public string Desc { get; set; }
        public bool IsStandard { get; set; }
        public SpectralChannelType ChannelType { get; set; }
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

        public List<ReferenceDocumentLayerItem> GetLayers()
        {
            var list = new List<ReferenceDocumentLayerItem>();
            if (Document == null) return list;

            var hasVis = !string.IsNullOrWhiteSpace(Document.VisibleImagePath);
            var hasUv = !string.IsNullOrWhiteSpace(Document.UvImagePath);
            var hasIr = !string.IsNullOrWhiteSpace(Document.IrImagePath);
            var hasWatermark = !string.IsNullOrWhiteSpace(Document.WatermarkImagePath);
            var hasMicro = !string.IsNullOrWhiteSpace(Document.MicroPrintImagePath);

            list.Add(new ReferenceDocumentLayerItem
            {
                TabId = "tab-vis",
                ImgId = "img-vis",
                Layer = "vis",
                Path = Document.VisibleImagePath,
                Label = "Görünür Işık (VIS)",
                Short = "VIS",
                HasImage = hasVis,
                BadgeClass = "bg-primary text-white",
                Icon = "bi-sun-fill",
                Desc = "Beyaz ışık altında genel belge yüzeyi, portre ve metin kontrolü",
                IsStandard = true,
                ChannelType = SpectralChannelType.Visible
            });

            list.Add(new ReferenceDocumentLayerItem
            {
                TabId = "tab-uv",
                ImgId = "img-uv",
                Layer = "uv",
                Path = Document.UvImagePath,
                Label = "Ultraviyole (UV 365nm)",
                Short = "UV",
                HasImage = hasUv,
                BadgeClass = "bg-warning text-dark",
                Icon = "bi-lightbulb-fill",
                Desc = "UV reaktif floresan lifler, parlak güvenlik desenleri ve optik parlatıcı analizi",
                IsStandard = true,
                ChannelType = SpectralChannelType.Uv365
            });

            list.Add(new ReferenceDocumentLayerItem
            {
                TabId = "tab-ir",
                ImgId = "img-ir",
                Layer = "ir",
                Path = Document.IrImagePath,
                Label = "Kızılötesi (IR / B1-B2)",
                Short = "IR",
                HasImage = hasIr,
                BadgeClass = "bg-danger text-white",
                Icon = "bi-eye-fill",
                Desc = "IR emici ve geçirgen mürekkepler, gizli kodlar ve silinti/kazıntı denetimi",
                IsStandard = true,
                ChannelType = SpectralChannelType.Infrared
            });

            list.Add(new ReferenceDocumentLayerItem
            {
                TabId = "tab-watermark",
                ImgId = "img-watermark",
                Layer = "watermark",
                Path = Document.WatermarkImagePath,
                Label = "Filigran (Transmitted Light)",
                Short = "FİLİGRAN",
                HasImage = hasWatermark,
                BadgeClass = "bg-info text-dark",
                Icon = "bi-droplet-half",
                Desc = "Kağıt hamuruna gömülü filigran ve gölgeli güvenlik şeridi incelemesi",
                IsStandard = true,
                ChannelType = SpectralChannelType.Watermark
            });

            list.Add(new ReferenceDocumentLayerItem
            {
                TabId = "tab-micro",
                ImgId = "img-micro",
                Layer = "micro",
                Path = Document.MicroPrintImagePath,
                Label = "Mikrobaskı (Microtext)",
                Short = "MİKRO",
                HasImage = hasMicro,
                BadgeClass = "bg-dark text-white",
                Icon = "bi-zoom-in",
                Desc = "Yüksek optik büyütmeyle mikrometin satırları, giyos ve intaglio baskı detayları",
                IsStandard = true,
                ChannelType = SpectralChannelType.Microprint
            });

            if (Document.AdditionalImages != null && Document.AdditionalImages.Any())
            {
                var extraImages = Document.AdditionalImages.OrderBy(x => x.SortOrder).ThenBy(x => x.Id).ToList();
                int extraIdx = 1;
                foreach (var img in extraImages)
                {
                    var title = !string.IsNullOrWhiteSpace(img.Title) ? img.Title.Trim() : ("Ek Katman " + extraIdx);
                    var desc = !string.IsNullOrWhiteSpace(img.Description) 
                        ? img.Description 
                        : (!string.IsNullOrWhiteSpace(img.WavelengthOrAngle) ? ("Dalga Boyu / Açı: " + img.WavelengthOrAngle) : title);

                    string shortLabel;
                    string icon;
                    string badgeClass;

                    switch (img.ChannelType)
                    {
                        case SpectralChannelType.Cover:
                            shortLabel = "KAPAK";
                            icon = "bi-book-half";
                            badgeClass = "bg-secondary text-white";
                            break;
                        case SpectralChannelType.Back:
                            shortLabel = "ARKA";
                            icon = "bi-arrow-left-right";
                            badgeClass = "bg-secondary text-white";
                            break;
                        case SpectralChannelType.Binding:
                            shortLabel = "DİKİŞ";
                            icon = "bi-scissors";
                            badgeClass = "bg-dark text-white";
                            break;
                        case SpectralChannelType.Uv254:
                            shortLabel = "UV 254";
                            icon = "bi-lightbulb";
                            badgeClass = "bg-warning text-dark";
                            break;
                        case SpectralChannelType.Uv313:
                            shortLabel = "UV 313";
                            icon = "bi-lightbulb";
                            badgeClass = "bg-warning text-dark";
                            break;
                        case SpectralChannelType.Uv365:
                            shortLabel = "UV 365";
                            icon = "bi-lightbulb-fill";
                            badgeClass = "bg-warning text-dark";
                            break;
                        case SpectralChannelType.Infrared:
                            shortLabel = "IR";
                            icon = "bi-eye-fill";
                            badgeClass = "bg-danger text-white";
                            break;
                        case SpectralChannelType.Watermark:
                            shortLabel = "FİLİGRAN-2";
                            icon = "bi-droplet-half";
                            badgeClass = "bg-info text-dark";
                            break;
                        case SpectralChannelType.Microprint:
                            shortLabel = "MİKRO-2";
                            icon = "bi-zoom-in";
                            badgeClass = "bg-dark text-white";
                            break;
                        case SpectralChannelType.Coaxial:
                            shortLabel = "KOAKSİYEL";
                            icon = "bi-bullseye";
                            badgeClass = "bg-primary text-white";
                            break;
                        case SpectralChannelType.Oblique:
                            shortLabel = "TEĞET";
                            icon = "bi-sun";
                            badgeClass = "bg-warning text-dark";
                            break;
                        case SpectralChannelType.IrLuminescence:
                            shortLabel = "IRL";
                            icon = "bi-brightness-high";
                            badgeClass = "bg-danger text-white";
                            break;
                        case SpectralChannelType.AntiStokes:
                            shortLabel = "ANTI-STOKES";
                            icon = "bi-magic";
                            badgeClass = "bg-success text-white";
                            break;
                        case SpectralChannelType.OvdAngle:
                            shortLabel = "OVD";
                            icon = "bi-camera";
                            badgeClass = "bg-info text-white";
                            break;
                        default:
                            var tLow = title.ToLowerInvariant();
                            if (tLow.Contains("ön kapak") || tLow.Contains("front endpaper"))
                            {
                                shortLabel = "ÖN İÇ";
                                icon = "bi-card-heading";
                                badgeClass = "bg-secondary text-white";
                            }
                            else if (tLow.Contains("arka kapak") || tLow.Contains("rear endpaper"))
                            {
                                shortLabel = "ARKA İÇ";
                                icon = "bi-card-text";
                                badgeClass = "bg-secondary text-white";
                            }
                            else if (tLow.Contains("vize"))
                            {
                                shortLabel = "VİZE";
                                icon = "bi-file-earmark-richtext";
                                badgeClass = "bg-success text-white";
                            }
                            else if (tLow.Contains("filigran"))
                            {
                                shortLabel = "FİLİGRAN-2";
                                icon = "bi-droplet-half";
                                badgeClass = "bg-info text-dark";
                            }
                            else if (tLow.Contains("dikiş") || tLow.Contains("iplik"))
                            {
                                shortLabel = "DİKİŞ";
                                icon = "bi-scissors";
                                badgeClass = "bg-dark text-white";
                            }
                            else
                            {
                                shortLabel = title.Length <= 8 ? title.ToUpperInvariant() : title.Substring(0, 8).ToUpperInvariant();
                                icon = "bi-image";
                                badgeClass = "bg-secondary text-white";
                            }
                            break;
                    }

                    list.Add(new ReferenceDocumentLayerItem
                    {
                        TabId = "tab-extra-" + img.Id,
                        ImgId = "img-extra-" + img.Id,
                        Layer = "extra_" + img.Id,
                        Path = img.ImagePath,
                        Label = title,
                        Short = shortLabel,
                        HasImage = !string.IsNullOrWhiteSpace(img.ImagePath),
                        BadgeClass = badgeClass,
                        Icon = icon,
                        Desc = desc,
                        IsStandard = false,
                        ChannelType = img.ChannelType
                    });

                    extraIdx++;
                }
            }

            return list;
        }
    }
}
