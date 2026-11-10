const fs = require('fs');
const path = require('path');
const { execSync } = require('child_process');

console.log('=== EdisonTD #9797 - Azerbaycan Ulusal Pasaportu Paket Oluşturucu Başlatıldı ===');

const userProfile = process.env.USERPROFILE || 'C:\\Users\\fb';
const repoDir = path.resolve(__dirname, '..');
const srcTempDir = path.join(__dirname, 'temp_9797');
const buildCezaDir = path.join(__dirname, 'build_9797_cezapkg');
const buildRefDir = path.join(__dirname, 'build_9797_refpkg');

// Hedef Dizinler
const desktopSahtecilikDir = path.join(userProfile, 'Desktop', 'SAHTECİLİK PAKETLER');
const desktopCezaDir = path.join(userProfile, 'Desktop', 'CEZA EĞİTİM KLASÖRÜ');
const gzpcezaDir = path.join(userProfile, 'source', 'repos', 'GZPCEZA');
const uploadsRefDir = path.join(repoDir, 'Sahtecilik', 'Uploads', 'References', '9797');
const offlineRefDir = path.join(repoDir, 'Sahtecilik', 'App_Data', 'OfflineReferenceImages');
const repoPackagesDir = path.join(repoDir, 'Scripts', 'packages');

[buildCezaDir, buildRefDir, desktopSahtecilikDir, desktopCezaDir, uploadsRefDir, offlineRefDir, repoPackagesDir].forEach(d => {
  if (!fs.existsSync(d)) fs.mkdirSync(d, { recursive: true });
});

const cezaImagesDir = path.join(buildCezaDir, 'images');
const refImagesDir = path.join(buildRefDir, 'images');
if (!fs.existsSync(cezaImagesDir)) fs.mkdirSync(cezaImagesDir, { recursive: true });
if (!fs.existsSync(refImagesDir)) fs.mkdirSync(refImagesDir, { recursive: true });

// Orijinal Görseller
const allImages = [
  '01-cover.jpg',
  '02-front_endpaper.jpg',
  '03-personalisation.jpg',
  '04-binding.jpg',
  '05-watermark_1_.jpg',
  '06-image_of_bearer_1_.jpg',
  '07-image_security_1_.jpg',
  '08-uv_reaction_identity_page_card_front_.jpg',
  '09-security_feature_7_.jpg',
  '10-security_feature_8_.jpg',
  '11-security_feature_9_.jpg',
  '12-security_feature_10_.jpg',
  'cover.jpg'
];

for (const img of allImages) {
  const src = path.join(srcTempDir, img);
  if (fs.existsSync(src)) {
    fs.copyFileSync(src, path.join(cezaImagesDir, img));
    fs.copyFileSync(src, path.join(refImagesDir, img));
    fs.copyFileSync(src, path.join(buildRefDir, img));
    fs.copyFileSync(src, path.join(uploadsRefDir, img));
  }
}

// Spektral Görseller (Sahtecilik standartları: vis, uv, ir, watermark, microprint)
const spectralMap = {
  'vis.jpg': '03-personalisation.jpg',
  'uv.jpg': '08-uv_reaction_identity_page_card_front_.jpg',
  'ir.jpg': '04-binding.jpg',
  'watermark.jpg': '05-watermark_1_.jpg',
  'microprint.jpg': '11-security_feature_9_.jpg'
};

for (const [specName, origName] of Object.entries(spectralMap)) {
  const src = path.join(srcTempDir, origName);
  if (fs.existsSync(src)) {
    fs.copyFileSync(src, path.join(buildRefDir, specName));
    fs.copyFileSync(src, path.join(refImagesDir, specName));
    fs.copyFileSync(src, path.join(uploadsRefDir, specName));
  }
}

