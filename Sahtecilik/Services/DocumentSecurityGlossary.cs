using System.Collections.Generic;
using System.Linq;

namespace Sahtecilik.Services
{
    /// <summary>
    /// Offline document security glossary. Project rule: analysis is based only on uploaded images.
    /// </summary>
    public static class DocumentSecurityGlossary
    {
        public sealed class Entry
        {
            public string TechniqueId { get; set; }
            public string TitleTr { get; set; }
            public string DescriptionTr { get; set; }
            public string[] RequiredLayers { get; set; }
            public string CategoryTr { get; set; }
            public string RequiredDeviceTr { get; set; }
            public string ExpectedObservationTr { get; set; }
            public string ForgeryIndicatorsTr { get; set; }
            public string AnalysisProfile { get; set; }
            public bool CanAnalyzeFromImage { get; set; }
            public int Phase { get; set; }
        }

        public static readonly IReadOnlyList<Entry> AllTerms = new List<Entry>
        {
            Term("DOC_ANTI_COPY_PATTERN", "Anti-scan / Anti-copy Pattern (Tarama/Kopyalama Önleyici Desen)", "Kopyalama veya tarama sırasında bozulması beklenen ince arka plan desenleri görüntü üzerinden referansla karşılaştırılır.", "Desen", "vis", "pattern"),
            Term("DOC_ANTI_STOKES_INK", "Anti-Stokes Ink (Anti-Stokes Mürekkep)", "Yüksek yoğunluklu IR uyarım altında lüminesans vermesi beklenen özel mürekkep. Sistem yalnızca yüklenen görüntüdeki lüminesans/desen farkını karşılaştırır.", "Özel mürekkep", "ir", "ir", "Anti-Stokes veya 970-990 nm IR lüminesans görüntüsü"),
            Term("DOC_BACKGROUND_PATTERN", "Background Pattern (Arka Plan Deseni)", "Arka plan çizgi yoğunluğu, süreklilik ve renk/doku uyumu referans görüntüyle karşılaştırılır.", "Desen", "vis", "pattern"),
            Term("DOC_BARCODE", "Barcode (Barkod)", "Barkod alanındaki çizgi keskinliği, blok yapısı ve kontrast görüntü üzerinden kontrol edilir; veri çözümleme yapılmaz.", "Kodlama", "vis", "barcode"),
            Term("DOC_BINDING_TECHNIQUE", "Binding Technique (Ciltleme Tekniği)", "Ciltleme veya dikiş bölgesi görünür görüntüden sınırlı olarak incelenir.", "Belge yapısı", "vis", "visual"),
            Term("DOC_BLIND_EMBOSSING", "Blind Embossing (Mürekkepsiz Kabartma)", "Kabartma fiziksel olarak hissedilemez; sadece gölge, kenar ve ışık izi görüntüden yorumlanır.", "Kabartma", "vis", "visual"),
            Term("DOC_BOOK_BLOCK", "Book Block (Kitap Bloğu)", "Sayfa bloğu ve hizalanma görünür görüntüden sınırlı kontrol edilir.", "Belge yapısı", "vis", "visual"),
            Term("DOC_CARD", "Card (Kart)", "Kart yüzeyi, kenar ve baskı dokusu görüntü üzerinden genel olarak karşılaştırılır.", "Belge tipi", "vis", "visual"),
            Term("DOC_COVER", "Cover (Kapak)", "Kapak üzerindeki baskı, renk ve yüzey desenleri görüntüyle kontrol edilir.", "Belge bölümü", "vis", "visual"),
            Term("DOC_CLR_IMAGE", "Covert Laser Readable CLR Image (Gizli Lazer Okunabilir Görüntü)", "Özel okuma koşulu yoksa yalnızca eldeki görüntüdeki bölgesel doku/kontrast farkı incelenir.", "Gizli görüntü", "vis", "visual"),
            Term("DOC_DATA_PAGE", "Data Page (Veri Sayfası)", "Veri sayfasının genel yerleşimi, portre, metin ve güvenlik arka planı görüntüden incelenir.", "Belge bölümü", "vis", "visual"),
            Term("DOC_DATA_PAGE_INTEGRATION", "Data page integration into a book block (Veri Sayfasının Kitap Bloğuna Entegrasyonu)", "Bağlantı ve kenar sürekliliği görüntüden sınırlı olarak değerlendirilir.", "Belge yapısı", "vis", "visual"),
            Term("DOC_DEMETALLIZATION", "Demetallization (Demetalizasyon)", "Metalize alandaki boşaltılmış yazı veya desen keskinliği görüntüyle karşılaştırılır.", "Optik unsur", "vis", "pattern"),
            Term("DOC_DID", "DID Diffractive Identification Element (DID Kırınımlı Kimlik Unsuru)", "Kırınımlı alanın parlaklık ve yönsel desen farkı görüntüden vekil olarak analiz edilir.", "Optik unsur", "vis", "hologram"),
            Term("DOC_BLANK_NUMBER", "Document / Blank Number (Belge / Blanko Numarası)", "Numara baskısının konum, kontrast ve kenar yapısı görüntüyle kontrol edilir.", "Numaralandırma", "vis", "text"),
            Term("DOC_CONSTRUCTION", "Document Construction (Belge Yapısı)", "Belgenin sayfa, katman ve kenar bütünlüğü sadece görüntüden sınırlı yorumlanır.", "Belge yapısı", "vis", "visual"),
            Term("DOC_PERSONALIZATION", "Document Personalization (Belge Kişiselleştirme)", "Kişisel veri, portre ve yazı alanlarının baskı/doku uyumu görüntüden incelenir.", "Kişiselleştirme", "vis", "text"),
            Term("DOC_DOT_MATRIX_PRINTING", "Dot Matrix Needle Printing (Nokta Vuruşlu Baskı)", "Nokta dizilimi ve karakter kenarları görüntüden karşılaştırılır.", "Baskı", "vis", "print"),
            Term("DOC_E_PASSPORT", "Electronic Document E-Passport (Elektronik Belge / E-Pasaport)", "Çip okunmaz; yalnızca biyometrik sembol ve görsel güvenlik unsurları kontrol edilir.", "Belge tipi", "vis", "visual"),
            Term("DOC_ENDPAPER", "Endpaper (Kapak İçi Sayfa)", "Kapak içi sayfadaki desen, baskı ve renk uyumu görüntüden incelenir.", "Belge bölümü", "vis", "pattern"),
            Term("DOC_EYELETS_RIVETS", "Eyelets / Rivets (Kuşgözü / Perçin)", "Perçin çevresi görüntüde kenar, gölge ve tahrifat izi açısından kontrol edilir.", "Bağlantı", "vis", "visual"),
            Term("DOC_FINGERPRINT", "Fingerprint (Parmak İzi)", "Basılı parmak izi alanının çizgi ve doku keskinliği görüntüden kontrol edilir.", "Biyometri", "vis", "print"),
            Term("DOC_FLOATING_IMAGE", "Floating image (Yüzen Görüntü)", "Yüzen optik görüntü efekti tek açıdan sınırlı olarak parlaklık/desen farkıyla incelenir.", "Optik unsur", "vis", "hologram"),
            Term("DOC_FOLDED_DOCUMENT", "Folded Document (Katlanmış Belge)", "Kat izi, kenar ve yüzey sürekliliği görüntüden incelenir.", "Belge yapısı", "vis", "visual"),
            Term("DOC_GRAVURE_PRINTING", "Gravure Printing (Gravür Baskı)", "Baskı dokusu ve ton dağılımı görüntüden vekil olarak karşılaştırılır.", "Baskı", "vis", "print"),
            Term("DOC_GUILLOCHE", "Guilloche (Giyoş Deseni)", "İnce geometrik çizgilerin sürekliliği, yoğunluğu ve keskinliği görüntüyle analiz edilir.", "Desen", "vis", "pattern"),
            Term("DOC_HOLDER_PORTRAIT", "Holder's Portrait (Belge Sahibinin Portresi)", "Portre alanı kenar, doku, renk ve yerleşim uyumu açısından görüntüden incelenir.", "Biyometri", "vis", "portrait"),
            Term("DOC_HOLOGRAM", "Hologram (Hologram)", "Holografik alanın parlaklık, yönsel çizgi ve specular tepki farkı görüntüden vekil olarak analiz edilir.", "Optik unsur", "vis", "hologram", null, 1),
            Term("DOC_OVDOT", "Holographic Microparticles OVDot (Holografik Mikropartiküller OVDot)", "Mikro optik parçacıklar sadece yeterli büyütmeli görüntü varsa kontrol edilebilir.", "Optik unsur", "micro", "micro"),
            Term("DOC_HOT_FOIL_STAMPING", "Hot Foil Stamping (Sıcak Folyo Baskı)", "Folyo parlaklığı, kenar ve renk sürekliliği görüntüden karşılaştırılır.", "Baskı", "vis", "hologram"),
            Term("DOC_ILLUMINATION", "Illumination (Aydınlatma)", "Görüntünün çekim ve ışık koşulu olarak değerlendirilir; tek başına sahtecilik tekniği değildir.", "Çekim koşulu", "vis", "visual"),
            Term("DOC_INKJET_PRINTING", "Inkjet Printing (Mürekkep Püskürtmeli Baskı)", "Nokta yayılımı, kenar pürüzü ve renk dağılımı görüntüden incelenir.", "Baskı", "vis", "print"),
            Term("DOC_INSERT", "Insert (Ek Sayfa / Insert)", "Ek parça kenarları ve yüzey uyumu görüntüden kontrol edilir.", "Belge yapısı", "vis", "visual"),
            Term("DOC_INTAGLIO", "Intaglio Printing (Çukur Baskı / Tifdruk Baskı)", "Kabartı hissedilemez; görüntüde mürekkep kenarı, gölge ve çizgi yoğunluğu vekil olarak incelenir.", "Baskı", "vis", "print"),
            Term("DOC_IR_FLUORESCENT_INK", "IR Fluorescent Inks (IR Floresan Mürekkepler)", "IR görüntüde parlaklık/desen tepkisi referansla karşılaştırılır.", "Özel mürekkep", "ir", "ir"),
            Term("DOC_IRIDESCENT_INK", "Iridescent Ink (Sedefli / Yanardöner Mürekkep)", "Tek açı görüntüde parlaklık ve renk farkı sınırlı olarak analiz edilir.", "Özel mürekkep", "vis", "hologram"),
            Term("DOC_IR_METAMERIC_INK", "IR Metameric Inks (IR Metamerik Mürekkepler)", "VIS ile benzer görünen alanların IR görüntüde farklı tepkisi referansla karşılaştırılır.", "Özel mürekkep", "ir", "ir"),
            Term("DOC_LAMINATE", "Laminate (Laminasyon / Koruyucu Katman)", "Laminasyon kenarı, parlama, kabarcık ve yüzey sürekliliği görüntüden incelenir.", "Koruyucu katman", "vis", "visual"),
            Term("DOC_LAMINATE_OVERPRINT", "Laminate Overprint (Laminasyon Üstü Baskı)", "Üst baskı çizgi ve kontrast sürekliliği görüntüden kontrol edilir.", "Koruyucu katman", "vis", "print"),
            Term("DOC_LASER_ENGRAVING", "Laser Engraving (Lazer Kazıma)", "Gri ton, kenar ve doku karakteri görüntüden karşılaştırılır.", "Kişiselleştirme", "vis", "print"),
            Term("DOC_LASINK", "Laser Photo Image in a Color Matrix LASINK Origin (Renk Matrisi İçinde Lazer Fotoğraf)", "Portre renk matrisi ve ince yapı görüntüden karşılaştırılır.", "Kişiselleştirme", "vis", "portrait"),
            Term("DOC_LASER_PRINTING", "Laser Printing (Lazer Baskı)", "Toner kenarı, doku ve karakter keskinliği görüntüden incelenir.", "Baskı", "vis", "print"),
            Term("DOC_LFI", "Latent Filter Image LFI (Gizli Filtre Görüntüsü LFI)", "Filtre görüntüsü için uygun çekim yoksa yalnızca sınırlı görsel kontrol yapılır.", "Gizli görüntü", "vis", "visual"),
            Term("DOC_KIPP", "Latent Image KIPP (Gizli Görüntü KIPP)", "Açıya bağlı gizli görüntü tek açıdan sınırlı analiz edilir.", "Gizli görüntü", "vis", "hologram"),
            Term("DOC_PEAK", "Latent Image PEAK (Gizli Görüntü PEAK)", "Açıya bağlı gizli görüntü tek açıdan sınırlı analiz edilir.", "Gizli görüntü", "vis", "hologram"),
            Term("DOC_LATENT_MASKED", "Latent Masked Image (Maskelenmiş Gizli Görüntü)", "Gizli görüntü alanı yeterli görsel varsa desen/kontrast üzerinden incelenir.", "Gizli görüntü", "vis", "pattern"),
            Term("DOC_LATENT_MULTICOLOUR", "Latent Multicolour Image (Çok Renkli Gizli Görüntü)", "Renkli gizli görüntü tek görüntüden sınırlı olarak renk/desen farkıyla incelenir.", "Gizli görüntü", "vis", "hologram"),
            Term("DOC_LATENT_SCRAMBLED", "Latent Scrambled Image / Invisible Personal Information (Karıştırılmış Gizli Görüntü / Görünmez Kişisel Bilgi)", "Özel çözümleme yoksa yalnızca görüntüdeki desen bütünlüğü kontrol edilir.", "Gizli görüntü", "vis", "pattern"),
            Term("DOC_LENTICULAR", "Lenticular Technology (Lentiküler Teknoloji)", "Açıya bağlı çoklu görüntü tek açıdan sınırlı olarak analiz edilir.", "Optik unsur", "vis", "hologram"),
            Term("DOC_LETTERPRESS", "Letterpress Printing (Tipo Baskı)", "Karakter kenarı, baskı yoğunluğu ve deformasyon izi görüntüden incelenir.", "Baskı", "vis", "print"),
            Term("DOC_MAGNETIC_INK", "Magnetic Ink (Manyetik Mürekkep)", "Manyetik özellik ölçülmez; sadece basılı alan görüntüden kontrol edilir.", "Özel mürekkep", "vis", "print"),
            Term("DOC_MAGNETIC_STRIPE", "Magnetic Stripe (Manyetik Şerit)", "Şerit konumu, yüzey ve kenar bütünlüğü görüntüden incelenir.", "Veri taşıyıcı", "vis", "visual"),
            Term("DOC_METALLIC_INK", "Metallic Ink (Metalik Mürekkep)", "Metalik parlaklık ve renk yoğunluğu görüntüden karşılaştırılır.", "Özel mürekkep", "vis", "hologram"),
            Term("DOC_METAMERIC_PAIR", "Metameric Ink Pair (Metamerik Mürekkep Çifti)", "Farklı ışık katmanlarında alan tepkisi karşılaştırılır; uygun görüntü yoksa sınırlıdır.", "Özel mürekkep", "vis", "pattern"),
            Term("DOC_MICROPRINT", "Microprint (Mikrobaskı / Mikro Yazı)", "Çok ince metin/çizgi yapısı; büyütmeli görüntüde süreklilik ve kenar keskinliği referansla karşılaştırılır.", "Baskı", "micro", "micro", null, 1),
            Term("DOC_MVC", "Moire Variable Color MVC (Moire Değişken Renk)", "Moire renk/desen etkisi görüntüden sınırlı olarak incelenir.", "Optik unsur", "vis", "hologram"),
            Term("DOC_MLI_CLI", "Multiple Laser Image / Changeable Laser Image MLI / CLI (Çoklu / Değişebilir Lazer Görüntü)", "Açıya bağlı görüntü tek görüntüden sınırlı olarak analiz edilir.", "Kişiselleştirme", "vis", "hologram"),
            Term("DOC_OFFSET_PRINTING", "Offset Printing (Ofset Baskı)", "Renk dağılımı, çizgi yapısı ve baskı dokusu görüntüden karşılaştırılır.", "Baskı", "vis", "print"),
            Term("DOC_FEEL_ID", "Optically variable identification element FEEL-ID (Optik Değişken Kimlik Unsuru FEEL-ID)", "Optik değişken alan görüntüden parlaklık/desen vekiliyle incelenir.", "Optik unsur", "vis", "hologram"),
            Term("DOC_FUSE_ID", "Optically Variable Identification Element FUSE-ID (Optik Değişken Kimlik Unsuru FUSE-ID)", "Optik değişken alan görüntüden parlaklık/desen vekiliyle incelenir.", "Optik unsur", "vis", "hologram"),
            Term("DOC_OVI", "Optically Variable Ink OVI (Optik Değişken Mürekkep)", "VIS/UV parlaklık ve renk tepkisi referansla karşılaştırılır.", "Özel mürekkep", "vis,uv", "ovi", null, 1),
            Term("DOC_OVI_EMBOSSING", "Optically Variable Ink with Embossing (Kabartmalı Optik Değişken Mürekkep)", "Kabartı hissedilemez; renk/parlaklık ve kenar gölgesi görüntüden incelenir.", "Özel mürekkep", "vis", "hologram"),
            Term("DOC_STEP", "Optically variable ink with polarizing effect STEP (Polarizasyon Etkili Optik Değişken Mürekkep STEP)", "Polarizasyon cihazı yoksa yalnızca eldeki görüntüdeki renk/parlaklık farkı incelenir.", "Özel mürekkep", "vis", "hologram"),
            Term("DOC_OVMI", "Optically Variable Magnetic Ink SPARK / OVMI (Optik Değişken Manyetik Mürekkep)", "Manyetik özellik ölçülmez; optik renk/parlaklık tepkisi görüntüden incelenir.", "Özel mürekkep", "vis", "hologram"),
            Term("DOC_DYNAPRINT", "Optically Variable Printed Image Dynaprint (Optik Değişken Basılı Görüntü)", "Açıya bağlı baskı tek görüntüden sınırlı analiz edilir.", "Optik unsur", "vis", "hologram"),
            Term("DOC_ORLOV_PRINTING", "Orlov Printing (Orlov Baskı)", "Renk geçişleri ve çizgi sürekliliği görüntü üzerinden kontrol edilir.", "Baskı", "vis", "pattern"),
            Term("DOC_PASSPORT", "Passport (Pasaport)", "Pasaport genel görünümü ve görsel güvenlik unsurları kontrol edilir; çip veya veri tabanı doğrulaması yapılmaz.", "Belge tipi", "vis", "visual"),
            Term("DOC_PASSPORT_BOOK", "Passport Book (Pasaport Defteri)", "Defter yapısı, sayfa/kapak ve görsel güvenlik unsurları görüntüden incelenir.", "Belge tipi", "vis", "visual"),
            Term("DOC_PENETRATING_INK", "Penetrating Ink (Nüfuz Eden Mürekkep)", "Mürekkebin nüfuzu doğrudan ölçülmez; görüntüde yayılım ve ton farkı izlenir.", "Özel mürekkep", "vis", "print"),
            Term("DOC_PERFORATION", "Perforation (Perforasyon / Delikleme)", "Delik dizilimi, hizalama ve kenar keskinliği görüntüden karşılaştırılır.", "Fiziksel güvenlik", "vis", "pattern"),
            Term("DOC_PHOTOGRAPHIC_PROCESS", "Photographic Process (Fotografik İşlem)", "Fotoğrafik alanın ton, doku ve kenar tutarlılığı görüntüden incelenir.", "Kişiselleştirme", "vis", "portrait"),
            Term("DOC_PLANCHETTES", "Planchettes (Planşetler / Güvenlik Pulları)", "Kağıt içindeki küçük güvenlik parçacıkları yeterli görüntü varsa renk/konum yoğunluğuyla incelenir.", "Kağıt güvenliği", "vis", "pattern"),
            Term("DOC_POLARIZING_FILTER", "Polarizing Filter (Polarizasyon Filtresi)", "Filtre etkisi ölçülmez; yalnızca yüklenen polarize görüntü varsa karşılaştırma yapılır.", "Optik kontrol", "vis", "visual"),
            Term("DOC_RAINBOW_LAMINATE", "Rainbow Effect on Laminate (Laminasyonda Gökkuşağı Etkisi)", "Laminasyondaki renk/parlaklık geçişleri görüntüden kontrol edilir.", "Koruyucu katman", "vis", "hologram"),
            Term("DOC_RAINBOW_PRINTING", "Rainbow Printing (Gökkuşağı Baskı)", "Renk geçişlerinin sürekliliği ve dağılımı görüntüden karşılaştırılır.", "Baskı", "vis", "pattern"),
            Term("DOC_RETROREFLECTIVE", "Retroreflective Coating (Geri Yansıtıcı Kaplama)", "Özel aydınlatma yoksa yalnızca yüklenen görüntüdeki yansıma farkı incelenir.", "Kaplama", "vis", "visual"),
            Term("DOC_SECURITY_THREAD", "Security Thread (Güvenlik İpliği)", "Gömülü veya pencereli ipliğin konumu, sürekliliği ve varsa UV/IR tepkisi görüntüden kontrol edilir.", "Kağıt güvenliği", "vis", "pattern", null, 1),
            Term("DOC_WATERMARK", "Watermark (Filigran)", "Kağıt içi veya katmanlı filigran deseninin referansla aynı konum, kontrast ve süreklilikte olması beklenir.", "Kağıt güvenliği", "watermark", "watermark", null, 1),
            Term("DOC_UV_DULL_PAPER", "UV-Dull Paper (Optik Beyazlatıcı İçermeyen Kağıt)", "Resmi pasaport ve kimlik kağıdı optik beyazlatıcı (OBA) içermez ve 365 nm UV altında mat/karanlık kalır; ticari sahte kağıtlar ise yoğun mavi/camgöbeği ışıma yapar.", "Kağıt güvenliği", "uv", "uv", null, 1),
            Term("DOC_IR_B900", "IR B900 Ink Absorption (B900 Mürekkep Emilim ve Metamerizm Analizi)", "870 nm IR ışığında pasaport numarası/MRZ gibi B900 mürekkeplerin kalması, arka plan desenlerinin ise şeffaflaşıp kaybolması (drop-out) referansla karşılaştırılır.", "Özel mürekkep", "vis,ir", "ir", null, 1)
            ,
            CourseTerm("COURSE_UV_HILITES", "Floresan Parlak Noktalar / Hi-Lites", "Kağıdın içinde UV altında floresan parlayan küçük partiküller sayfa boyunca dağınık ve farklı renklerde görülebilir.", "Kağıt güvenliği", "uv", "uv", "Partiküller kağıdın içinde, rastlantısal dağılımda ve belge genelinde tutarlı görünmelidir.", "Partiküllerin yüzeyde basılmış gibi durması, aynı yerde tekrarlanması veya hiç görünmemesi sahte kağıt şüphesidir."),
            CourseTerm("COURSE_UV_FIBERS_PLANCHETTES", "UV Lifler ve Planşetler", "Güvenlik lifleri ve planşetler gerçek güvenlik kağıdında kağıt hamuru içinde yer alır; taklitlerde genellikle yüzeye basılır veya çizilir.", "Kağıt güvenliği", "uv", "uv", "Lifler kağıdın içinde, derinlik hissiyle ve sayfadan sayfaya değişen rastlantısal konumlarda görünmelidir.", "Liflerin yüzeyde durması, aynı yerlerde tekrar etmesi veya bütün sayfalarda aynı dağılımı vermesi sahte sayfa riskidir."),
            CourseTerm("COURSE_WATERMARK_FORGERY", "Taklit Filigran Kontrolü", "Gerçek filigran kağıt üretiminde oluşur; sonradan kağıda eklenemez. Sahte filigran baskı, cila veya kabartma ile taklit edilebilir.", "Kağıt güvenliği", "watermark", "watermark", "Gerçek filigran iletilen ışıkta yumuşak geçişli ve bulanık kenarlı görünür; UV altında görünmemelidir.", "Keskin sınırlı filigran, yüzey baskısı gibi görünüm, UV altında görünürlük veya aşırı belirgin kenarlar sahte filigran göstergesidir."),
            CourseTerm("COURSE_GUILLOCHE_COMPLEX_PATTERN", "Giyoş Desen ve Karmaşık Arka Plan", "Giyoş desenler, çarpık arka planlar ve karmaşık taramalar güvenlikli belgelerde taklidi zorlaştırmak için kullanılır.", "Desen", "vis,micro", "pattern", "Çizgiler kesintisiz, ince, düzenli ve renk geçişleriyle uyumlu olmalıdır.", "Dijital baskı noktaları, çizgi kopmaları, bulanık kenar, düşük çözünürlük veya desenin arka planla uyumsuzluğu sahtecilik göstergesidir."),
            CourseTerm("COURSE_DIGITAL_PRINT_IMITATION", "Dijital Baskı ile Taklit", "Sahte belgelerde güvenlik baskıları çoğunlukla dijital baskı tekniğiyle taklit edilir.", "Baskı", "vis,micro", "print", "Gerçek baskıda çizgiler ve tram yapısı kullanılan özgün baskı tekniğiyle uyumlu olmalıdır.", "Siyah dışındaki alanların kırmızı-sarı-mavi noktalardan oluşması, tram noktalarının belirginleşmesi veya arka planın noktasal dağılması dijital taklit riskidir."),
            CourseTerm("COURSE_INTAGLIO_FORGERY", "Sahte Intaglio / Termografi Taklidi", "Gerçek intaglio baskıdaki kabarıklık hissi sahte belgelerde termografi veya yüzey kabartma yöntemleriyle taklit edilebilir.", "Baskı", "vis,micro", "print", "Intaglio çizgilerinde net mürekkep birikimi, doğal kabarıklık ve yüksek kaliteli çizgi yapısı beklenir.", "Reçine etkisi, yüzeyde sonradan kabartılmış görüntü, zayıf çizgi detayı veya beyaz kağıda sürtünce iz bırakması sahte intaglio göstergesidir."),
            CourseTerm("COURSE_PERFORATION_TACTILE", "Perforasyon / Tank İzi Baskı", "Belge numarası veya güvenlik işareti delikleri lazer ya da mekanik perforasyonla oluşturulabilir.", "Fiziksel güvenlik", "vis,micro", "pattern", "Deliklerin hizası, boyut değişimi ve kenar yapısı belge türünün üretim tekniğiyle uyumlu olmalıdır.", "Kalkık kenarlar, yanık izi beklenen yerde mekanik iz, yanlış hizalama veya düzensiz delik çapı sahte sayfa/değiştirme göstergesidir."),
            CourseTerm("COURSE_IRIDESCENT_INK", "Yanardöner / Sedefli Mürekkep", "Yanardöner mürekkepler görüş açısı veya aydınlatma değiştiğinde inci benzeri parlaklık ve renk değişimi verir.", "Özel mürekkep", "vis", "hologram", "Açı değişiminde parlaklık ve renk tepkisi yumuşak, tasarımla uyumlu ve referansla aynı bölgede olmalıdır.", "Sabit mat görünüm, renk değişiminin olmaması veya parlaklığın farklı alanda oluşması taklit mürekkep riskidir."),
            CourseTerm("COURSE_ANTI_STOKES", "Anti-Stokes Mürekkep", "Anti-Stokes mürekkep yaklaşık 900 nm IR uyarım altında görünür bantta floresan tepki verebilen özel güvenlik mürekkebidir.", "Özel mürekkep", "ir", "ir", "Uygun IR ekipmanı altında beklenen bölgede kontrollü floresan tepki görülmelidir.", "Tepkinin hiç olmaması, yanlış yerde oluşması veya referans desenle uyuşmaması özel mürekkep taklidi şüphesidir."),
            CourseTerm("COURSE_RAINBOW_PRINTING", "Gökkuşağı Baskı", "Gökkuşağı baskı farklı renklerin akıcı biçimde birleştiği çok renkli güvenlik tasarımları üretir.", "Baskı", "vis", "pattern", "Renk geçişleri kesintisiz, yumuşak ve çizgi deseniyle uyumlu olmalıdır.", "Keskin renk kırılması, noktasal dijital dağılım veya referans renkten belirgin sapma sahte baskı göstergesidir."),
            CourseTerm("COURSE_SEE_THROUGH_REGISTER", "Saydam Örtüştürmeli Baskı", "Tasarımın bir kısmı sayfanın önüne, kalanı arkasına basılır; iletilen ışıkta iki parça birleşerek tamamlanmış şekil oluşturur.", "Baskı", "vis,watermark", "pattern", "Işığa tutulduğunda ön ve arka baskılar kusursuz hizalanarak tek şekil oluşturmalıdır.", "Hizalama kayması, eksik parça veya iki yüzün farklı baskı kalitesi sayfa değiştirme ya da sahte baskı riskidir."),
            CourseTerm("COURSE_DOVID_KINEGRAM", "DOVID / Kinegram", "Kırınımlı optik değişken görüntü cihazları açı değişiminde hareket, renk değişimi ve ince kinematik efektler gösterir.", "Optik unsur", "vis", "hologram", "Belge oynatıldığında hareket, renk ve tasarım geçişleri referansla uyumlu çalışmalıdır.", "Hareketin olmaması, düz folyo görünümü, düşük detay veya yanlış renk değişimi OVD taklidi göstergesidir."),
            CourseTerm("COURSE_MRZ_STRUCTURE", "MRZ Alan Yapısı ve OCR-B", "ICAO 9303 MRZ verisinin görünür, cihazca okunabilir ve standart karakter setiyle sunulmasını öngörür.", "MRZ", "vis", "text", "Pasaport TD3 MRZ iki satırdan ve her satır 44 karakterden oluşmalı; alanlar, ayraçlar ve kontrol haneleri doğru yerde olmalıdır.", "Satır uzunluğu uyuşmazlığı, doğum tarihi/veri eşleşmemesi, hatalı kontrol basamağı veya ayraçların yanlış kullanımı veri değişikliği riskidir."),
            CourseTerm("COURSE_CAMOUFLAGE_DOCUMENT", "Kamuflaj Belge", "Artık var olmayan veya yeni isim almış ülkeler adına düzenlenmiş, uyruk/kimlik ispatı sağlamayan belgelerdir.", "Belge tipi", "vis", "visual", "Belgeyi veren ülke ve belge türü güncel/gerçek idari otoriteyle uyumlu olmalıdır.", "Eski ülke adıyla yeni tarihli belge, tanınmayan otorite veya şüpheli ülke adı kamuflaj belge riskidir."),
            CourseTerm("COURSE_ALTERED_PASSPORT", "Üzerinde Oynanmış Pasaport", "Gerçek pasaport üzerinde veri, fotoğraf, sayfa, vize etiketi, belge numarası veya elektronik çip alanlarında değişiklik yapılabilir.", "Sahtecilik yöntemi", "vis,uv,ir", "visual", "Belgenin tüm bölümleri yaş, renk, baskı, dikiş, MRZ ve güvenlik tepkileri bakımından birbiriyle uyumlu olmalıdır.", "Fotoğraf/veri değişikliği, sayfa değiştirme, bilgi silme, belge numarası oynama veya çip hasarı çapraz kontrol gerektirir."),
            CourseTerm("COURSE_COUNTERFEIT_PAGE", "Sahte Sayfa", "Pasaporttaki herhangi bir sayfa tamamen sahte üretilip gerçek sayfanın yerine konabilir.", "Sahtecilik yöntemi", "vis,uv,watermark,micro", "pattern", "Sayfanın kağıt, baskı, UV, filigran, emniyet teli ve numaralandırma özellikleri aynı pasaporttaki diğer sayfalarla uyumlu olmalıdır.", "UV parlaklığı, kağıt farklılığı, düşük baskı kalitesi veya güvenlik özelliklerinin basılmış gibi görünmesi sahte sayfa göstergesidir."),
            CourseTerm("COURSE_PAGE_SEPARATION", "Sayfaların Ayrılması / Yeniden Birleştirme", "Sayfa iki ince yaprağa ayrılıp başka sayfayla birleştirilebilir; güvenlik özellikleri bu işlemden etkilenir.", "Sahtecilik yöntemi", "vis,watermark", "visual", "Sayfa kenarları, köşeler, filigran, emniyet teli ve perforasyonlar doğal ve hizalı olmalıdır.", "Kırışma, yanlış hizalanmış köşe, zedelenmiş emniyet teli, net olmayan filigran veya yeniden dikim/yapıştırma izi müdahale kanıtıdır."),
            CourseTerm("COURSE_DATA_ERASURE_CHANGE", "Veri Değişikliği ve Silinmesi", "Kişisel veri, damga, vize veya belge bilgileri fiziksel ya da kimyasal yöntemlerle silinebilir/değiştirilebilir.", "Sahtecilik yöntemi", "vis,uv,ir,micro", "text", "Veri alanları arka plan desenini, baskı rengini ve yüzey dokusunu bozmadan belgeyle bütünleşik olmalıdır.", "Kazıma, kimyasal leke, UV/IR reaksiyon farkı, mürekkep kopması veya veri ile MRZ arasında eşleşmeme değişiklik göstergesidir."),
            CourseTerm("COURSE_PAGE_REMOVAL", "Sayfa Çıkartma", "İstenmeyen bilgiyi kaldırmak veya sayfayı başka amaçla kullanmak için pasaporttan sayfa çıkarılabilir.", "Sahtecilik yöntemi", "vis", "visual", "Sayfa numaraları sıralı olmalı, vize/damga izleri ve son sayfa bağlantıları tutarlı görünmelidir.", "Eksik sayfa numarası, yapışkan kalıntısı, renk değişimi, girinti veya ıslak damga izi sayfa çıkarma riskidir."),
            CourseTerm("COURSE_BINDING_STITCHING_TAMPER", "Dikiş ve Cilt Müdahalesi", "Dikişler pasaport yapısını korur; sökülüp yeniden dikildiğinde müdahale kanıtı bırakabilir.", "Belge yapısı", "vis,uv", "visual", "Dikişler düzenli, gerginliği tutarlı ve sayfa desenleriyle doğal hizalı olmalıdır.", "Gevşek iplik, düzensiz dikiş, kesilmiş dikiş, yapıştırıcı izi veya UV altında dikiş çevresinde farklı reaksiyon müdahale göstergesidir."),
            CourseTerm("COURSE_VISA_STAMP_TAMPER", "Vize Etiketleri ve Damga Müdahalesi", "Vize etiketi ve giriş/çıkış damgaları pasaportun kullanım geçmişini gösterir; belge bilgileriyle eşleşmelidir.", "Vize ve damga", "vis,uv,micro", "print", "Vize/damga bilgileri pasaport verileriyle uyumlu, arka plan baskısı kaliteli ve koruyucu unsurlar kesintisiz olmalıdır.", "Düşük kaliteli arka plan, koruyucu unsur çevresinde kesik, kabartma taklidi veya bilgi uyumsuzluğu vize/damga oynama riskidir.")
        };

