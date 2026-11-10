const fs = require('fs');
const path = require('path');
const { execSync } = require('child_process');

console.log('=== EdisonTD #9306 - Avusturya Kimlik Kartı Paket Oluşturucu Başlatıldı ===');

const userProfile = process.env.USERPROFILE || 'C:\\Users\\fb';
const repoDir = path.resolve(__dirname, '..');
const srcTempDir = path.join(__dirname, 'temp_9306');
const buildCezaDir = path.join(__dirname, 'build_9306_cezapkg');
const buildRefDir = path.join(__dirname, 'build_9306_refpkg');

// Hedef Dizinler
const desktopSahtecilikDir = path.join(userProfile, 'Desktop', 'SAHTECİLİK PAKETLER');
const desktopCezaDir = path.join(userProfile, 'Desktop', 'CEZA EĞİTİM KLASÖRÜ');
const gzpcezaDir = path.join(userProfile, 'source', 'repos', 'GZPCEZA');
const uploadsRefDir = path.join(repoDir, 'Sahtecilik', 'Uploads', 'References', '9306');
const offlineRefDir = path.join(repoDir, 'Sahtecilik', 'App_Data', 'OfflineReferenceImages');
const repoPackagesDir = path.join(repoDir, 'Scripts', 'packages');

[buildCezaDir, buildRefDir, desktopSahtecilikDir, desktopCezaDir, uploadsRefDir, offlineRefDir, repoPackagesDir].forEach(d => {
  if (!fs.existsSync(d)) fs.mkdirSync(d, { recursive: true });
});

const cezaImagesDir = path.join(buildCezaDir, 'images');
const refImagesDir = path.join(buildRefDir, 'images');
if (!fs.existsSync(cezaImagesDir)) fs.mkdirSync(cezaImagesDir, { recursive: true });
if (!fs.existsSync(refImagesDir)) fs.mkdirSync(refImagesDir, { recursive: true });

// Temel Görseller Haritası
const imgMap = {
  'front': '01-front.jpg',
  'back': '02-back.jpg',
  'personalisation': '03-personalisation.jpg',
  'validity': '04-validity_details_of_described_document.jpg',
  'substrate': '05-substrate_security_polymer_1_.jpg',
  'bearer': '06-image_of_bearer_1_.jpg',
  'uv_front': '07-uv_reaction_front.jpg',
  'uv_back': '08-uv_reaction_back.jpg',
  'cover': 'cover.jpg'
};

// Görselleri kopyala
for (const [key, fName] of Object.entries(imgMap)) {
  const src = path.join(srcTempDir, fName);
  if (fs.existsSync(src)) {
    fs.copyFileSync(src, path.join(cezaImagesDir, fName));
    fs.copyFileSync(src, path.join(refImagesDir, fName));
    fs.copyFileSync(src, path.join(buildRefDir, fName)); // refpkg kök dizinine de
    fs.copyFileSync(src, path.join(uploadsRefDir, fName));
  }
}