// -------------------------------------------------------------
// 1. egitim.html (İnteraktif Eğitim Dokümanı)
// -------------------------------------------------------------
const egitimHtml = `<!DOCTYPE html>
<html lang="tr">
<head>
  <meta charset="UTF-8">
  <title>Azerbaycan Biyometrik Pasaportu (Model 2024 Güncellenmiş Biyoveri Sayfası) - Güvenlik ve İnceleme Rehberi</title>
  <style>
    body { font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Arial, sans-serif; line-height: 1.6; color: #1e293b; background: #f8fafc; margin: 0; padding: 24px; }
    .container { max-width: 1080px; margin: 0 auto; background: #ffffff; border-radius: 12px; box-shadow: 0 4px 16px rgba(0,0,0,0.06); padding: 36px; }
    .header-badge { display: inline-block; background: #059669; color: #ffffff; padding: 4px 12px; border-radius: 20px; font-size: 13px; font-weight: 600; text-transform: uppercase; margin-bottom: 12px; }
    h1 { margin: 0 0 8px 0; color: #0f172a; font-size: 28px; font-weight: 700; }
    .subtitle { color: #64748b; font-size: 16px; margin-bottom: 24px; }
    .spec-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(220px, 1fr)); gap: 16px; margin-bottom: 32px; background: #f1f5f9; padding: 20px; border-radius: 8px; }
    .spec-item { font-size: 14px; }
    .spec-label { font-weight: 600; color: #475569; display: block; }
    .spec-val { color: #0f172a; font-weight: 500; font-size: 15px; }
    .section-title { font-size: 20px; font-weight: 700; color: #0f172a; border-left: 4px solid #059669; padding-left: 12px; margin: 32px 0 16px 0; }
    .card-comparison { display: grid; grid-template-columns: repeat(auto-fit, minmax(460px, 1fr)); gap: 24px; margin-bottom: 32px; }
    .card-box { border: 1px solid #e2e8f0; border-radius: 8px; overflow: hidden; background: #ffffff; }
    .card-box img { width: 100%; height: auto; display: block; }
    .card-box-desc { padding: 16px; font-size: 14px; color: #334155; }
    .card-box-desc strong { color: #0f172a; }
    .feature-list { list-style: none; padding: 0; margin: 0; }
    .feature-list li { margin-bottom: 12px; padding-left: 28px; position: relative; font-size: 14px; }
    .feature-list li::before { content: "✓"; position: absolute; left: 0; color: #059669; font-weight: bold; }
    .alert-box { background: #f0fdf4; border: 1px solid #bbf7d0; border-radius: 8px; padding: 16px; margin: 24px 0; color: #166534; font-size: 14px; }
  </style>
</head>
<body>
<div class="container">
  <div class="header-badge">EdisonTD #9797 • Resmi Adli İnceleme Rehberi</div>
  <h1>Azerbaycan Biyometrik Pasaportu (Model 2024 Güncellenmiş Biyoveri Sayfası)</h1>
  <div class="subtitle">Azərbaycan Respublikası • Ümumvətəndaş Pasportu • Belge Kodu: 558.NAP.006.S.0</div>

  <div class="spec-grid">
    <div class="spec-item"><span class="spec-label">Ülke / Kod</span><span class="spec-val">Azerbaycan (AZE)</span></div>
    <div class="spec-item"><span class="spec-label">Model Serisi</span><span class="spec-val">006 - Model 2024 (Updated Biodata Page)</span></div>
    <div class="spec-item"><span class="spec-label">Format / Ebat</span><span class="spec-val">ICAO ID-3 (125 x 88 mm)</span></div>
    <div class="spec-item"><span class="spec-label">Sayfa Sayısı</span><span class="spec-val">50 Sayfa (Polikarbonat Kart + 3-49 Vize)</span></div>
    <div class="spec-item"><span class="spec-label">Dolaşıma Giriş</span><span class="spec-val">11 Temmuz 2024</span></div>
    <div class="spec-item"><span class="spec-label">Geçerlilik Süresi</span><span class="spec-val">10 Yıl (10.07.2034)</span></div>
    <div class="spec-item"><span class="spec-label">Tanzim Makamı</span><span class="spec-val">Daxili İşlər Nazirliyi (Ministry of Internal Affairs)</span></div>
    <div class="spec-item"><span class="spec-label">Cilt Dikişi</span><span class="spec-val">Tek Renk Beyaz İplik & Menteşe (Hinge)</span></div>
  </div>

  <div class="section-title">1. Kapak ve Biyografik Veri Sayfası Analizi</div>
  <div class="card-comparison">
    <div class="card-box">
      <img src="01-cover.jpg" alt="Azerbaycan Pasaport Kapağı">
      <div class="card-box-desc">
        <strong>Ön Kapak:</strong> Koyu yeşil sentetik/polimer malzeme, altın varak baskılı Azerbaycan Devlet Arması, çip logosu ve kabartmalı kenar çizgileri.
      </div>
    </div>
    <div class="card-box">
      <img src="03-personalisation.jpg" alt="Polikarbonat Biyografik Sayfa">
      <div class="card-box-desc">
        <strong>Polikarbonat Biyoveri Sayfası (Model 2024):</strong> 2024 yılında güncellenen yüksek güvenlikli polikarbonat veri sayfası. Lazer kazıma gri tonlamalı portre, O.V.I. optik değişken eleman, şeffaf OVD cihazı ve ICAO 9303 TD3 2-satırlı MRZ bandı.
      </div>
    </div>
  </div>

  <div class="section-title">2. Temel Güvenlik Unsurları ve Sahtecilik Kontrol Noktaları</div>
  <ul class="feature-list">
    <li><strong>Güncellenmiş Polikarbonat Veri Sayfası (Model 2024):</strong> Pasaport gövdesine esnek menteşe (*bound in with a hinge*) ile tutturulmuştur. Katman ayrılmasına karşı tek parça monolitik yapıdadır.</li>
    <li><strong>O.V.I. (Optik Değişken Mürekkep):</strong> Belgeye farklı bakış açılarından bakıldığında renk değiştiren yüksek güvenlikli O.V.I. unsuru.</li>
    <li><strong>Şeffaf OVD (Difraktif Optik Eleman):</strong> Hamili portresi üzerine taşan ve mikroskobik optik kırınım çizgileri içeren difraktif güvenlik elemanı.</li>
    <li><strong>Tek Renkli Beyaz Dikiş İpliği:</strong> 50 sayfalık kitapçık sağlam tek beyaz iplik ile dikiş yapılmıştır.</li>
    <li><strong>Çok Tonlu Vize Sayfaları Filigranı:</strong> 3 ila 50. sayfalar arasında kağıt hamuruna gömülü konumlandırılmış emniyet filigranı.</li>
    <li><strong>Gizli Görüntü (Latent Image):</strong> Ön kapak içine ışığı eğik açıyla düşürerek görülebilen gizli grafik desen.</li>
  </ul>

  <div class="section-title">3. 365 nm Mor Ötesi (UV) Floresan Işıma Analizi</div>
  <div class="card-comparison">
    <div class="card-box">
      <img src="08-uv_reaction_identity_page_card_front_.jpg" alt="UV Floresan Işıma">
      <div class="card-box-desc">
        <strong>Ön Yüz UV Reaksiyonu:</strong> Donuk polikarbonat yüzey üzerinde parlayan Beyaz/Mavi ve Sarı/Yeşil görünmez floresan güvenlik mürekkepleri.
      </div>
    </div>
    <div class="card-box">
      <img src="11-security_feature_9_.jpg" alt="OVI Güvenlik Detayı">
      <div class="card-box-desc">
        <strong>O.V.I. & Mikrobaskı Detayı:</strong> Optik değişken mürekkep yapısı ve adli büyüteç (10x-30x) altında okunan mikro metin hatları.
      </div>
    </div>
  </div>

  <div class="alert-box">
    <strong>Hudut Muayene Protokolü:</strong> 2024 yılı güncellenmiş biyografik sayfasında sahte pasaport tespitinde öncelikle menteşe dikiş bağlantısı, lazer kazıma derinliği ve O.V.I. renk kayması kontrol edilmelidir.
  </div>
</div>
</body>
</html>`;

