const fs = require('fs');
const path = require('path');
const { execSync } = require('child_process');

console.log('=== EdisonTD #7488 - Azerbaycan Diplomatik Pasaportu Paket Oluşturucu Başlatıldı ===');

const userProfile = process.env.USERPROFILE || 'C:\\Users\\fb';
const repoDir = path.resolve(__dirname, '..');
const srcTempDir = path.join(__dirname, 'temp_7488');
const buildCezaDir = path.join(__dirname, 'build_7488_cezapkg');
const buildRefDir = path.join(__dirname, 'build_7488_refpkg');

// Hedef Dizinler
const desktopSahtecilikDir = path.join(userProfile, 'Desktop', 'SAHTECİLİK PAKETLER');
const desktopCezaDir = path.join(userProfile, 'Desktop', 'CEZA EĞİTİM KLASÖRÜ');
const gzpcezaDir = path.join(userProfile, 'source', 'repos', 'GZPCEZA');
const uploadsRefDir = path.join(repoDir, 'Sahtecilik', 'Uploads', 'References', '7488');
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
  '03-biographical_data.jpg',
  '04-binding.jpg',
  '05-watermark.jpg',
  '06-image_of_bearer.jpg',
  '07-uv_reaction_identity_page_card.jpg',
  '08-security_features.jpg',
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
  'vis.jpg': '03-biographical_data.jpg',
  'uv.jpg': '07-uv_reaction_identity_page_card.jpg',
  'ir.jpg': '04-binding.jpg',
  'watermark.jpg': '05-watermark.jpg',
  'microprint.jpg': '06-image_of_bearer.jpg'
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
  <title>Azerbaycan Diplomatik Pasaportu (Model 004 - E-Pasaport) - Güvenlik ve İnceleme Rehberi</title>
  <style>
    body { font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Arial, sans-serif; line-height: 1.6; color: #1e293b; background: #f8fafc; margin: 0; padding: 24px; }
    .container { max-width: 1080px; margin: 0 auto; background: #ffffff; border-radius: 12px; box-shadow: 0 4px 16px rgba(0,0,0,0.06); padding: 36px; }
    .header-badge { display: inline-block; background: #991b1b; color: #ffffff; padding: 4px 12px; border-radius: 20px; font-size: 13px; font-weight: 600; text-transform: uppercase; margin-bottom: 12px; }
    h1 { margin: 0 0 8px 0; color: #0f172a; font-size: 28px; font-weight: 700; }
    .subtitle { color: #64748b; font-size: 16px; margin-bottom: 24px; }
    .spec-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(220px, 1fr)); gap: 16px; margin-bottom: 32px; background: #f1f5f9; padding: 20px; border-radius: 8px; }
    .spec-item { font-size: 14px; }
    .spec-label { font-weight: 600; color: #475569; display: block; }
    .spec-val { color: #0f172a; font-weight: 500; font-size: 15px; }
    .section-title { font-size: 20px; font-weight: 700; color: #0f172a; border-left: 4px solid #991b1b; padding-left: 12px; margin: 32px 0 16px 0; }
    .card-comparison { display: grid; grid-template-columns: repeat(auto-fit, minmax(460px, 1fr)); gap: 24px; margin-bottom: 32px; }
    .card-box { border: 1px solid #e2e8f0; border-radius: 8px; overflow: hidden; background: #ffffff; }
    .card-box img { width: 100%; height: auto; display: block; }
    .card-box-desc { padding: 16px; font-size: 14px; color: #334155; }
    .card-box-desc strong { color: #0f172a; }
    .feature-list { list-style: none; padding: 0; margin: 0; }
    .feature-list li { margin-bottom: 12px; padding-left: 28px; position: relative; font-size: 14px; }
    .feature-list li::before { content: "✓"; position: absolute; left: 0; color: #991b1b; font-weight: bold; }
    .alert-box { background: #fef2f2; border: 1px solid #fecaca; border-radius: 8px; padding: 16px; margin: 24px 0; color: #991b1b; font-size: 14px; }
  </style>
</head>
<body>
<div class="container">
  <div class="header-badge">EdisonTD #7488 • Resmi Adli İnceleme Rehberi</div>
  <h1>Azerbaycan Diplomatik Pasaportu (Model 004 - E-Pasaport)</h1>
  <div class="subtitle">Azərbaycan Respublikası • Diplomatik Pasport • Belge Kodu: 558.DIP.004.S.0</div>

  <div class="spec-grid">
    <div class="spec-item"><span class="spec-label">Ülke / Kod</span><span class="spec-val">Azerbaycan (AZE)</span></div>
    <div class="spec-item"><span class="spec-label">Belge Türü</span><span class="spec-val">Diplomatik Pasaport (Diplomatic Passport)</span></div>
    <div class="spec-item"><span class="spec-label">Model Serisi</span><span class="spec-val">004 - E-passport</span></div>
    <div class="spec-item"><span class="spec-label">Format / Ebat</span><span class="spec-val">ICAO ID-3 (125 x 88 mm)</span></div>
    <div class="spec-item"><span class="spec-label">Sayfa Sayısı</span><span class="spec-val">50 Sayfa (Polikarbonat Kart + 3-49 Vize + 50 Barkod)</span></div>
    <div class="spec-item"><span class="spec-label">Kapak Rengi & Malzeme</span><span class="spec-val">Koyu Kırmızı (Dark Red) Sentetik / Deri Görünümlü</span></div>
    <div class="spec-item"><span class="spec-label">Kapak Baskı Rengi</span><span class="spec-val">Altın Varak (Gold Print)</span></div>
    <div class="spec-item"><span class="spec-label">Cilt & Dikiş İpliği</span><span class="spec-val">Tek Renk Beyaz İplik & Esnek Menteşe (Hinge)</span></div>
  </div>

  <div class="section-title">1. Kapak ve Biyografik Veri Sayfası Analizi</div>
  <div class="card-comparison">
    <div class="card-box">
      <img src="01-cover.jpg" alt="Azerbaycan Diplomatik Pasaport Kapağı">
      <div class="card-box-desc">
        <strong>Ön Kapak:</strong> Diplomatik statüyü belirten koyu kırmızı (dark red) sentetik deri görünümlü malzeme, altın varak baskılı Azerbaycan Devlet Arması, "AZƏRBAYCAN RESPUBLİKASI DİPLOMATİK PASPORT" ibaresi ve ICAO e-pasaport çip amblemi.
      </div>
    </div>
    <div class="card-box">
      <img src="03-biographical_data.jpg" alt="Polikarbonat Biyografik Sayfa">
      <div class="card-box-desc">
        <strong>Polikarbonat Biyoveri Sayfası (Front):</strong> Yüksek güvenlikli monolitik polikarbonat kart. Siyah lazer kazıma hamili portresi, parmakla hissedilen kabartma hatlar, sürekli çizgi desenleri, değişken emniyet desenleri ve 2 satırlı ICAO 9303 TD3 MRZ bandı.
      </div>
    </div>
  </div>

  <div class="section-title">2. Temel Güvenlik Unsurları ve Sahtecilik Kontrol Noktaları</div>
  <ul class="feature-list">
    <li><strong>Koyu Kırmızı Kapak ve Altın Baskı:</strong> Umuma mahsus pasaportlardan (koyu yeşil) diplomatik pasaportu ayıran en belirgin görsel özellik koyu kırmızı renkteki deri görünümlü sentetik kapaktır.</li>
    <li><strong>Menteşeli Polikarbonat Veri Sayfası:</strong> Biyografik sayfa pasaport gövdesine esnek bir menteşe (*bound in with a hinge*) vasıtasıyla dikişe bağlanmıştır. Katman ayrılmasına karşı dayanıklı tek parça yapıdır.</li>
    <li><strong>Tek Renkli Beyaz Dikiş İpliği:</strong> 50 sayfalık pasaport kitapçığı sağlam, homojen tek renkli beyaz iplik ile dikilmiştir.</li>
    <li><strong>Lazer Kazıma Fotoğraf ve Kabartma (Tactile Relief):</strong> Hamili portresi karta dijital lazer kazıma yöntemi ile siyah-beyaz olarak entegre edilmiştir. Yüzeyde parmak ucuyla hissedilebilen kabartma rölyef hatları ve sürekli çizgi desenleri mevcuttur.</li>
    <li><strong>Çift Tonlu Filigran (Sayfa 3-50):</strong> Vize sayfalarında ışığa tutulduğunda net olarak seçilebilen açık ve koyu tonlu (Two tone dark/light) konumlandırılmış emniyet filigranı yer almaktadır.</li>
    <li><strong>Sayfa 50 Güvenlik Barkodu:</strong> Pasaportun 50. sayfasında siyah renkli güvenlik barkodu yer almaktadır.</li>
  </ul>

  <div class="section-title">3. 365 nm Mor Ötesi (UV) Floresan Işıma Analizi</div>
  <div class="card-comparison">
    <div class="card-box">
      <img src="07-uv_reaction_identity_page_card.jpg" alt="UV Floresan Işıma">
      <div class="card-box-desc">
        <strong>Kimlik Sayfası UV Reaksiyonu:</strong> 365 nm UV dalga boyunda floresan reaksiyon gösteren görünmez güvenlik mürekkepleri. Beyaz/Mavi ve Sarı/Yeşil renklerde parlama yaparak gizli desenleri ortaya çıkarır.
      </div>
    </div>
    <div class="card-box">
      <img src="06-image_of_bearer.jpg" alt="Fotoğraf Lazer Gravür Detayı">
      <div class="card-box-desc">
        <strong>Lazer Kazıma Hamili Fotoğrafı Detayı:</strong> Yüksek çözünürlüklü sürekli çizgi deseni (continuous line pattern) ve parmakla hissedilebilen lazer gravür kabartması (tactile relief).
      </div>
    </div>
  </div>

  <div class="alert-box">
    <strong>Hudut Muayene Protokolü:</strong> Diplomatik pasaport incelemelerinde kapak rengi (koyu kırmızı), altın varak baskının kalitesi, polikarbonat menteşe bağlantısı, lazer kazıma portredeki kabartma (rölyef) ve 365 nm UV altındaki Beyaz/Mavi & Sarı/Yeşil çift renkli floresan ışıma öncelikli muayene noktalarıdır.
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
  packageCode: "AZE-DIP-004-7488",
  packageTitle: "Azerbaycan Diplomatik Biyometrik Pasaportu (Model 004) Belge İnceleme ve Güvenlik Eğitimi",
  packageVersion: "1.0.0",
  language: "tr-TR",
  createdAt: new Date().toISOString(),
  source: "EdisonTD",
  sourceUrl: "https://www.edisontd.nl/document-details/7488",
  documentCode: "558.DIP.004.S.0",
  countryName: "Azerbaycan",
  documentType: "Diplomatik Pasaport (Diplomatic Passport - e-Passport)",
  requiresInternet: false
};
fs.writeFileSync(path.join(buildCezaDir, 'manifest.json'), JSON.stringify(cezaManifest, null, 2), 'utf8');

// course.json
const cezaCourse = {
  sourceId: null,
  courseKey: "course-aze-dip-7488",
  courseTitle: "Azerbaycan Diplomatik Biyometrik Pasaportu (Model 004) Güvenlik ve Belge İnceleme Eğitimi",
  courseDescription: "558.DIP.004.S.0 resmi kodlu Azerbaycan Diplomatik Pasaportunun koyu kırmızı deri görünümlü kapağı, altın varak baskısı, 50 sayfalık kitapçık yapısı, menteşeli polikarbonat biyoveri sayfası, tek renkli beyaz dikiş ipliği, lazer kazıma kabartması (tactile relief), vize sayfalarındaki çift tonlu filigranı ve UV floresan analizini kapsayan adli uzmanlık eğitimi.",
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
    examKey: "exam-aze-dip-7488",
    courseKey: "course-aze-dip-7488",
    title: "Azerbaycan Diplomatik Pasaportu (Model 004) Uzmanlık Değerlendirme Sınavı",
    description: "558.DIP.004.S.0 kodlu Azerbaycan Diplomatik e-pasaportunun kapak özellikleri, polikarbonat menteşesi, tek renk dikiş ipliği, lazer rölyef fotoğrafı, çift tonlu filigranı ve UV floresan özelliklerini ölçen 10 soruluk değerlendirme sınavı.",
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
    contentKey: "content-aze-dip-guide-html",
    courseKey: "course-aze-dip-7488",
    contentType: "HTML",
    contentTitle: "Azerbaycan Diplomatik Pasaportu (Model 004) - Kapsamlı Belge Güvenlik Rehberi",
    contentDescription: "Diplomatik pasaportun tüm fiziksel, optik, kimyasal ve biyometrik güvenlik unsurları rehberi.",
    fileName: "images/egitim.html",
    sortOrder: 1
  },
  {
    sourceId: null,
    contentKey: "content-aze-dip-img-01",
    courseKey: "course-aze-dip-7488",
    contentType: "Image",
    contentTitle: "01 - Pasaport Kapağı (Koyu Kırmızı Sentetik/Deri Görünümlü, Altın Varak)",
    contentDescription: "Diplomatik statüyü gösteren koyu kırmızı kapak, altın varak Devlet Arması ve çip logosu.",
    fileName: "images/01-cover.jpg",
    sortOrder: 2
  },
  {
    sourceId: null,
    contentKey: "content-aze-dip-img-02",
    courseKey: "course-aze-dip-7488",
    contentType: "Image",
    contentTitle: "02 - Ön Kapak İçi (Front Endpaper)",
    contentDescription: "Ön kapak içine basılı güvenlik çizgileri ve zemin desenleri.",
    fileName: "images/02-front_endpaper.jpg",
    sortOrder: 3
  },
  {
    sourceId: null,
    contentKey: "content-aze-dip-img-03",
    courseKey: "course-aze-dip-7488",
    contentType: "Image",
    contentTitle: "03 - Polikarbonat Biyografik Veri Sayfası (Specimen)",
    contentDescription: "Lazer kazıma veriler, siyah-beyaz hamili fotoğrafı ve ICAO TD3 MRZ bandı.",
    fileName: "images/03-biographical_data.jpg",
    sortOrder: 4
  },
  {
    sourceId: null,
    contentKey: "content-aze-dip-img-04",
    courseKey: "course-aze-dip-7488",
    contentType: "Image",
    contentTitle: "04 - Ciltleme ve Dikiş İpliği (Beyaz Tek Renkli İplik & Menteşe)",
    contentDescription: "50 sayfalık kitapçığın tek renk beyaz iplik ile dikimi ve polikarbonat kart menteşe bağlantısı.",
    fileName: "images/04-binding.jpg",
    sortOrder: 5
  },
  {
    sourceId: null,
    contentKey: "content-aze-dip-img-05",
    courseKey: "course-aze-dip-7488",
    contentType: "Image",
    contentTitle: "05 - Çift Tonlu Emniyet Filigranı (Sayfa 3-50)",
    contentDescription: "3 ile 50. sayfalar arasındaki kağıt hamuruna gömülü iki tonlu (koyu/açık) filigran yapısı.",
    fileName: "images/05-watermark.jpg",
    sortOrder: 6
  },
  {
    sourceId: null,
    contentKey: "content-aze-dip-img-06",
    courseKey: "course-aze-dip-7488",
    contentType: "Image",
    contentTitle: "06 - Hamili Fotoğrafı (Lazer Kazıma Kabartma ve Sürekli Çizgi Deseni)",
    contentDescription: "Karta entegre siyah-beyaz lazer kazıma, dokunsal rölyef (tactile relief) ve continuous line pattern.",
    fileName: "images/06-image_of_bearer.jpg",
    sortOrder: 7
  },
  {
    sourceId: null,
    contentKey: "content-aze-dip-img-07",
    courseKey: "course-aze-dip-7488",
    contentType: "Image",
    contentTitle: "07 - 365 nm UV Mor Ötesi Floresan Reaksiyonu",
    contentDescription: "UV ışık altında parlayan Beyaz/Mavi ve Sarı/Yeşil görünmez floresan emniyet mürekkepleri.",
    fileName: "images/07-uv_reaction_identity_page_card.jpg",
    sortOrder: 8
  },
  {
    sourceId: null,
    contentKey: "content-aze-dip-img-08",
    courseKey: "course-aze-dip-7488",
    contentType: "Image",
    contentTitle: "08 - Sayfa 50 Güvenlik Barkodu",
    contentDescription: "Pasaport kitapçığının 50. sayfasında yer alan siyah güvenlik barkodu.",
    fileName: "images/08-security_features.jpg",
    sortOrder: 9
  }
];
fs.writeFileSync(path.join(buildCezaDir, 'contents.json'), JSON.stringify(cezaContents, null, 2), 'utf8');

// questions.json (10 Soruluk Sınav)
const cezaQuestions = [
  {
    id: 1,
    examKey: "exam-aze-dip-7488",
    question: "Azerbaycan Diplomatik Pasaportunun (Model 004) ön kapak rengi ve malzemesi nedir?",
    options: ["Koyu Kırmızı (Dark red) - Sentetik/Polimer (Deri görünümlü)", "Koyu Yeşil - Sentetik", "Koyu Mavi - Karton", "Siyah - Hakiki Deri"],
    correctAnswer: 0,
    explanation: "Azerbaycan Diplomatik Pasaport kapağı koyu kırmızı (dark red) sentetik/polimer malzemeden üretilmiş olup deri görünümündedir ve altın varak baskılıdır.",
    points: 10
  },
  {
    id: 2,
    examKey: "exam-aze-dip-7488",
    question: "Pasaport kitapçığı toplam kaç sayfadan oluşmaktadır ve vize sayfaları hangi aralıktadır?",
    options: ["50 Sayfa (Vize sayfaları 3 - 49)", "34 Sayfa (Vize sayfaları 4 - 32)", "48 Sayfa (Vize sayfaları 3 - 47)", "64 Sayfa (Vize sayfaları 5 - 60)"],
    correctAnswer: 0,
    explanation: "Azerbaycan Diplomatik Pasaportu toplam 50 sayfadan oluşmakta olup vize sayfaları 3 ile 49 arasındadır.",
    points: 10
  },
  {
    id: 3,
    examKey: "exam-aze-dip-7488",
    question: "Polikarbonat biyografik veri sayfasının pasaport gövdesine tutturulma yöntemi nedir?",
    options: ["Menteşe (Bound in with a hinge) ile dikişe bağlanmıştır", "Doğrudan sıcak presle yapıştırılmıştır", "Metal zımba ile tutturulmuştur", "Plastik spiral geçirilmiştir"],
    correctAnswer: 0,
    explanation: "Polikarbonat biyografik sayfa esnek bir menteşe (hinge) vasıtasıyla dikiş omurgasına bağlanmıştır.",
    points: 10
  },
  {
    id: 4,
    examKey: "exam-aze-dip-7488",
    question: "Pasaport cilt dikişinde kullanılan ipliğin özellikleri nedir?",
    options: ["Tek renkli beyaz dikiş ipliği (Single colour white thread)", "Üç renkli kırmızı-mavi-yeşil iplik", "Çift renkli kırmızı-beyaz iplik", "Sarı sentetik misina"],
    correctAnswer: 0,
    explanation: "Pasaport dikişinde tek renkli beyaz iplik (single colour white thread) kullanılmıştır.",
    points: 10
  },
  {
    id: 5,
    examKey: "exam-aze-dip-7488",
    question: "Hamili fotoğrafının karta uygulanma yöntemi ve güvenlik özellikleri nedir?",
    options: ["Polikarbonata entegre siyah-beyaz lazer kazıma, sürekli çizgi deseni ve dokunsal kabartma (tactile relief)", "Renkli yapıştırma fotoğraf ve soğuk damga", "Inkjet renkli baskı ve plastik laminasyon", "Termal transfer renkli fotoğraf"],
    correctAnswer: 0,
    explanation: "Hamili fotoğrafı polikarbonat katmana siyah-beyaz lazer kazıma ile entegre edilmiş olup continuous line pattern ve yüzeyde hissedilen rölyef (tactile relief) kabartmaya sahiptir.",
    points: 10
  },
  {
    id: 6,
    examKey: "exam-aze-dip-7488",
    question: "Sayfa 3 ile 50 arasındaki vize sayfalarında yer alan emniyet filigranının yapısı nasıldır?",
    options: ["İki tonlu (Koyu/Açık - Two tone watermark), konumlandırılmış filigran", "Yalnızca tek tonlu koyu filigran", "Kimyasal baskılı sahte filigran", "Filigran bulunmamaktadır"],
    correctAnswer: 0,
    explanation: "Pasaportun 3 ile 50. sayfaları arasında kağıt hamuruna gömülü iki tonlu (dark/light) konumlandırılmış emniyet filigranı yer alır.",
    points: 10
  },
  {
    id: 7,
    examKey: "exam-aze-dip-7488",
    question: "365 nm UV mor ötesi ışık altında biyoveri sayfasında hangi floresan renk reaksiyonları görülür?",
    options: ["Beyaz/Mavi ve Sarı/Yeşil görünmez floresan ışıma", "Sadece parlak kırmızı tek renk ışıma", "Yalnızca mavi optik parlatıcı parlaması", "Herhangi bir UV reaksiyonu vermez"],
    correctAnswer: 0,
    explanation: "UV ışık altında donuk polikarbonat zemin üzerinde Beyaz/Mavi ve Sarı/Yeşil görünmez floresan güvenlik mürekkepleri parlar.",
    points: 10
  },
  {
    id: 8,
    examKey: "exam-aze-dip-7488",
    question: "Pasaport kitapçığının 50. sayfasında hangi güvenlik unsuru yer almaktadır?",
    options: ["Siyah renkli güvenlik barkodu (Barcode)", "Optik değişken mürekkep (OVI)", "Hologram şerit", "Şeffaf difraktif pencere"],
    correctAnswer: 0,
    explanation: "EdisonTD kayıtlarına göre pasaportun 50. sayfasında siyah renkli güvenlik barkodu yer almaktadır.",
    points: 10
  },
  {
    id: 9,
    examKey: "exam-aze-dip-7488",
    question: "EdisonTD veritabanında bu diplomatik pasaportun resmi belge kodu (Document Code) nedir?",
    options: ["558.DIP.004.S.0", "558.NAP.006.S.0", "503.NAP.013.S.0", "503.IDC.009.S.0"],
    correctAnswer: 0,
    explanation: "Belgenin resmi EdisonTD kodu 558.DIP.004.S.0 olarak kayıtlıdır (558: Azerbaycan, DIP: Diplomatik Pasaport, 004: Model 004).",
    points: 10
  },
  {
    id: 10,
    examKey: "exam-aze-dip-7488",
    question: "Belgede yer alan makine okunabilir alan (MRZ) hangi standarttadır?",
    options: ["ICAO 9303 TD3 (2 Satır x 44 Karakter)", "ICAO 9303 TD1 (3 Satır x 30 Karakter)", "ICAO 9303 TD2 (2 Satır x 36 Karakter)", "1 Satırlı Barkod"],
    correctAnswer: 0,
    explanation: "Standart ID-3 pasaport veri sayfalarında makine okunabilir alan ICAO 9303 TD3 standardında (2 satır 44 karakter) yer alır.",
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
    customRegionName: "Biyometrik Hamili Fotoğrafı (Lazer Kazıma Siyah-Beyaz Baskı)",
    x: 130,
    y: 360,
    width: 520,
    height: 710
  },
  {
    regionType: 1,
    regionTypeName: "PassportNumber",
    customRegionName: "Pasaport Numarası (Sağ Üst Bölge)",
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
    customRegionName: "Son Geçerlilik Tarihi (Date of Expiry)",
    x: 710,
    y: 980,
    width: 500,
    height: 80
  },
  {
    regionType: 4,
    regionTypeName: "SewingThread",
    customRegionName: "Tek Renkli Beyaz Cilt Dikiş İpliği ve Polikarbonat Menteşe (Hinge)",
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
    customRegionName: "Lazer Kazıma Dokunsal Kabartma (Tactile Relief) ve Sürekli Çizgi Deseni",
    x: 130,
    y: 360,
    width: 520,
    height: 710
  },
  {
    regionType: 7,
    regionTypeName: "Custom",
    customRegionName: "Çift Tonlu Vize Sayfaları Emniyet Filigranı (Sayfa 3-50)",
    x: 700,
    y: 250,
    width: 700,
    height: 600
  },
  {
    regionType: 7,
    regionTypeName: "Custom",
    customRegionName: "Sayfa 50 Güvenlik Barkodu (Barcode)",
    x: 1300,
    y: 950,
    width: 600,
    height: 180
  }
];

const nowIso = new Date().toISOString();
const refManifest = {
  packageFormat: "CEZAM-RefPackage-V1",
  id: 7488,
  country: "Azerbaycan",
  documentType: "Diplomatik Pasaport",
  documentCode: "558.DIP.004.S.0",
  documentModel: "004 - E-passport",
  description: "Azerbaycan Diplomatik Biyometrik Pasaportu (Model 004 - 50 Sayfa) [EdisonTD: 558.DIP.004.S.0 - No: 7488]. Koyu kırmızı sentetik kapak, altın varak baskı, menteşeli polikarbonat veri sayfası, tek renk beyaz dikiş ipliği, lazer kazıma portre, kabartma (tactile relief), vize sayfalarında çift tonlu filigran (sayfa 3-50), sayfa 50 barkod ve çok renkli UV floresan korumalı adli referans belge kaydı.",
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

const refPkgPath = path.join(desktopSahtecilikDir, 'CEZAM_RefPkg_Azerbaycan_Diplomatik_Pasaport_7488.refpkg');
const cezaPkgPath = path.join(desktopCezaDir, 'AZE-DIP-004-7488_v1.0.0.cezapkg');

// PowerShell ile sıkıştırma
const psRefCmd = `powershell -Command "Add-Type -AssemblyName System.IO.Compression.FileSystem; if(Test-Path '${refPkgPath}'){ Remove-Item '${refPkgPath}' -Force }; [System.IO.Compression.ZipFile]::CreateFromDirectory('${buildRefDir}', '${refPkgPath}')"`;
execSync(psRefCmd, { stdio: 'inherit' });
console.log('  ✓ .refpkg oluşturuldu: ' + refPkgPath);

const psCezaCmd = `powershell -Command "Add-Type -AssemblyName System.IO.Compression.FileSystem; if(Test-Path '${cezaPkgPath}'){ Remove-Item '${cezaPkgPath}' -Force }; [System.IO.Compression.ZipFile]::CreateFromDirectory('${buildCezaDir}', '${cezaPkgPath}')"`;
execSync(psCezaCmd, { stdio: 'inherit' });
console.log('  ✓ .cezapkg oluşturuldu: ' + cezaPkgPath);

// Paketleri diğer kütüphane konumlarına kopyala
fs.copyFileSync(refPkgPath, path.join(offlineRefDir, 'CEZAM_RefPkg_Azerbaycan_Diplomatik_Pasaport_7488.refpkg'));
fs.copyFileSync(refPkgPath, path.join(repoPackagesDir, 'CEZAM_RefPkg_Azerbaycan_Diplomatik_Pasaport_7488.refpkg'));

fs.copyFileSync(cezaPkgPath, path.join(repoPackagesDir, 'AZE-DIP-004-7488_v1.0.0.cezapkg'));
if (fs.existsSync(gzpcezaDir)) {
  fs.copyFileSync(cezaPkgPath, path.join(gzpcezaDir, 'AZE-DIP-004-7488_v1.0.0.cezapkg'));
  console.log('  ✓ GZPCEZA dizinine senkronize edildi.');
}

// -------------------------------------------------------------
// 5. SQL Betiği (insert_7488.sql)
// -------------------------------------------------------------
const sqlPath = path.join(repoDir, 'Scripts', 'insert_7488.sql');
let sql = `-- =========================================================================================
-- EdisonTD #7488 - Azerbaycan Diplomatik Biyometrik Pasaportu (Model 004) Veritabanı Kayıt Betiği
-- Veritabanı: PasaportDB (veya CEZA)
-- Oluşturulma Tarihi: ${new Date().toISOString()}
-- =========================================================================================

SET NOCOUNT ON;

-- 1. Referans Belge Kaydını Ekle / Güncelle
IF NOT EXISTS (SELECT 1 FROM ReferenceDocuments WHERE Id = 7488)
BEGIN
    SET IDENTITY_INSERT ReferenceDocuments ON;
    INSERT INTO ReferenceDocuments (
        Id, Country, DocumentType, Description,
        VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath,
        CreatedAt, CreatedBy, CreatedBySicil, CreatedGate, SharingScope
    )
    VALUES (
        7488,
        N'Azerbaycan',
        N'Diplomatik Pasaport',
        N'${refManifest.description.replace(/'/g, "''")}',
        N'/Uploads/References/7488/vis.jpg',
        N'/Uploads/References/7488/uv.jpg',
        N'/Uploads/References/7488/ir.jpg',
        N'/Uploads/References/7488/watermark.jpg',
        N'/Uploads/References/7488/microprint.jpg',
        GETDATE(),
        N'Naşit DAYAN',
        N'313258',
        N'ANTALYA GAZİPAŞA HAVA LİMANI',
        N'GateOnly'
    );
    SET IDENTITY_INSERT ReferenceDocuments OFF;
    PRINT N'ReferenceDocuments: 7488 nolu Azerbaycan Diplomatik Pasaportu başarıyla eklendi.';
END
ELSE
BEGIN
    UPDATE ReferenceDocuments SET
        Country = N'Azerbaycan',
        DocumentType = N'Diplomatik Pasaport',
        Description = N'${refManifest.description.replace(/'/g, "''")}',
        VisibleImagePath = N'/Uploads/References/7488/vis.jpg',
        UvImagePath = N'/Uploads/References/7488/uv.jpg',
        IrImagePath = N'/Uploads/References/7488/ir.jpg',
        WatermarkImagePath = N'/Uploads/References/7488/watermark.jpg',
        MicroPrintImagePath = N'/Uploads/References/7488/microprint.jpg',
        SharingScope = N'GateOnly'
    WHERE Id = 7488;
    PRINT N'ReferenceDocuments: 7488 nolu Azerbaycan Diplomatik Pasaportu güncellendi.';
END

-- 2. Adli İnceleme Bölgelerini (DocumentRegions) Yenile
DELETE FROM DocumentRegions WHERE ReferenceDocumentId = 7488;

`;

refRegions.forEach((reg) => {
  sql += `INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (7488, ${reg.regionType}, N'${reg.customRegionName.replace(/'/g, "''")}', ${reg.x}, ${reg.y}, ${reg.width}, ${reg.height});
`;
});

sql += `
PRINT N'DocumentRegions: 7488 için ${refRegions.length} adet adli güvenlik bölgesi tanımlandı.';
PRINT N'Tamamlandı.';
`;

fs.writeFileSync(sqlPath, sql, 'utf8');
console.log('  ✓ SQL betiği oluşturuldu: ' + sqlPath);

console.log('=== EdisonTD #7488 Paketleme İşlemi Tamamlandı ===');
