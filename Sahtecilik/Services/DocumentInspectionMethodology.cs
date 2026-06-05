using System.Collections.Generic;

namespace Sahtecilik.Services
{
    public static class DocumentInspectionMethodology
    {
        public sealed class ChecklistGroup
        {
            public string Title { get; set; }
            public string[] Items { get; set; }
        }

        public sealed class AreaRelation
        {
            public string FindingArea { get; set; }
            public string[] AlsoCheck { get; set; }
        }

        public static readonly IReadOnlyList<ChecklistGroup> Checklists = new List<ChecklistGroup>
        {
            new ChecklistGroup
            {
                Title = "Elektronik Görüntüleme",
                Items = new[]
                {
                    "Belge okuyucunun işlemlerini bitirmesini bekleyin.",
                    "Okuyucu tarafından çekilen UV ve IR görüntülerine dikkat edin.",
                    "Çipteki fotoğrafı biyoveri sayfasındaki fotoğrafla karşılaştırın.",
                    "Çip doğrulamasında kırmızı uyarı varsa karşılaştırın.",
                    "Çipte fotoğraf görülmesi tek başına belgenin yüzde yüz gerçek olduğunu göstermez."
                }
            },
            new ChecklistGroup
            {
                Title = "Bak",
                Items = new[]
                {
                    "Pasaport kitapçığı iyi ciltlenmiş mi, yanlış hizalanmış mı?",
                    "Herhangi bir sayfa gevşek veya kopmak üzere mi?",
                    "Sayfalar serbestçe açılıyor mu, yoksa birbirine yapışıyor mu?",
                    "MRZ doğru görünüme sahip mi ve pasaportta iki satır da 44 karakter mi?",
                    "Baskı rengi belgenin tamamında tutarlı mı?",
                    "Birden fazla yüz görüntüsü varsa aynı kişiye mi ait?",
                    "Biyografik veri sayfası UV altında diğer sayfalardan farklı tepki veriyor mu?",
                    "Baskı çizgilerden mi, noktalardan mı oluşuyor?",
                    "Biyografik veri sayfasının köşeleri yuvarlatılmış mı, elle kesilmiş gibi mi?"
                }
            },
            new ChecklistGroup
            {
                Title = "Dokun",
                Items = new[]
                {
                    "Kapak pürüzsüz mü ve belgenin yaşına uygun mu?",
                    "Ön uç sayfa kapak sayfasına düzgün yapıştırılmış mı?",
                    "Kapak son sayfalardan kalkıyor mu?",
                    "Herhangi bir kenardan çıkarılmış sayfa izi var mı?",
                    "Kapakta veya sayfalarda beklenmeyen yapıştırıcı ya da madde var mı?",
                    "Biyografik veri sayfasında, fotoğraf/veri/güvenlik unsuru çevresinde düzensiz tümsek veya çizgi hissediliyor mu?",
                    "Intaglio baskı hissedilebiliyor mu?"
                }
            },
            new ChecklistGroup
            {
                Title = "Oynat",
                Items = new[]
                {
                    "OVI var mı ve güçlü renk değişimi gösteriyor mu?",
                    "CLI/MLI çoklu lazer görüntü olması gerektiği gibi değişiyor mu?",
                    "OVD hareket ediyor veya renk değiştiriyor mu?",
                    "Saklı görüntü belge ışığa doğru çevrildiğinde görünür hale geliyor mu?",
                    "Biyografik veri sayfası delinmiş bir resim/desen içeriyorsa iletilen ışık altında görülebiliyor mu?"
                }
            }
        };

        public static readonly IReadOnlyList<AreaRelation> AreaRelations = new List<AreaRelation>
        {
            new AreaRelation { FindingArea = "Belge okuyucu / çip", AlsoCheck = new[] { "MRZ", "Biyografik veri sayfası" } },
            new AreaRelation { FindingArea = "Kapak", AlsoCheck = new[] { "Son sayfalar", "Dikişler", "Biyografik veri sayfası", "İç vize sayfaları" } },
            new AreaRelation { FindingArea = "Biyografik veri sayfası", AlsoCheck = new[] { "MRZ", "Fotoğraf ve veri", "Dikişler", "Son sayfalar" } },
            new AreaRelation { FindingArea = "MRZ", AlsoCheck = new[] { "Biyografik veri sayfası", "Dikişler" } },
            new AreaRelation { FindingArea = "Fotoğraf ve veri", AlsoCheck = new[] { "Biyografik veri sayfası", "Dikişler", "Son sayfalar" } },
            new AreaRelation { FindingArea = "Son sayfalar", AlsoCheck = new[] { "Kapak", "Dikişler", "Biyografik veri sayfası", "İç vize sayfaları" } },
            new AreaRelation { FindingArea = "Dikişler", AlsoCheck = new[] { "Kapak", "Biyografik veri sayfası", "Son sayfalar", "İç vize sayfaları" } },
            new AreaRelation { FindingArea = "Vize ve damgalar", AlsoCheck = new[] { "İç vize sayfaları", "Dikişler", "Son sayfalar" } }
        };
    }
}