fs.writeFileSync(path.join(cezaImagesDir, 'egitim.html'), egitimHtml, 'utf8');

// -------------------------------------------------------------
// 2. CEZAM Eğitim Paketi JSON Dosyaları
// -------------------------------------------------------------
// manifest.json
const cezaManifest = {
  packageCode: "AZE-NAP-006-9797",
  packageTitle: "Azerbaycan Ulusal Biyometrik Pasaportu (Model 2024) Belge İnceleme ve Güvenlik Eğitimi",
  packageVersion: "1.0.0",
  language: "tr-TR",
  createdAt: new Date().toISOString(),
  source: "EdisonTD",
  sourceUrl: "https://www.edisontd.nl/document-details/9797",
  documentCode: "558.NAP.006.S.0",
  countryName: "Azerbaycan",
  documentType: "Ulusal Biyometrik Pasaport (National Passport - e-Passport)",
  requiresInternet: false
};
fs.writeFileSync(path.join(buildCezaDir, 'manifest.json'), JSON.stringify(cezaManifest, null, 2), 'utf8');

// course.json
const cezaCourse = {
  sourceId: null,
  courseKey: "course-aze-nap-9797",
  courseTitle: "Azerbaycan Ulusal Biyometrik Pasaportu (Model 2024 Güncellenmiş Biyoveri Sayfası) Güvenlik Eğitimi",
  courseDescription: "11 Temmuz 2024 tarihinde dolaşıma giren 558.NAP.006.S.0 (Model 2024) serisi Azerbaycan e-pasaportunun 50 sayfalık kitapçık yapısı, menteşeli polikarbonat biyoveri sayfası, tek renkli beyaz dikiş ipliği, O.V.I., şeffaf OVD, konumlandırılmış filigran ve UV floresan analizini kapsayan uzmanlık eğitimi.",
  categoryName: "Pasaport ve Seyahat Belgesi İnceleme Eğitimleri",
  isActive: true,
  coverFileName: "images/cover.jpg",
  resourceFileName: "images/egitim.html"
};
fs.writeFileSync(path.join(buildCezaDir, 'course.json'), JSON.stringify(cezaCourse, null, 2), 'utf8');