        public static readonly IReadOnlyList<Entry> PriorityPhase1 = AllTerms
            .Where(e => e.Phase == 1)
            .ToList();

        public static Entry Find(string techniqueId)
        {
            return AllTerms.FirstOrDefault(e => e.TechniqueId == techniqueId);
        }

        private static Entry Term(string id, string title, string description, string category,
            string layers, string profile, string requiredDevice = null, int phase = 0)
        {
            return new Entry
            {
                TechniqueId = id,
                TitleTr = title,
                DescriptionTr = description,
                CategoryTr = category,
                RequiredLayers = (layers ?? "vis").Split(',').Select(x => x.Trim()).Where(x => x.Length > 0).ToArray(),
                RequiredDeviceTr = requiredDevice ?? "Standart görüntü",
                ExpectedObservationTr = "Referans belgeyle aynı konum, yoğunluk, kontrast, renk tepkisi ve desen sürekliliği beklenir.",
                ForgeryIndicatorsTr = "Konum kayması, desen kopması, düşük keskinlik, farklı parlaklık/renk tepkisi, düz baskı hissi veya yerel doku farkı risk göstergesidir.",
                AnalysisProfile = profile,
                CanAnalyzeFromImage = true,
                Phase = phase
            };
        }

        private static Entry CourseTerm(string id, string title, string description, string category,
            string layers, string profile, string expected, string indicators)
        {
            var entry = Term(id, title, description, category, layers, profile, "Kursiyer kitabı / görsel inceleme", 1);
            entry.ExpectedObservationTr = expected;
            entry.ForgeryIndicatorsTr = indicators;
            return entry;
        }
    }
}