// Spektral Görseller (Sahtecilik standartları: vis, uv, ir, watermark, microprint)
const spectralMap = {
  'vis.jpg': '01-front.jpg',
  'uv.jpg': '07-uv_reaction_front.jpg',
  'ir.jpg': '02-back.jpg',
  'watermark.jpg': '05-substrate_security_polymer_1_.jpg',
  'microprint.jpg': '06-image_of_bearer_1_.jpg'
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
  <title>Avusturya Ulusal Kimlik Kartı (Model 2021) - Güvenlik ve İnceleme Rehberi</title>
  <style>
    body { font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Arial, sans-serif; line-height: 1.6; color: #1e293b; background: #f8fafc; margin: 0; padding: 24px; }
    .container { max-width: 1080px; margin: 0 auto; background: #ffffff; border-radius: 12px; box-shadow: 0 4px 16px rgba(0,0,0,0.06); padding: 36px; }
    .header-badge { display: inline-block; background: #dc2626; color: #ffffff; padding: 4px 12px; border-radius: 20px; font-size: 13px; font-weight: 600; text-transform: uppercase; margin-bottom: 12px; }
    h1 { margin: 0 0 8px 0; color: #0f172a; font-size: 28px; font-weight: 700; }
    .subtitle { color: #64748b; font-size: 16px; margin-bottom: 24px; }
    .spec-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(220px, 1fr)); gap: 16px; margin-bottom: 32px; background: #f1f5f9; padding: 20px; border-radius: 8px; }
    .spec-item { font-size: 14px; }
    .spec-label { font-weight: 600; color: #475569; display: block; }
    .spec-val { color: #0f172a; font-weight: 500; font-size: 15px; }
    .section-title { font-size: 20px; font-weight: 700; color: #0f172a; border-left: 4px solid #dc2626; padding-left: 12px; margin: 32px 0 16px 0; }
    .card-comparison { display: grid; grid-template-columns: repeat(auto-fit, minmax(460px, 1fr)); gap: 24px; margin-bottom: 32px; }
    .card-box { border: 1px solid #e2e8f0; border-radius: 8px; overflow: hidden; background: #ffffff; }
    .card-box img { width: 100%; height: auto; display: block; }
    .card-box-desc { padding: 16px; font-size: 14px; color: #334155; }
    .card-box-desc strong { color: #0f172a; }
    .feature-list { list-style: none; padding: 0; margin: 0; }
    .feature-list li { margin-bottom: 12px; padding-left: 28px; position: relative; font-size: 14px; }
    .feature-list li::before { content: "✓"; position: absolute; left: 0; color: #16a34a; font-weight: bold; }
    .alert-box { background: #eff6ff; border: 1px solid #bfdbfe; border-radius: 8px; padding: 16px; margin: 24px 0; color: #1e40af; font-size: 14px; }
  </style>
</head>
<body>
<div class="container">
  <div class="header-badge">EdisonTD #9306 • Resmi Adli İnceleme Rehberi</div>
  <h1>Avusturya Ulusal Kimlik Kartı (Model 2021)</h1>
  <div class="subtitle">Republik Österreich • Personalausweis (Identity Card) • Belge Kodu: 503.IDC.009.S.0</div>

  <div class="spec-grid">
    <div class="spec-item"><span class="spec-label">Ülke / Kod</span><span class="spec-val">Avusturya (AUT)</span></div>
    <div class="spec-item"><span class="spec-label">Model Serisi</span><span class="spec-val">009 - Model 2021</span></div>
    <div class="spec-item"><span class="spec-label">Format / Ebat</span><span class="spec-val">ICAO ID-1 (53.98 x 85.6 mm)</span></div>
    <div class="spec-item"><span class="spec-label">Substrat / Malzeme</span><span class="spec-val">Polikarbonat (Polycarbonate)</span></div>
    <div class="spec-item"><span class="spec-label">Dolaşıma Giriş</span><span class="spec-val">01 Ağustos 2021</span></div>
    <div class="spec-item"><span class="spec-label">Geçerlilik Süresi</span><span class="spec-val">10 Yıl (01.08.2031)</span></div>
    <div class="spec-item"><span class="spec-label">Baskı / Matbaa</span><span class="spec-val">A160 OSD (Devlet Basımevi)</span></div>
    <div class="spec-item"><span class="spec-label">Biyometrik Çip</span><span class="spec-val">Temassız RF Çip (ICAO 9303)</span></div>
  </div>

  <div class="section-title">1. Ön ve Arka Yüz Görünür Işık Analizi</div>
  <div class="card-comparison">
    <div class="card-box">
      <img src="01-front.jpg" alt="Avusturya Kimlik Ön Yüz">
      <div class="card-box-desc">
        <strong>Ön Yüz:</strong> Gökkuşağı ofset baskılı zemin, entegre gri tonlamalı lazer portre, sağ üstte AB bayraklı ülke amblemi, sol altta dokunsal kabartmalı desen ve sağ tarafta optik şeffaf güvenlik penceresi.
      </div>
    </div>
    <div class="card-box">
      <img src="02-back.jpg" alt="Avusturya Kimlik Arka Yüz">
      <div class="card-box-desc">
        <strong>Arka Yüz:</strong> ICAO 9303 TD1 3-satırlı optik okunabilir MRZ bandı, veren makam detayları, CAN numarası, temassız çip anten izi ve şeffaf pencere arka görünümü.
      </div>
    </div>
  </div>

  <div class="section-title">2. Temel Güvenlik Unsurları ve Sahtecilik Kontrol Noktaları</div>
  <ul class="feature-list">
    <li><strong>Şeffaf Güvenlik Penceresi (Clear Window):</strong> Polikarbonat kartın sağ tarafında yer alan ve her iki yönden ışık geçiren optik pencere. Tahrifat girişimlerinde matlaşır veya kaynak izi bırakır.</li>
    <li><strong>Entegre Lazer Fotoğraf & OVD Cihazı:</strong> Hamili fotoğrafı polikarbonat çekirdeğe lazerle işlenmiştir. Fotoğraf üzerinde optik değişken difraktif eleman (OVD) ve dokunsal kabartma çizgiler bulunur.</li>
    <li><strong>Lazer Perforasyon Pasaport/Kimlik Numarası:</strong> Belge numarası sağ üstte lazer yakma yöntemiyle uygulanmıştır.</li>
    <li><strong>ICAO 9303 TD1 MRZ Bandı:</strong> 3 satır 30 karakterlik standart MRZ formatı. Kontrol haneleri matematiksel algoritmayla doğrulanmalıdır.</li>
  </ul>

  <div class="section-title">3. 365 nm Mor Ötesi (UV) Floresan Işıma Analizi</div>
  <div class="card-comparison">
    <div class="card-box">
      <img src="07-uv_reaction_front.jpg" alt="UV Ön Yüz Tepkisi">
      <div class="card-box-desc">
        <strong>Ön Yüz UV Tepkisi:</strong> Donuk polikarbonat taban üzerinde parlayan yüksek çözünürlüklü çok renkli görünür ve görünmez floresan güvenlik desenleri.
      </div>
    </div>
    <div class="card-box">
      <img src="08-uv_reaction_back.jpg" alt="UV Arka Yüz Tepkisi">
      <div class="card-box-desc">
        <strong>Arka Yüz UV Tepkisi:</strong> Arka yüzeyde yer alan simetrik UV floresan armalar ve mikro grafik koruma unsurları.
      </div>
    </div>
  </div>

  <div class="alert-box">
    <strong>Adli İnceleme Notu:</strong> Orijinal polikarbonat kartlar yüksek ısı ve basınç altında tek parça (monolitik) halinde eritilerek birleştirilir. Sahte belgelerde katmanların tırnakla veya jiletle ayrıldığı (delaminasyon) ve mürekkep dağılması olduğu görülür.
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
  packageCode: "AUT-IDC-009-9306",
  packageTitle: "Avusturya Ulusal Kimlik Kartı (Model 2021) Belge İnceleme ve Güvenlik Eğitimi",
  packageVersion: "1.0.0",
  language: "tr-TR",
  createdAt: new Date().toISOString(),
  source: "EdisonTD",
  sourceUrl: "https://www.edisontd.nl/document-details/9306",
  documentCode: "503.IDC.009.S.0",
  countryName: "Avusturya",
  documentType: "Ulusal Kimlik Kartı (Identity Card - Personalausweis)",
  requiresInternet: false
};
fs.writeFileSync(path.join(buildCezaDir, 'manifest.json'), JSON.stringify(cezaManifest, null, 2), 'utf8');

// course.json
const cezaCourse = {
  sourceId: null,
  courseKey: "course-aut-idc-9306",
  courseTitle: "Avusturya Ulusal Kimlik Kartı (Model 2021) Güvenlik ve İnceleme Eğitimi",
  courseDescription: "01 Ağustos 2021 tarihinde dolaşıma giren 503.IDC.009.S.0 (Model 2021) serisi Avusturya ulusal kimlik kartının ID-1 polikarbonat gövdesi, şeffaf güvenlik penceresi, lazer kazıma gri tonlamalı portresi, OVD güvenlik cihazı, ICAO TD1 3-satırlı MRZ alanı ve UV floresan analizini içeren uzmanlık eğitimi.",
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
    examKey: "exam-aut-idc-9306",
    courseKey: "course-aut-idc-9306",
    title: "Avusturya Ulusal Kimlik Kartı (Model 2021) Değerlendirme Sınavı",
    description: "503.IDC.009.S.0 kodlu Avusturya Model 2021 kimlik kartının teknik özelliklerini, polikarbonat yapısını, şeffaf penceresini, OVD ve UV tepkilerini ölçen 10 soruluk değerlendirme sınavı.",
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
    contentKey: "content-aut-idc-html",
    courseKey: "course-aut-idc-9306",
    contentType: "HTML",
    contentTitle: "Avusturya Kimlik Kartı (Model 2021) - Kapsamlı Belge Güvenlik Rehberi",
    contentDescription: "Model 2021 serisi Avusturya ulusal kimlik kartının tüm güvenlik parametreleri ve adli kontrol standartları.",
    fileName: "images/egitim.html",
    sortOrder: 1
  },
  {
    sourceId: null,
    contentKey: "content-aut-idc-img-01",
    courseKey: "course-aut-idc-9306",
    contentType: "Image",
    contentTitle: "01 - Kart Ön Yüzü (Personalausweis, Gökkuşağı Ofset Baskı)",
    contentDescription: "ID-1 polikarbonat ön yüz, gri tonlamalı lazer portre ve optik desenler.",
    fileName: "images/01-front.jpg",
    sortOrder: 2
  },
  {
    sourceId: null,
    contentKey: "content-aut-idc-img-02",
    courseKey: "course-aut-idc-9306",
    contentType: "Image",
    contentTitle: "02 - Kart Arka Yüzü (ICAO TD1 3-Satırlı MRZ Bandı)",
    contentDescription: "3 satır 30 karakterlik makine okunabilir alan ve çip detayları.",
    fileName: "images/02-back.jpg",
    sortOrder: 3
  },
  {
    sourceId: null,
    contentKey: "content-aut-idc-img-03",
    courseKey: "course-aut-idc-9306",
    contentType: "Image",
    contentTitle: "03 - Kişiselleştirme Detayları (Lazer Kazıma)",
    contentDescription: "Kart yüzeyine siyah renkli lazer kazıma ile işlenmiş hamili verileri.",
    fileName: "images/03-personalisation.jpg",
    sortOrder: 4
  },
  {
    sourceId: null,
    contentKey: "content-aut-idc-img-04",
    courseKey: "course-aut-idc-9306",
    contentType: "Image",
    contentTitle: "04 - Tanzim ve Geçerlilik Tarihleri (10 Yıl)",
    contentDescription: "01.08.2021 tanzim ve 01.08.2031 son geçerlilik tarihi alanları.",
    fileName: "images/04-validity_details_of_described_document.jpg",
    sortOrder: 5
  },
  {
    sourceId: null,
    contentKey: "content-aut-idc-img-05",
    courseKey: "course-aut-idc-9306",
    contentType: "Image",
    contentTitle: "05 - Şeffaf Güvenlik Penceresi (Clear Transparent Window)",
    contentDescription: "Polikarbonat taban içerisinde yer alan optik şeffaf pencere yapısı.",
    fileName: "images/05-substrate_security_polymer_1_.jpg",
    sortOrder: 6
  },
  {
    sourceId: null,
    contentKey: "content-aut-idc-img-06",
    courseKey: "course-aut-idc-9306",
    contentType: "Image",
    contentTitle: "06 - Hamili Fotoğrafı ve OVD Güvenlik Katmanı",
    contentDescription: "Gri tonlamalı dijital baskı, OVD elemanı ve dokunsal rölyef kabartma.",
    fileName: "images/06-image_of_bearer_1_.jpg",
    sortOrder: 7
  },
  {
    sourceId: null,
    contentKey: "content-aut-idc-img-07",
    courseKey: "course-aut-idc-9306",
    contentType: "Image",
    contentTitle: "07 - Ön Yüz UV Mor Ötesi Floresan Işıması",
    contentDescription: "365 nm UV ışık altında parlayan çok renkli görünür ve görünmez floresan mürekkepler.",
    fileName: "images/07-uv_reaction_front.jpg",
    sortOrder: 8
  },
  {
    sourceId: null,
    contentKey: "content-aut-idc-img-08",
    courseKey: "course-aut-idc-9306",
    contentType: "Image",
    contentTitle: "08 - Arka Yüz UV Mor Ötesi Floresan Işıması",
    contentDescription: "Kart arka yüzündeki UV reaksiyonları ve floresan desenler.",
    fileName: "images/08-uv_reaction_back.jpg",
    sortOrder: 9
  }
];
fs.writeFileSync(path.join(buildCezaDir, 'contents.json'), JSON.stringify(cezaContents, null, 2), 'utf8');

// questions.json (10 Soruluk Sınav)
const cezaQuestions = [
  {
    id: 1,
    examKey: "exam-aut-idc-9306",
    question: "Avusturya Model 2021 Ulusal Kimlik Kartı hangi tarihte dolaşıma girmiştir?",
    options: ["01 Ağustos 2021", "01 Aralık 2023", "15 Ocak 2020", "01 Ocak 2022"],
    correctAnswer: 0,
    explanation: "Avusturya Model 2021 kimlik kartı resmi olarak 01 Ağustos 2021 tarihinde dolaşıma girmiştir.",
    points: 10
  },
  {
    id: 2,
    examKey: "exam-aut-idc-9306",
    question: "Belgenin fiziki formatı ve substrat (alt tabaka) malzemesi nedir?",
    options: ["ICAO ID-1 Polikarbonat", "ID-2 Kağıt Laminat", "ID-3 Sentetik Polimer", "ID-1 PVC Plastik"],
    correctAnswer: 0,
    explanation: "Belge standart ICAO ID-1 boyutlarında (53.98 x 85.6 mm) ve çok katmanlı polikarbonat malzemeden üretilmiştir.",
    points: 10
  },
  {
    id: 3,
    examKey: "exam-aut-idc-9306",
    question: "Avusturya ulusal kimlik kartının standart geçerlilik süresi kaç yıldır?",
    options: ["10 Yıl", "5 Yıl", "15 Yıl", "Süresiz"],
    correctAnswer: 0,
    explanation: "Yetişkinler için tanzim edilen Avusturya ulusal kimlik kartının geçerlilik süresi 10 yıldır.",
    points: 10
  },
  {
    id: 4,
    examKey: "exam-aut-idc-9306",
    question: "Polikarbonat gövdede yer alan ve kartın her iki yüzünden bakıldığında ışık geçiren en belirgin güvenlik unsuru nedir?",
    options: ["Şeffaf Güvenlik Penceresi (Clear Window)", "Çizgi Filigranı", "Metalik Güvenlik Şeridi", "Manyetik Bant"],
    correctAnswer: 0,
    explanation: "Kimlik kartında kağıt filigran yerine polikarbonat gövdeye entegre şeffaf güvenlik penceresi (clear window) bulunmaktadır.",
    points: 10
  },
  {
    id: 5,
    examKey: "exam-aut-idc-9306",
    question: "Hamili fotoğrafının (Image of bearer) karta uygulanma yöntemi ve renk tonu nedir?",
    options: ["Entegre lazer kazıma / Gri tonlamalı (Grayscale)", "Yapıştırma renkli fotoğraf", "Inkjet tam renkli baskı", "Termal transfer renkli"],
    correctAnswer: 0,
    explanation: "Fotoğraf polikarbonat karta lazer kazıma (laser engraving) ile entegre gri tonlamalı (grayscale) olarak işlenmiştir.",
    points: 10
  },
  {
    id: 6,
    examKey: "exam-aut-idc-9306",
    question: "Hamili fotoğrafı üzerinde yer alan ek adli güvenlik unsurları nelerdir?",
    options: ["OVD (Optik Değişken Cihaz) ve Dokunsal Kabartma (Relief)", "Sadece parlak laminat", "Dikiş ipliği", "Gizli barkod"],
    correctAnswer: 0,
    explanation: "Fotoğraf üzerinde optik değişken cihaz (OVD / difraktif eleman) ve dokunulduğunda hissedilen kabartma rölyef çizgiler yer alır.",
    points: 10
  },
  {
    id: 7,
    examKey: "exam-aut-idc-9306",
    question: "Kartın arka yüzünde yer alan makine okunabilir alan (MRZ) hangi formatta düzenlenmiştir?",
    options: ["ICAO 9303 TD1 (3 Satır x 30 Karakter)", "ICAO 9303 TD3 (2 Satır x 44 Karakter)", "ICAO 9303 TD2 (2 Satır x 36 Karakter)", "1 Satırlı Barkod"],
    correctAnswer: 0,
    explanation: "Standart kimlik kartlarında (ID-1) makine okunabilir alan 3 satırlı TD1 formatındadır.",
    points: 10
  },
  {
    id: 8,
    examKey: "exam-aut-idc-9306",
    question: "365 nm UV mor ötesi ışık altında kimlik kartının tepkisi nasıldır?",
    options: ["Hem ön hem arka yüzde çok renkli görünür ve görünmez floresan ışıma", "Yalnızca mavi renkte genel parlama", "Hiçbir floresan reaksiyon vermez (tamamen donuk)", "Sadece fotoğraf çevresinde sarı floresan"],
    correctAnswer: 0,
    explanation: "Belgenin her iki yüzünde çok renkli görünür ve görünmez floresan güvenlik mürekkepleri UV ışıkta parlak tepki verir.",
    points: 10
  },
  {
    id: 9,
    examKey: "exam-aut-idc-9306",
    question: "EdisonTD veritabanında bu belgenin resmi belge kodu (Document Code) nedir?",
    options: ["503.IDC.009.S.0", "503.NAP.013.S.0", "701.IDC.001.S.0", "AUT-PAS-2021"],
    correctAnswer: 0,
    explanation: "Belgenin resmi EdisonTD kodu 503.IDC.009.S.0 olarak kayıtlıdır.",
    points: 10
  },
  {
    id: 10,
    examKey: "exam-aut-idc-9306",
    question: "Hudut kapısında polikarbonat kimlik kartı incelenirken en yaygın sahtecilik emareleri nelerdir?",
    options: ["Katman ayrılması (delaminasyon), yapıştırıcı izleri ve kenar çapaklanmaları", "Kartın hafif olması", "Kartın manyetik alana tepki vermesi", "Zeminin çok parlak olması"],
    correctAnswer: 0,
    explanation: "Orijinal polikarbonat kartlar yüksek ısı/basınçla monolitik olarak kaynaşır; sahte kartlarda katman ayrılması ve yapıştırma hataları görülür.",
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
    x: 100,
    y: 290,
    width: 480,
    height: 650
  },
  {
    regionType: 1,
    regionTypeName: "PassportNumber",
    customRegionName: "Belge Numarası (Document Number / Lazer Perforasyon)",
    x: 1350,
    y: 100,
    width: 650,
    height: 130
  },
  {
    regionType: 2,
    regionTypeName: "BirthDate",
    customRegionName: "Doğum Tarihi Alanı (Geburtsdatum / Date of Birth)",
    x: 620,
    y: 560,
    width: 460,
    height: 90
  },
  {
    regionType: 3,
    regionTypeName: "ExpiryDate",
    customRegionName: "Son Geçerlilik Tarihi (Gültig bis / Expiry Date - 10 Yıl)",
    x: 620,
    y: 840,
    width: 480,
    height: 90
  },
  {
    regionType: 5,
    regionTypeName: "MrzLine",
    customRegionName: "ICAO 9303 TD1 3-Satırlı Makine Okunabilir Alan (MRZ Bandı)",
    x: 60,
    y: 920,
    width: 1980,
    height: 360
  },
  {
    regionType: 7,
    regionTypeName: "Custom",
    customRegionName: "Şeffaf Güvenlik Penceresi (Clear Transparent Window)",
    x: 1540,
    y: 430,
    width: 460,
    height: 480
  },
  {
    regionType: 7,
    regionTypeName: "Custom",
    customRegionName: "Difraktif OVD Elemanı ve Hayalet Görüntü (Ghost Image)",
    x: 420,
    y: 320,
    width: 350,
    height: 420
  },
  {
    regionType: 7,
    regionTypeName: "Custom",
    customRegionName: "Hamili İmzası Alanı (Lazer Kazıma İmza)",
    x: 620,
    y: 1020,
    width: 650,
    height: 180
  },
  {
    regionType: 7,
    regionTypeName: "Custom",
    customRegionName: "Dokunsal Rölyef Kabartma (Tactile Laser Embossed Relief)",
    x: 120,
    y: 960,
    width: 460,
    height: 260
  }
];

const nowIso = new Date().toISOString();
const refManifest = {
  packageFormat: "CEZAM-RefPackage-V1",
  id: 9306,
  country: "Avusturya",
  documentType: "Ulusal Kimlik Kartı",
  documentCode: "503.IDC.009.S.0",
  documentModel: "009 - Model 2021 (Dolaşım: 01.08.2021)",
  description: "Avusturya Ulusal Kimlik Kartı (Model 2021 - ID-1 Format) [EdisonTD Ref: 503.IDC.009.S.0 - No: 9306] - 01.08.2021/01.08.2031 (10 Yıl). Çok katmanlı polikarbonat gövde, optik şeffaf pencere, lazer kazıma gri tonlamalı portre, OVD elemanı, ICAO TD1 3-satırlı MRZ bandı ve çok renkli UV floresan korumalı adli altın standart referans belge kaydı.",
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

const refPkgPath = path.join(desktopSahtecilikDir, 'CEZAM_RefPkg_Avusturya_Kimlik_Karti_9306.refpkg');
const cezaPkgPath = path.join(desktopCezaDir, 'AUT-IDC-009-9306_v1.0.0.cezapkg');

// PowerShell ile sıkıştırma
const psRefCmd = `powershell -Command "Add-Type -AssemblyName System.IO.Compression.FileSystem; if(Test-Path '${refPkgPath}'){ Remove-Item '${refPkgPath}' -Force }; [System.IO.Compression.ZipFile]::CreateFromDirectory('${buildRefDir}', '${refPkgPath}')"`;
execSync(psRefCmd, { stdio: 'inherit' });
console.log('  ✓ .refpkg oluşturuldu: ' + refPkgPath);

const psCezaCmd = `powershell -Command "Add-Type -AssemblyName System.IO.Compression.FileSystem; if(Test-Path '${cezaPkgPath}'){ Remove-Item '${cezaPkgPath}' -Force }; [System.IO.Compression.ZipFile]::CreateFromDirectory('${buildCezaDir}', '${cezaPkgPath}')"`;
execSync(psCezaCmd, { stdio: 'inherit' });
console.log('  ✓ .cezapkg oluşturuldu: ' + cezaPkgPath);

// Paketleri diğer kütüphane konumlarına kopyala
fs.copyFileSync(refPkgPath, path.join(offlineRefDir, 'CEZAM_RefPkg_Avusturya_Kimlik_Karti_9306.refpkg'));
fs.copyFileSync(refPkgPath, path.join(repoPackagesDir, 'CEZAM_RefPkg_Avusturya_Kimlik_Karti_9306.refpkg'));

fs.copyFileSync(cezaPkgPath, path.join(repoPackagesDir, 'AUT-IDC-009-9306_v1.0.0.cezapkg'));
if (fs.existsSync(gzpcezaDir)) {
  fs.copyFileSync(cezaPkgPath, path.join(gzpcezaDir, 'AUT-IDC-009-9306_v1.0.0.cezapkg'));
  console.log('  ✓ GZPCEZA dizinine senkronize edildi.');
}

// -------------------------------------------------------------
// 5. SQL Betiği (insert_9306.sql)
// -------------------------------------------------------------
const sqlPath = path.join(repoDir, 'Scripts', 'insert_9306.sql');
let sql = `-- =========================================================================================
-- EdisonTD #9306 - Avusturya Ulusal Kimlik Kartı (Model 2021) Veritabanı Kayıt Betiği
-- Veritabanı: PasaportDB (veya CEZA)
-- Oluşturulma Tarihi: ${new Date().toISOString()}
-- =========================================================================================

SET NOCOUNT ON;

-- 1. Referans Belge Kaydını Ekle / Güncelle
IF NOT EXISTS (SELECT 1 FROM ReferenceDocuments WHERE Id = 9306)
BEGIN
    SET IDENTITY_INSERT ReferenceDocuments ON;
    INSERT INTO ReferenceDocuments (
        Id, Country, DocumentType, Description,
        VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath,
        CreatedAt, CreatedBy, CreatedBySicil, CreatedGate, SharingScope
    )
    VALUES (
        9306,
        N'Avusturya',
        N'Ulusal Kimlik Kartı',
        N'${refManifest.description.replace(/'/g, "''")}',
        N'/Uploads/References/9306/vis.jpg',
        N'/Uploads/References/9306/uv.jpg',
        N'/Uploads/References/9306/ir.jpg',
        N'/Uploads/References/9306/watermark.jpg',
        N'/Uploads/References/9306/microprint.jpg',
        GETDATE(),
        N'Naşit DAYAN',
        N'313258',
        N'ANTALYA GAZİPAŞA HAVA LİMANI',
        N'GateOnly'
    );
    SET IDENTITY_INSERT ReferenceDocuments OFF;
    PRINT N'ReferenceDocuments: 9306 nolu Avusturya Kimlik Kartı başarıyla eklendi.';
END
ELSE
BEGIN
    UPDATE ReferenceDocuments SET
        Country = N'Avusturya',
        DocumentType = N'Ulusal Kimlik Kartı',
        Description = N'${refManifest.description.replace(/'/g, "''")}',
        VisibleImagePath = N'/Uploads/References/9306/vis.jpg',
        UvImagePath = N'/Uploads/References/9306/uv.jpg',
        IrImagePath = N'/Uploads/References/9306/ir.jpg',
        WatermarkImagePath = N'/Uploads/References/9306/watermark.jpg',
        MicroPrintImagePath = N'/Uploads/References/9306/microprint.jpg',
        SharingScope = N'GateOnly'
    WHERE Id = 9306;
    PRINT N'ReferenceDocuments: 9306 nolu Avusturya Kimlik Kartı güncellendi.';
END

-- 2. Adli İnceleme Bölgelerini (DocumentRegions) Yenile
DELETE FROM DocumentRegions WHERE ReferenceDocumentId = 9306;

`;

refRegions.forEach(r => {
  sql += `INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9306, ${r.regionType}, N'${r.customRegionName.replace(/'/g, "''")}', ${r.x}, ${r.y}, ${r.width}, ${r.height});\n`;
});

sql += `\nPRINT N'DocumentRegions: ${refRegions.length} adet adli güvenlik bölgesi başarıyla kaydedildi.';\n`;
fs.writeFileSync(sqlPath, sql, 'utf8');
console.log('  ✓ SQL betiği hazırlandı: ' + sqlPath);

console.log('=== [✓] EdisonTD #9306 Tüm Paketleme ve Entegrasyon İşlemleri Başarıyla Tamamlandı! ===');