// exam.json
const cezaExam = [
  {
    sourceId: null,
    examKey: "exam-aze-nap-9797",
    courseKey: "course-aze-nap-9797",
    title: "Azerbaycan Biyometrik Pasaportu (Model 2024) Değerlendirme Sınavı",
    description: "558.NAP.006.S.0 kodlu Azerbaycan Model 2024 pasaportunun teknik parametrelerini, polikarbonat kart menteşesini, dikiş yapısını, O.V.I. ve UV özelliklerini ölçen 10 soruluk değerlendirme sınavı.",
    durationMinutes: 15,
    passingScore: 70,
    isActive: true
  }
];
fs.writeFileSync(path.join(buildCezaDir, 'exam.json'), JSON.stringify(cezaExam, null, 2), 'utf8');

// contents.json
const cezaContents = [
  {
    sourceId: null,
    contentKey: "content-aze-guide-html",
    courseKey: "course-aze-nap-9797",
    contentType: "HTML",
    contentTitle: "Azerbaycan Biyometrik Pasaportu (Model 2024) - Kapsamlı Belge Güvenlik Rehberi",
    contentDescription: "Model 2024 güncellenmiş polikarbonat biyoveri sayfası ve pasaportun tüm güvenlik unsurları rehberi.",
    fileName: "images/egitim.html",
    sortOrder: 1
  },
  {
    sourceId: null,
    contentKey: "content-aze-img-01",
    courseKey: "course-aze-nap-9797",
    contentType: "Image",
    contentTitle: "01 - Pasaport Kapağı (Koyu Yeşil Sentetik Malzeme, Altın Varak)",
    contentDescription: "Koyu yeşil kapak, altın varak Azerbaycan Devlet Arması ve biyometrik çip sembolü.",
    fileName: "images/01-cover.jpg",
    sortOrder: 2
  },
  {
    sourceId: null,
    contentKey: "content-aze-img-02",
    courseKey: "course-aze-nap-9797",
    contentType: "Image",
    contentTitle: "02 - Ön Kapak İçi (Front Endpaper & Gizli Görüntü)",
    contentDescription: "Ön kapak içi güvenlik desenleri ve latent image (gizli görüntü) alanı.",
    fileName: "images/02-front_endpaper.jpg",
    sortOrder: 3
  },
  {
    sourceId: null,
    contentKey: "content-aze-img-03",
    courseKey: "course-aze-nap-9797",
    contentType: "Image",
    contentTitle: "03 - Güncellenmiş Polikarbonat Biyografik Veri Sayfası (Specimen)",
    contentDescription: "2024 serisi güncellenmiş polikarbonat biyoveri sayfası, gri tonlamalı lazer portre ve ICAO TD3 MRZ alanı.",
    fileName: "images/03-personalisation.jpg",
    sortOrder: 4
  },
  {
    sourceId: null,
    contentKey: "content-aze-img-04",
    courseKey: "course-aze-nap-9797",
    contentType: "Image",
    contentTitle: "04 - Ciltleme ve Dikiş İpliği (Beyaz Tek Renkli İplik & Menteşe)",
    contentDescription: "50 sayfalık pasaportun dikiş yapısı, beyaz tek renkli dikiş ipliği ve menteşe bağlantısı.",
    fileName: "images/04-binding.jpg",
    sortOrder: 5
  },
  {
    sourceId: null,
    contentKey: "content-aze-img-05",
    courseKey: "course-aze-nap-9797",
    contentType: "Image",
    contentTitle: "05 - Vize Sayfaları Çok Tonlu Filigranı (Sayfa 3-50)",
    contentDescription: "Vize sayfalarında yer alan konumlandırılmış kağıt filigranı.",
    fileName: "images/05-watermark_1_.jpg",
    sortOrder: 6
  },
  {
    sourceId: null,
    contentKey: "content-aze-img-06",
    courseKey: "course-aze-nap-9797",
    contentType: "Image",
    contentTitle: "06 - Hamili Fotoğrafı (Gri Tonlamalı Lazer Kazıma)",
    contentDescription: "Polikarbonat karta uygulanan gri tonlamalı yüksek çözünürlüklü lazer portre baskısı.",
    fileName: "images/06-image_of_bearer_1_.jpg",
    sortOrder: 7
  },
  {
    sourceId: null,
    contentKey: "content-aze-img-07",
    courseKey: "course-aze-nap-9797",
    contentType: "Image",
    contentTitle: "07 - Şeffaf OVD Fotoğraf Güvenlik Cihazı",
    contentDescription: "Fotoğraf üzerinde yer alan şeffaf difraktif optik değişken cihaz (OVD).",
    fileName: "images/07-image_security_1_.jpg",
    sortOrder: 8
  },
  {
    sourceId: null,
    contentKey: "content-aze-img-08",
    courseKey: "course-aze-nap-9797",
    contentType: "Image",
    contentTitle: "08 - 365 nm UV Mor Ötesi Floresan Tepkileri",
    contentDescription: "UV ışık altında parlayan Beyaz/Mavi ve Sarı/Yeşil görünmez floresan mürekkepler.",
    fileName: "images/08-uv_reaction_identity_page_card_front_.jpg",
    sortOrder: 9
  },
  {
    sourceId: null,
    contentKey: "content-aze-img-09",
    courseKey: "course-aze-nap-9797",
    contentType: "Image",
    contentTitle: "09 - O.V.I. (Optik Değişken Mürekkep)",
    contentDescription: "Bakış açısına göre renk değiştiren yüksek güvenlikli O.V.I. unsuru.",
    fileName: "images/11-security_feature_9_.jpg",
    sortOrder: 10
  }
];
fs.writeFileSync(path.join(buildCezaDir, 'contents.json'), JSON.stringify(cezaContents, null, 2), 'utf8');

// questions.json (10 Soruluk Sınav)
const cezaQuestions = [
  {
    id: 1,
    examKey: "exam-aze-nap-9797",
    question: "Azerbaycan Model 2024 (Güncellenmiş Biyoveri Sayfası) Ulusal Pasaportu hangi tarihte dolaşıma girmiştir?",
    options: ["11 Temmuz 2024", "01 Ağustos 2021", "15 Ocak 2020", "01 Aralık 2023"],
    correctAnswer: 0,
    explanation: "Azerbaycan Model 2024 güncellenmiş biyoveri sayfalı pasaportu 11 Temmuz 2024 tarihinde dolaşıma girmiştir.",
    points: 10
  },
  {
    id: 2,
    examKey: "exam-aze-nap-9797",
    question: "Pasaport kitapçığı toplam kaç sayfadan oluşmaktadır?",
    options: ["50 Sayfa", "34 Sayfa", "48 Sayfa", "64 Sayfa"],
    correctAnswer: 0,
    explanation: "Azerbaycan e-pasaportu polikarbonat kart dahil toplam 50 sayfadan oluşmaktadır (vize sayfaları 3-49 arasıdır).",
    points: 10
  },
  {
    id: 3,
    examKey: "exam-aze-nap-9797",
    question: "Pasaportun ön kapak rengi ve malzemesi nedir?",
    options: ["Koyu Yeşil - Sentetik/Polimer", "Koyu Kırmızı - Sentetik", "Koyu Mavi - Sentetik", "Siyah - Deri"],
    correctAnswer: 0,
    explanation: "Pasaport kapağı koyu yeşil (dark green) sentetik/polimer malzemeden üretilmiştir.",
    points: 10
  },
  {
    id: 4,
    examKey: "exam-aze-nap-9797",
    question: "Polikarbonat biyografik veri sayfasının kitapçığa tutturulma yöntemi nedir?",
    options: ["Menteşe (Hinge) ile dikişe bağlanmıştır", "Doğrudan yapıştırılmıştır", "Metal zımba ile tutturulmuştur", "Plastik spiral"],
    correctAnswer: 0,
    explanation: "Polikarbonat veri sayfası esnek bir tekstil/menteşe şeridi (hinge) vasıtasıyla dikiş omurgasına bağlanmıştır.",
    points: 10
  },
  {
    id: 5,
    examKey: "exam-aze-nap-9797",
    question: "Pasaport dikişinde kullanılan ipliğin özellikleri nedir?",
    options: ["Tek renkli beyaz iplik", "Üç renkli mavi-pembe-beyaz iplik", "Çift renkli kırmızı-yeşil iplik", "Siyah naylon ip"],
    correctAnswer: 0,
    explanation: "Kitapçık tek renkli beyaz (single colour white thread) dikiş ipliği ile dikilmiştir.",
    points: 10
  },
  {
    id: 6,
    examKey: "exam-aze-nap-9797",
    question: "Hamili fotoğrafının karta uygulanma yöntemi ve güvenlik elemanı nedir?",
    options: ["Lazer kazıma gri tonlamalı portre ve şeffaf OVD cihazı", "Renkli yapıştırma fotoğraf", "Inkjet renkli baskı ve hologram", "Termal baskı"],
    correctAnswer: 0,
    explanation: "Fotoğraf lazer kazıma (grayscale) olarak polikarbonat karta entegre edilmiş ve üzeri şeffaf OVD ile korunmuştur.",
    points: 10
  },
  {
    id: 7,
    examKey: "exam-aze-nap-9797",
    question: "Belgede yer alan makine okunabilir alan (MRZ) hangi standarttadır?",
    options: ["ICAO 9303 TD3 (2 Satır x 44 Karakter)", "ICAO 9303 TD1 (3 Satır x 30 Karakter)", "ICAO 9303 TD2 (2 Satır x 36 Karakter)", "1 Satırlı Barkod"],
    correctAnswer: 0,
    explanation: "Standart pasaport veri sayfalarında (ID-3) makine okunabilir alan 2 satır 44 karakterlik TD3 standardındadır.",
    points: 10
  },
  {
    id: 8,
    examKey: "exam-aze-nap-9797",
    question: "365 nm UV mor ötesi ışık altında biyoveri sayfasında hangi floresan renk reaksiyonları görülür?",
    options: ["Beyaz/Mavi ve Sarı/Yeşil görünmez floresan ışıma", "Sadece parlak kırmızı", "Yalnızca mavi genel parlama", "Hiçbir reaksiyon vermez"],
    correctAnswer: 0,
    explanation: "UV ışık altında donuk polikarbonat zemin üzerinde Beyaz/Mavi ve Sarı/Yeşil floresan desenler parlar.",
    points: 10
  },
  {
    id: 9,
    examKey: "exam-aze-nap-9797",
    question: "EdisonTD veritabanında bu belgenin resmi belge kodu (Document Code) nedir?",
    options: ["558.NAP.006.S.0", "503.IDC.009.S.0", "503.NAP.013.S.0", "701.IDC.001.S.0"],
    correctAnswer: 0,
    explanation: "Belgenin resmi EdisonTD kodu 558.NAP.006.S.0 olarak kayıtlıdır.",
    points: 10
  },
  {
    id: 10,
    examKey: "exam-aze-nap-9797",
    question: "Ön kapak içinde (Front endpaper) yer alan optik güvenlik unsuru nedir?",
    options: ["Gizli görüntü (Latent image)", "Şeffaf pencere", "Dikiş düğümü", "Barkod"],
    correctAnswer: 0,
    explanation: "Ön kapak içine eğik açılı ışık altında bakıldığında beliren gizli görüntü (latent image) unsuru yer alır.",
    points: 10
  }
];
fs.writeFileSync(path.join(buildCezaDir, 'questions.json'), JSON.stringify(cezaQuestions, null, 2), 'utf8');

// -------------------------------------------------------------
// 3. Sahtecilik Referans Belge Paketi (.refpkg) JSON Dosyaları
// -------------------------------------------------------------
const refRegions = [
  {
    regionType: 0,
    regionTypeName: "Photo",
    customRegionName: "Biyometrik Hamili Fotoğrafı (Lazer Kazıma Gri Tonlamalı Baskı)",
    x: 130,
    y: 360,
    width: 520,
    height: 710
  },
  {
    regionType: 1,
    regionTypeName: "PassportNumber",
    customRegionName: "Pasaport Numarası (Sağ Üst ve Lazer Delikli Güvenlik)",
    x: 1360,
    y: 130,
    width: 570,
    height: 120
  },
  {
    regionType: 2,
    regionTypeName: "BirthDate",
    customRegionName: "Doğum Tarihi Alanı (Date of Birth)",
    x: 710,
    y: 640,
    width: 500,
    height: 80
  },
  {
    regionType: 3,
    regionTypeName: "ExpiryDate",
    customRegionName: "Son Geçerlilik Tarihi (10.07.2034 - 10 Yıl)",
    x: 710,
    y: 980,
    width: 500,
    height: 80
  },
  {
    regionType: 4,
    regionTypeName: "SewingThread",
    customRegionName: "Tek Renkli Beyaz Cilt Dikiş İpliği ve Polikarbonat Menteşe",
    x: 10,
    y: 20,
    width: 80,
    height: 1450
  },
  {
    regionType: 5,
    regionTypeName: "MrzLine",
    customRegionName: "ICAO 9303 TD3 2-Satırlı Makine Okunabilir Alan (MRZ Bandı)",
    x: 70,
    y: 1180,
    width: 1940,
    height: 270
  },
  {
    regionType: 7,
    regionTypeName: "Custom",
    customRegionName: "Optik Değişken Mürekkep (O.V.I. - Değişken Renk Efekti)",
    x: 1460,
    y: 580,
    width: 460,
    height: 340
  },
  {
    regionType: 7,
    regionTypeName: "Custom",
    customRegionName: "Şeffaf OVD Difraktif Fotoğraf Güvenlik Cihazı",
    x: 470,
    y: 370,
    width: 460,
    height: 440
  },
  {
    regionType: 7,
    regionTypeName: "Custom",
    customRegionName: "Çok Tonlu Vize Sayfaları Filigranı (Sayfa 3-50)",
    x: 700,
    y: 250,
    width: 700,
    height: 600
  }
];

const nowIso = new Date().toISOString();
const refManifest = {
  packageFormat: "CEZAM-RefPackage-V1",
  id: 9797,
  country: "Azerbaycan",
  documentType: "Ulusal Biyometrik Pasaport",
  documentCode: "558.NAP.006.S.0",
  documentModel: "006 - Model 2024 (Güncellenmiş Biyoveri Sayfası / 11.07.2024)",
  description: "Azerbaycan Ulusal Biyometrik Pasaportu (Model 2024 - 50 Sayfa) [EdisonTD Ref: 558.NAP.006.S.0 - No: 9797] - 11.07.2024/10.07.2034 (10 Yıl). Koyu yeşil sentetik kapak, menteşeli güncellenmiş polikarbonat veri sayfası, tek renkli beyaz dikiş ipliği, lazer kazıma gri tonlamalı portre, şeffaf OVD elemanı, O.V.I., konumlandırılmış filigran ve çok renkli UV floresan korumalı adli altın standart referans belge kaydı.",
  createdBy: "Naşit DAYAN",
  createdBySicil: "313258",
  createdGate: "ANTALYA GAZİPAŞA HAVA LİMANI",
  sharingScope: "GateOnly",
  createdAt: nowIso,
  exportedAt: nowIso,
  visibleImage: "vis.jpg",
  uvImage: "uv.jpg",
  irImage: "ir.jpg",
  watermarkImage: "watermark.jpg",
  microPrintImage: "microprint.jpg",
  regions: refRegions
};

fs.writeFileSync(path.join(buildRefDir, 'manifest.json'), JSON.stringify(refManifest, null, 2), 'utf8');
fs.writeFileSync(path.join(buildRefDir, 'regions.json'), JSON.stringify(refRegions, null, 2), 'utf8');

// -------------------------------------------------------------
// 4. Arşivleri (.cezapkg ve .refpkg) Oluşturma
// -------------------------------------------------------------
console.log('[*] ZIP paketleri oluşturuluyor...');

const refPkgPath = path.join(desktopSahtecilikDir, 'CEZAM_RefPkg_Azerbaycan_Biyometrik_Pasaport_9797.refpkg');
const cezaPkgPath = path.join(desktopCezaDir, 'AZE-NAP-006-9797_v1.0.0.cezapkg');

// PowerShell ile sıkıştırma
const psRefCmd = `powershell -Command "Add-Type -AssemblyName System.IO.Compression.FileSystem; if(Test-Path '${refPkgPath}'){ Remove-Item '${refPkgPath}' -Force }; [System.IO.Compression.ZipFile]::CreateFromDirectory('${buildRefDir}', '${refPkgPath}')"`;
execSync(psRefCmd, { stdio: 'inherit' });
console.log('  ✓ .refpkg oluşturuldu: ' + refPkgPath);

const psCezaCmd = `powershell -Command "Add-Type -AssemblyName System.IO.Compression.FileSystem; if(Test-Path '${cezaPkgPath}'){ Remove-Item '${cezaPkgPath}' -Force }; [System.IO.Compression.ZipFile]::CreateFromDirectory('${buildCezaDir}', '${cezaPkgPath}')"`;
execSync(psCezaCmd, { stdio: 'inherit' });
console.log('  ✓ .cezapkg oluşturuldu: ' + cezaPkgPath);

// Paketleri diğer kütüphane konumlarına kopyala
fs.copyFileSync(refPkgPath, path.join(offlineRefDir, 'CEZAM_RefPkg_Azerbaycan_Biyometrik_Pasaport_9797.refpkg'));
fs.copyFileSync(refPkgPath, path.join(repoPackagesDir, 'CEZAM_RefPkg_Azerbaycan_Biyometrik_Pasaport_9797.refpkg'));

fs.copyFileSync(cezaPkgPath, path.join(repoPackagesDir, 'AZE-NAP-006-9797_v1.0.0.cezapkg'));
if (fs.existsSync(gzpcezaDir)) {
  fs.copyFileSync(cezaPkgPath, path.join(gzpcezaDir, 'AZE-NAP-006-9797_v1.0.0.cezapkg'));
  console.log('  ✓ GZPCEZA dizinine senkronize edildi.');
}

// -------------------------------------------------------------
// 5. SQL Betiği (insert_9797.sql)
// -------------------------------------------------------------
const sqlPath = path.join(repoDir, 'Scripts', 'insert_9797.sql');
let sql = `-- =========================================================================================
-- EdisonTD #9797 - Azerbaycan Ulusal Biyometrik Pasaportu (Model 2024) Veritabanı Kayıt Betiği
-- Veritabanı: PasaportDB (veya CEZA)
-- Oluşturulma Tarihi: ${new Date().toISOString()}
-- =========================================================================================

SET NOCOUNT ON;

-- 1. Referans Belge Kaydını Ekle / Güncelle
IF NOT EXISTS (SELECT 1 FROM ReferenceDocuments WHERE Id = 9797)
BEGIN
    SET IDENTITY_INSERT ReferenceDocuments ON;
    INSERT INTO ReferenceDocuments (
        Id, Country, DocumentType, Description,
        VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath,
        CreatedAt, CreatedBy, CreatedBySicil, CreatedGate, SharingScope
    )
    VALUES (
        9797,
        N'Azerbaycan',
        N'Ulusal Biyometrik Pasaport',
        N'${refManifest.description.replace(/'/g, "''")}',
        N'/Uploads/References/9797/vis.jpg',
        N'/Uploads/References/9797/uv.jpg',
        N'/Uploads/References/9797/ir.jpg',
        N'/Uploads/References/9797/watermark.jpg',
        N'/Uploads/References/9797/microprint.jpg',
        GETDATE(),
        N'Naşit DAYAN',
        N'313258',
        N'ANTALYA GAZİPAŞA HAVA LİMANI',
        N'GateOnly'
    );
    SET IDENTITY_INSERT ReferenceDocuments OFF;
    PRINT N'ReferenceDocuments: 9797 nolu Azerbaycan Pasaportu başarıyla eklendi.';
END
ELSE
BEGIN
    UPDATE ReferenceDocuments SET
        Country = N'Azerbaycan',
        DocumentType = N'Ulusal Biyometrik Pasaport',
        Description = N'${refManifest.description.replace(/'/g, "''")}',
        VisibleImagePath = N'/Uploads/References/9797/vis.jpg',
        UvImagePath = N'/Uploads/References/9797/uv.jpg',
        IrImagePath = N'/Uploads/References/9797/ir.jpg',
        WatermarkImagePath = N'/Uploads/References/9797/watermark.jpg',
        MicroPrintImagePath = N'/Uploads/References/9797/microprint.jpg',
        SharingScope = N'GateOnly'
    WHERE Id = 9797;
    PRINT N'ReferenceDocuments: 9797 nolu Azerbaycan Pasaportu güncellendi.';
END

-- 2. Adli İnceleme Bölgelerini (DocumentRegions) Yenile
DELETE FROM DocumentRegions WHERE ReferenceDocumentId = 9797;

`;

refRegions.forEach(r => {
  sql += `INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9797, ${r.regionType}, N'${r.customRegionName.replace(/'/g, "''")}', ${r.x}, ${r.y}, ${r.width}, ${r.height});\n`;
});

sql += `\nPRINT N'DocumentRegions: ${refRegions.length} adet adli güvenlik bölgesi başarıyla kaydedildi.';\n`;
fs.writeFileSync(sqlPath, sql, 'utf8');
console.log('  ✓ SQL betiği hazırlandı: ' + sqlPath);

console.log('=== [✓] EdisonTD #9797 Tüm Paketleme ve Entegrasyon İşlemleri Başarıyla Tamamlandı! ===');
