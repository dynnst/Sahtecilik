const fs = require('fs');
const path = require('path');
const { execSync } = require('child_process');

console.log('=== Belarus 6 Adet Belge Paketi Toplu Üretici Başlatıldı ===');

const userProfile = process.env.USERPROFILE || 'C:\\Users\\fb';
const repoDir = path.resolve(__dirname, '..');
const desktopSahtecilikDir = path.join(userProfile, 'Desktop', 'SAHTECİLİK PAKETLER');
const desktopCezaDir = path.join(userProfile, 'Desktop', 'CEZA EĞİTİM KLASÖRÜ');
const gzpcezaDir = path.join(userProfile, 'source', 'repos', 'GZPCEZA');
const offlineRefDir = path.join(repoDir, 'Sahtecilik', 'App_Data', 'OfflineReferenceImages');
const repoPackagesDir = path.join(repoDir, 'Scripts', 'packages');

[desktopSahtecilikDir, desktopCezaDir, offlineRefDir, repoPackagesDir].forEach(d => {
  if (!fs.existsSync(d)) fs.mkdirSync(d, { recursive: true });
});

const docsConfig = [
  // 1. 9271 - Belarus Ulusal Pasaportu (Model 2021)
  {
    id: 9271,
    country: 'Belarus',
    docType: 'Ulusal Biyometrik Pasaport',
    docTypeEn: 'National Passport (e-Passport)',
    docCode: '541.NAP.004.S.0',
    model: '004 - Model 2021',
    packageCode: 'BLR-NAP-004-9271',
    refPkgName: 'CEZAM_RefPkg_Belarus_Ulusal_Pasaport_9271.refpkg',
    cezaPkgName: 'BLR-NAP-004-9271_v1.0.0.cezapkg',
    coverDesc: 'Koyu Mavi (Dark Blue) sentetik kapak, altın varak baskılı Belarus Devlet Arması.',
    description: 'Belarus Ulusal Biyometrik Pasaportu (Model 2021 - 32 Sayfa) [EdisonTD: 541.NAP.004.S.0 - No: 9271]. Koyu mavi sentetik kapak, menteşeli biyoveri sayfası, üç renkli dikiş ipliği (Yeşil, Kırmızı, Beyaz), entegre renkli portre, optik değişken laminat (OVD), vize sayfalarında emniyet filigranı ve Yeşil/Kırmızı UV floresan korumalı adli referans belge kaydı.',
    spectralMap: {
      'vis.jpg': '03-personalisation.jpg',
      'uv.jpg': '08-uv_reaction_identity_page_card_front_.jpg',
      'ir.jpg': '04-binding.jpg',
      'watermark.jpg': '05-substrate_1.jpg',
      'microprint.jpg': '06-laminate.jpg'
    },
    regions: [
      { regionType: 0, regionTypeName: 'Photo', customRegionName: 'Entegre Renkli Biyometrik Portre ve OVD Laminat', x: 120, y: 350, width: 520, height: 710 },
      { regionType: 1, regionTypeName: 'PassportNumber', customRegionName: 'Pasaport Numarası (Sağ Üst Bölge)', x: 1350, y: 120, width: 580, height: 120 },
      { regionType: 2, regionTypeName: 'BirthDate', customRegionName: 'Doğum Tarihi (Date of Birth)', x: 700, y: 620, width: 500, height: 80 },
      { regionType: 3, regionTypeName: 'ExpiryDate', customRegionName: 'Son Geçerlilik Tarihi (Date of Expiry - 10 Yıl)', x: 700, y: 960, width: 500, height: 80 },
      { regionType: 4, regionTypeName: 'SewingThread', customRegionName: 'Üç Renkli Cilt Dikiş İpliği (Yeşil, Kırmızı, Beyaz) ve Menteşe', x: 10, y: 20, width: 80, height: 1400 },
      { regionType: 5, regionTypeName: 'MrzLine', customRegionName: 'ICAO 9303 TD3 2-Satırlı Makine Okunabilir Alan (MRZ Bandı)', x: 60, y: 1150, width: 1960, height: 260 },
      { regionType: 7, regionTypeName: 'Custom', customRegionName: 'Optik Değişken Laminat (OVD Diffractive Laminate)', x: 500, y: 350, width: 500, height: 450 },
      { regionType: 7, regionTypeName: 'Custom', customRegionName: 'Vize Sayfaları Emniyet Filigranı (Sayfa 1-32)', x: 700, y: 250, width: 700, height: 600 }
    ],
    questions: [
      { id: 1, question: "Belarus Model 2021 Ulusal Biyometrik Pasaportunun kapak rengi nedir?", options: ["Koyu Mavi (Dark blue)", "Koyu Kırmızı", "Koyu Yeşil", "Siyah"], correctAnswer: 0, explanation: "Belarus ulusal pasaport kapağı koyu mavi (dark blue) sentetik malzemeden üretilmiştir.", points: 10 },
      { id: 2, question: "Pasaport kitapçığı toplam kaç sayfadır?", options: ["32 Sayfa", "48 Sayfa", "50 Sayfa", "34 Sayfa"], correctAnswer: 0, explanation: "Belarus pasaport kitapçığı 32 sayfadan oluşmaktadır (vize sayfaları 4-32 arasındadır).", points: 10 },
      { id: 3, question: "Cilt dikişinde kullanılan iplik hangi renk kombinasyonuna sahiptir?", options: ["Üç renkli: Yeşil, Kırmızı, Beyaz", "Tek renk beyaz", "İki renkli kırmızı-yeşil", "Siyah dikiş ipi"], correctAnswer: 0, explanation: "Pasaport dikişi Yeşil, Kırmızı ve Beyaz olmak üzere 3 renkli iplikle yapılmıştır.", points: 10 },
      { id: 4, question: "Hamili fotoğrafı üzerindeki optik koruma elemanı nedir?", options: ["Optik Değişken Laminat / OVD Cihazı", "Klasik şeffaf bant", "Kabartma damga", "Gümüş varak"], correctAnswer: 0, explanation: "Fotoğraf üzerinde renk ve desen değiştiren OVD (optik değişken difraktif laminat) yer alır.", points: 10 },
      { id: 5, question: "365 nm UV ışık altında biyoveri sayfasında hangi floresan renk reaksiyonları görülür?", options: ["Yeşil ve Kırmızı", "Beyaz ve Sarı", "Yalnızca mavi", "UV reaksiyonu yoktur"], correctAnswer: 0, explanation: "UV ışık altında Yeşil ve Kırmızı görünmez floresan emniyet mürekkepleri ışıma yapar.", points: 10 },
      { id: 6, question: "Biyografik veri sayfasının pasaporta tutturulma yöntemi nedir?", options: ["Menteşe (Bound in with a hinge) ile dikişe bağlı", "Sıcak presle yapışık", "Metal zımba", "Plastik spiral"], correctAnswer: 0, explanation: "Biyoveri sayfası esnek menteşe şeridi (hinge) ile dikişe bağlanmıştır.", points: 10 },
      { id: 7, question: "Belgenin standart geçerlilik süresi kaç yıldır?", options: ["10 Yıl", "5 Yıl", "7 Yıl", "2 Yıl"], correctAnswer: 0, explanation: "Yetişkinler için tanzim edilen Model 2021 pasaportu 10 yıl geçerlidir.", points: 10 },
      { id: 8, question: "EdisonTD resmi belge kodu nedir?", options: ["541.NAP.004.S.0", "558.NAP.006.S.0", "503.NAP.013.S.0", "541.IDC.001.S.0"], correctAnswer: 0, explanation: "EdisonTD belge kodu 541.NAP.004.S.0 olarak kayıtlıdır (541: Belarus).", points: 10 },
      { id: 9, question: "Vize sayfalarında hangi tür substrat (taban) kullanılmıştır?", options: ["Filigranlı güvenlik kağıdı", "Polikarbonat", "Sentetik polimer", "Kuşe kağıt"], correctAnswer: 0, explanation: "Sayfa 1-32 arasında emniyet filigranı içeren özel pasaport kağıdı kullanılmıştır.", points: 10 },
      { id: 10, question: "MRZ alanı hangi ICAO standardındadır?", options: ["ICAO 9303 TD3 (2 Satır x 44 Karakter)", "ICAO 9303 TD1 (3 Satır x 30 Karakter)", "TD2 (2x36)", "1 Satırlı Barkod"], correctAnswer: 0, explanation: "ID-3 pasaportlarda makine okunabilir alan TD3 (2 satır 44 karakter) standardındadır.", points: 10 }
    ]
  },

  // 2. 9274 - Belarus Kimlik Kartı (Model 2021)
  {
    id: 9274,
    country: 'Belarus',
    docType: 'Kimlik Kartı',
    docTypeEn: 'Identity Card (e-ID)',
    docCode: '541.IDC.001.S.0',
    model: '001 - Model 2021',
    packageCode: 'BLR-IDC-001-9274',
    refPkgName: 'CEZAM_RefPkg_Belarus_Kimlik_Karti_9274.refpkg',
    cezaPkgName: 'BLR-IDC-001-9274_v1.0.0.cezapkg',
    coverDesc: 'ID-1 formatında polikarbonat biyometrik e-Kimlik Kartı.',
    description: 'Belarus Ulusal Biyometrik Kimlik Kartı (Model 2021 - ID-1 Format) [EdisonTD: 541.IDC.001.S.0 - No: 9274]. Polikarbonat katmanlı yapı, entegre temaslı/temassız çip, optik değişken güvenlik unsurları (OVD), lazer/renkli entegre portre, arka yüz 3-satırlı ICAO TD1 MRZ ve Yeşil/Kırmızı çift renkli UV floresan korumalı adli referans kart kaydı.',
    spectralMap: {
      'vis.jpg': '01-front.jpg',
      'uv.jpg': '07-uv_reaction_front.jpg',
      'ir.jpg': '02-back.jpg',
      'watermark.jpg': '08-uv_reaction_back.jpg',
      'microprint.jpg': '05-image_of_bearer_1_.jpg'
    },
    regions: [
      { regionType: 0, regionTypeName: 'Photo', customRegionName: 'Biyometrik Renkli Portre ve OVD Güvenlik Elemanı', x: 100, y: 250, width: 550, height: 750 },
      { regionType: 1, regionTypeName: 'PassportNumber', customRegionName: 'Kimlik Kartı Numarası (Belge No)', x: 1300, y: 150, width: 650, height: 150 },
      { regionType: 2, regionTypeName: 'BirthDate', customRegionName: 'Doğum Tarihi (Date of Birth)', x: 750, y: 550, width: 500, height: 90 },
      { regionType: 3, regionTypeName: 'ExpiryDate', customRegionName: 'Son Geçerlilik Tarihi (10 Yıl)', x: 750, y: 880, width: 500, height: 90 },
      { regionType: 5, regionTypeName: 'MrzLine', customRegionName: 'ICAO 9303 TD1 3-Satırlı MRZ Alanı (Arka Yüz)', x: 80, y: 1000, width: 1940, height: 280 },
      { regionType: 7, regionTypeName: 'Custom', customRegionName: 'Optik Değişken Güvenlik Unsuru ve Biyometrik Çip', x: 1350, y: 450, width: 600, height: 450 }
    ],
    questions: [
      { id: 1, question: "Belarus Kimlik Kartı hangi fiziksel ebat ve format standardındadır?", options: ["ICAO ID-1 (Kredi Kartı Ebadı - 53.98 x 85.6 mm)", "ICAO ID-3 Pasaport", "A6 Ebadı", "ID-2 Ebadı"], correctAnswer: 0, explanation: "Kimlik kartı standart kredi kartı ebadındaki ICAO ID-1 formatındadır.", points: 10 },
      { id: 2, question: "Kartın gövde malzemesi nedir?", options: ["Yüksek Güvenlikli Polikarbonat", "Kağıt Laminasyon", "PVC Plastik", "Metal alaşım"], correctAnswer: 0, explanation: "Kart yüksek güvenlikli çok katmanlı polikarbonat malzemeden üretilmiştir.", points: 10 },
      { id: 3, question: "Hamili fotoğrafı üzerindeki optik koruma elemanı nedir?", options: ["Optik Değişken Cihaz (OVD / Kinegram)", "Normal vernik", "Soğuk mühür", "Kabartma damga"], correctAnswer: 0, explanation: "Fotoğraf üzerinde optik değişken diffraktif OVD güvenlik elemanı yer alır.", points: 10 },
      { id: 4, question: "365 nm UV ışık altında kimlik kartında hangi renk floresan tepkileri görülür?", options: ["Yeşil ve Kırmızı", "Mavi ve Beyaz", "Sarı ve Mor", "Hiçbir parlama vermez"], correctAnswer: 0, explanation: "Kartın hem ön hem arka yüzünde Yeşil ve Kırmızı görünmez floresan emniyet desenleri parlar.", points: 10 },
      { id: 5, question: "Kartın arka yüzünde yer alan makine okunabilir alan (MRZ) hangi standarttadır?", options: ["ICAO 9303 TD1 (3 Satır x 30 Karakter)", "ICAO TD3 (2 Satır x 44 Karakter)", "Tek satırlı barkod", "QR Kod"], correctAnswer: 0, explanation: "ID-1 kimlik kartlarının arkasındaki MRZ bandı 3 satır 30 karakterlik TD1 formatındadır.", points: 10 },
      { id: 6, question: "Kartın geçerlilik süresi kaç yıldır?", options: ["10 Yıl", "5 Yıl", "Süresiz", "3 Yıl"], correctAnswer: 0, explanation: "Model 2021 kimlik kartının standart geçerlilik süresi 10 yıldır.", points: 10 },
      { id: 7, question: "EdisonTD resmi belge kodu nedir?", options: ["541.IDC.001.S.0", "541.NAP.004.S.0", "541.DIP.004.S.0", "503.IDC.009.S.0"], correctAnswer: 0, explanation: "Belge kodu 541.IDC.001.S.0 olarak kayıtlıdır.", points: 10 },
      { id: 8, question: "Kimlik kartı üzerinde elektronik veri depolama için ne yer alır?", options: ["Entegre Temassız/Temaslı Biyometrik Çip", "Manyetik şerit", "Optik disk", "Sadece barkod"], correctAnswer: 0, explanation: "Kart içinde biyometrik verileri barındıran entegre akıllı çip bulunur.", points: 10 },
      { id: 9, question: "Kartın köşeleri hangi yapıdadır?", options: ["Yuvarlak Köşeli (Round)", "Sivri Köşeli", "Kesik Köşeli", "Düz"], correctAnswer: 0, explanation: "Kart ICAO ID-1 standartlarına uygun olarak yuvarlak köşelidir.", points: 10 },
      { id: 10, question: "Kişiselleştirme yöntemi olarak ne kullanılmıştır?", options: ["Lazer/Dijital Entegre Baskı (Siyah ve Renkli)", "Elle yazılmış", "Daktilo", "Yapıştırma fotoğraf"], correctAnswer: 0, explanation: "Kart üzerindeki bilgiler ve portre polikarbonat gövdeye lazer ve dijital entegre yöntemle basılmıştır.", points: 10 }
    ]
  },

  // 3. 9273 - Belarus Diplomatik Pasaportu (Model 2021)
  {
    id: 9273,
    country: 'Belarus',
    docType: 'Diplomatik Pasaport',
    docTypeEn: 'Diplomatic Passport',
    docCode: '541.DIP.004.S.0',
    model: '004 - Model 2021',
    packageCode: 'BLR-DIP-004-9273',
    refPkgName: 'CEZAM_RefPkg_Belarus_Diplomatik_Pasaport_9273.refpkg',
    cezaPkgName: 'BLR-DIP-004-9273_v1.0.0.cezapkg',
    coverDesc: 'Koyu Yeşil (Dark Green) sentetik kapak, altın varak baskılı diplomatik ibare.',
    description: 'Belarus Diplomatik Biyometrik Pasaportu (Model 2021 - 32 Sayfa) [EdisonTD: 541.DIP.004.S.0 - No: 9273]. Koyu yeşil sentetik kapak, altın varak baskı, 5 yıl geçerlilik süresi, üç renkli dikiş ipliği (Yeşil, Kırmızı, Beyaz), menteşeli biyoveri sayfası, OVD korumalı renkli portre, vize filigranı ve Yeşil/Kırmızı UV floresan korumalı adli referans belge kaydı.',
    spectralMap: {
      'vis.jpg': '03-personalisation.jpg',
      'uv.jpg': '08-uv_reaction_identity_page_card_front_.jpg',
      'ir.jpg': '04-binding.jpg',
      'watermark.jpg': '05-watermark_1_.jpg',
      'microprint.jpg': '07-image_security_1_.jpg'
    },
    regions: [
      { regionType: 0, regionTypeName: 'Photo', customRegionName: 'Biyometrik Renkli Portre ve OVD Güvenlik Cihazı', x: 120, y: 350, width: 520, height: 710 },
      { regionType: 1, regionTypeName: 'PassportNumber', customRegionName: 'Diplomatik Pasaport Numarası (Sağ Üst)', x: 1350, y: 120, width: 580, height: 120 },
      { regionType: 2, regionTypeName: 'BirthDate', customRegionName: 'Doğum Tarihi Alanı (Date of Birth)', x: 700, y: 620, width: 500, height: 80 },
      { regionType: 3, regionTypeName: 'ExpiryDate', customRegionName: 'Son Geçerlilik Tarihi (5 Yıl Geçerlilik)', x: 700, y: 960, width: 500, height: 80 },
      { regionType: 4, regionTypeName: 'SewingThread', customRegionName: 'Üç Renkli Cilt Dikiş İpliği (Yeşil, Kırmızı, Beyaz) ve Menteşe', x: 10, y: 20, width: 80, height: 1400 },
      { regionType: 5, regionTypeName: 'MrzLine', customRegionName: 'ICAO 9303 TD3 2-Satırlı Makine Okunabilir Alan (MRZ Bandı)', x: 60, y: 1150, width: 1960, height: 260 },
      { regionType: 7, regionTypeName: 'Custom', customRegionName: 'Vize Sayfaları Emniyet Filigranı (Sayfa 1-32)', x: 700, y: 250, width: 700, height: 600 }
    ],
    questions: [
      { id: 1, question: "Belarus Diplomatik Pasaportunun ön kapak rengi nedir?", options: ["Koyu Yeşil (Dark green)", "Koyu Mavi", "Koyu Kırmızı", "Siyah"], correctAnswer: 0, explanation: "Belarus diplomatik pasaportunun kapağı koyu yeşil (dark green) renktedir.", points: 10 },
      { id: 2, question: "Belgenin standart geçerlilik süresi kaç yıldır?", options: ["5 Yıl", "10 Yıl", "3 Yıl", "Süresiz"], correctAnswer: 0, explanation: "Belarus diplomatik pasaportları standart olarak 5 yıl süreli tanzim edilmektedir.", points: 10 },
      { id: 3, question: "Pasaportun cilt dikiş ipliği hangi renklerden oluşur?", options: ["Üç renkli: Yeşil, Kırmızı, Beyaz", "Tek renk beyaz", "Mavi ve beyaz", "Sarı ve kırmızı"], correctAnswer: 0, explanation: "Dikiş ipliği Yeşil, Kırmızı ve Beyaz olmak üzere üç renklidir.", points: 10 },
      { id: 4, question: "Kitapçık toplam kaç sayfadan oluşmaktadır?", options: ["32 Sayfa", "50 Sayfa", "48 Sayfa", "64 Sayfa"], correctAnswer: 0, explanation: "Diplomatik pasaport kitapçığı toplam 32 sayfadır (vize sayfaları 2-32 arasındadır).", points: 10 },
      { id: 5, question: "Hamili fotoğrafı üzerindeki güvenlik unsuru nedir?", options: ["OVD (Optik Değişken Eleman)", "Holografik iplik", "Kabartma pul", "Vernik şerit"], correctAnswer: 0, explanation: "Fotoğraf üzerinde renk değiştiren difraktif OVD güvenlik elemanı yer alır.", points: 10 },
      { id: 6, question: "365 nm UV ışık altında kimlik sayfasında hangi floresan renkler parlar?", options: ["Yeşil ve Kırmızı", "Mavi ve Sarı", "Sadece Beyaz", "UV tepkisi vermez"], correctAnswer: 0, explanation: "UV ışık altında Yeşil ve Kırmızı görünmez floresan emniyet mürekkepleri parlar.", points: 10 },
      { id: 7, question: "EdisonTD resmi belge kodu nedir?", options: ["541.DIP.004.S.0", "541.NAP.004.S.0", "558.DIP.004.S.0", "541.ALP.003.S.0"], correctAnswer: 0, explanation: "Resmi belge kodu 541.DIP.004.S.0 olarak kayıtlıdır (DIP: Diplomatic Passport).", points: 10 },
      { id: 8, question: "Biyografik sayfa kitapçığa nasıl tutturulmuştur?", options: ["Menteşe (Bound in with a hinge) ile dikişe bağlı", "Doğrudan yapıştırılmış", "Zımbalanmış", "Perçinlenmiş"], correctAnswer: 0, explanation: "Biyoveri sayfası esnek menteşe (hinge) vasıtasıyla dikiş omurgasına bağlanmıştır.", points: 10 },
      { id: 9, question: "Belgede yer alan makine okunabilir alan (MRZ) hangi standarda uygundur?", options: ["ICAO 9303 TD3 (2 Satır x 44 Karakter)", "ICAO TD1 (3 Satır)", "Barkod 128", "QR Kod"], correctAnswer: 0, explanation: "ID-3 pasaport veri sayfalarında 2 satır 44 karakterlik TD3 standardı kullanılır.", points: 10 },
      { id: 10, question: "Vize sayfalarında hangi sahtecilik önleyici eleman yer alır?", options: ["Kağıt hamuruna gömülü filigran", "Polimer pencere", "Metal şerit", "Soğuk mühür"], correctAnswer: 0, explanation: "Sayfa 1 ile 32 arasındaki kağıt hamurunda emniyet filigranı yer almaktadır.", points: 10 }
    ]
  },

  // 4. 9284 - Belarus Yabancılar Seyahat Belgesi (Alien Travel Document)
  {
    id: 9284,
    country: 'Belarus',
    docType: 'Yabancılar Seyahat Belgesi',
    docTypeEn: 'Alien Travel Document',
    docCode: '541.ALP.003.S.0',
    model: '003 - Model 2021',
    packageCode: 'BLR-ALP-003-9284',
    refPkgName: 'CEZAM_RefPkg_Belarus_Yabancilar_Seyahat_Belgesi_9284.refpkg',
    cezaPkgName: 'BLR-ALP-003-9284_v1.0.0.cezapkg',
    coverDesc: 'Koyu Yeşil (Dark Green) sentetik kapak, vatansız / yabancılar seyahat belgesi.',
    description: 'Belarus Yabancılar Seyahat Belgesi (Alien Travel Document - Model 2021) [EdisonTD: 541.ALP.003.S.0 - No: 9284]. Koyu yeşil sentetik kapak, 32 sayfalık kitapçık, üç renkli dikiş ipliği (Yeşil, Kırmızı, Beyaz), menteşeli biyoveri sayfası, OVD elemanı, kağıt filigranı ve Yeşil/Kırmızı UV floresan korumalı adli referans belge kaydı.',
    spectralMap: {
      'vis.jpg': '03-personalisation.jpg',
      'uv.jpg': '08-uv_reaction_identity_page_card_front_.jpg',
      'ir.jpg': '04-binding.jpg',
      'watermark.jpg': '05-watermark_1_.jpg',
      'microprint.jpg': '07-image_security_1_.jpg'
    },
    regions: [
      { regionType: 0, regionTypeName: 'Photo', customRegionName: 'Biyometrik Renkli Portre ve OVD Güvenlik Elemanı', x: 120, y: 350, width: 520, height: 710 },
      { regionType: 1, regionTypeName: 'PassportNumber', customRegionName: 'Belge Numarası (Sağ Üst Bölge)', x: 1350, y: 120, width: 580, height: 120 },
      { regionType: 2, regionTypeName: 'BirthDate', customRegionName: 'Doğum Tarihi (Date of Birth)', x: 700, y: 620, width: 500, height: 80 },
      { regionType: 3, regionTypeName: 'ExpiryDate', customRegionName: 'Son Geçerlilik Tarihi (Date of Expiry)', x: 700, y: 960, width: 500, height: 80 },
      { regionType: 4, regionTypeName: 'SewingThread', customRegionName: 'Üç Renkli Dikiş İpliği (Yeşil, Kırmızı, Beyaz) ve Menteşe', x: 10, y: 20, width: 80, height: 1400 },
      { regionType: 5, regionTypeName: 'MrzLine', customRegionName: 'ICAO 9303 TD3 2-Satırlı MRZ Bandı', x: 60, y: 1150, width: 1960, height: 260 },
      { regionType: 7, regionTypeName: 'Custom', customRegionName: 'Sayfa 1-32 Emniyet Filigranı', x: 700, y: 250, width: 700, height: 600 }
    ],
    questions: [
      { id: 1, question: "Belarus Yabancılar Seyahat Belgesi (Alien Travel Document) kimlere tanzim edilir?", options: ["Belarus'ta ikamet eden yabancılar ve vatansız kişilere", "Yalnızca diplomatlara", "Yalnızca Belarus vatandaşlarına", "Sadece turistlere"], correctAnswer: 0, explanation: "Alien travel document vatansız veya kendi ülkesinden pasaport temin edemeyen yabancılara verilir.", points: 10 },
      { id: 2, question: "Belgenin kapak rengi nedir?", options: ["Koyu Yeşil (Dark green)", "Koyu Mavi", "Koyu Kırmızı", "Gri"], correctAnswer: 0, explanation: "Yabancılar seyahat belgesi koyu yeşil sentetik kapaklıdır.", points: 10 },
      { id: 3, question: "Cilt dikişinde kullanılan iplik hangi renklerdedir?", options: ["Üç renkli: Yeşil, Kırmızı, Beyaz", "Tek renk beyaz", "Sarı ve mavi", "Siyah"], correctAnswer: 0, explanation: "Dikiş ipliği Yeşil, Kırmızı ve Beyaz renk kombinasyonundadır.", points: 10 },
      { id: 4, question: "Belgenin toplam sayfa sayısı nedir?", options: ["32 Sayfa", "50 Sayfa", "48 Sayfa", "16 Sayfa"], correctAnswer: 0, explanation: "Kitapçık toplam 32 sayfadan oluşmaktadır.", points: 10 },
      { id: 5, question: "365 nm UV ışık altında kimlik sayfasında hangi floresan renk reaksiyonları görülür?", options: ["Yeşil ve Kırmızı", "Mavi ve Beyaz", "Sarı ve Mor", "Işıma vermez"], correctAnswer: 0, explanation: "UV ışık altında Yeşil ve Kırmızı görünmez floresan emniyet mürekkepleri ışıma yapar.", points: 10 },
      { id: 6, question: "Fotoğraf üzerinde yer alan optik koruma elemanı nedir?", options: ["OVD (Optik Değişken Difraktif Eleman)", "Plastik bant", "Kabartma mühür", "Vernik"], correctAnswer: 0, explanation: "Fotoğraf üzerinde optik değişken difraktif OVD güvenlik elemanı yer alır.", points: 10 },
      { id: 7, question: "EdisonTD resmi belge kodu nedir?", options: ["541.ALP.003.S.0", "541.NAP.004.S.0", "541.DIP.004.S.0", "541.TRD.002.S.0"], correctAnswer: 0, explanation: "Belge kodu 541.ALP.003.S.0 olarak kayıtlıdır (ALP: Alien's Passport).", points: 10 },
      { id: 8, question: "MRZ bandı hangi ICAO standardındadır?", options: ["ICAO 9303 TD3 (2 Satır x 44 Karakter)", "TD1 (3 Satır)", "TD2 (2x36)", "Barkod"], correctAnswer: 0, explanation: "Standart ID-3 pasaport veri sayfalarında TD3 formatı (2 satır 44 karakter) kullanılır.", points: 10 },
      { id: 9, question: "Biyoveri sayfasının kitapçığa tutturulma yöntemi nedir?", options: ["Esnek Menteşe (Hinge) ile dikişe bağlı", "Doğrudan yapışık", "Zımbalı", "Spiral"], correctAnswer: 0, explanation: "Biyoveri sayfası esnek menteşe (hinge) şeridi ile dikiş omurgasına bağlanmıştır.", points: 10 },
      { id: 10, question: "Sayfaların kağıt hamurunda hangi koruyucu unsur bulunur?", options: ["Emniyet Filigranı", "Metal tel", "Plastik şerit", "Barkod"], correctAnswer: 0, explanation: "Kağıt hamurunda ışığa tutulduğunda görünen emniyet filigranı yer alır.", points: 10 }
    ]
  },

  // 5. 5700 - Belarus Vize Etiketi (Visa Label)
  {
    id: 5700,
    country: 'Belarus',
    docType: 'Vize Etiketi',
    docTypeEn: 'Visa (Visa Label)',
    docCode: '541.VSA.001.S.0',
    model: '001 - Visa Label',
    packageCode: 'BLR-VSA-001-5700',
    refPkgName: 'CEZAM_RefPkg_Belarus_Vize_Etiketi_5700.refpkg',
    cezaPkgName: 'BLR-VSA-001-5700_v1.0.0.cezapkg',
    coverDesc: 'Yapışkanlı güvenlik kağıdına basılı Belarus Vize Etiketi.',
    description: 'Belarus Vize Etiketi (Visa Label - Model 001) [EdisonTD: 541.VSA.001.S.0 - No: 5700]. Pürüzsüz esnek güvenlik kağıdı, çok renkli zemin desenleri (Mavi/Yeşil/Turuncu), 3-renkli (Mavi, Kırmızı, Sarı) UV güvenlik lifleri, Turuncu UV floresan vize numarası, Sarı UV görünmez mürekkep ve ICAO MRZ bandı içeren adli referans vize kaydı.',
    spectralMap: {
      'vis.jpg': '01-front.jpg',
      'uv.jpg': '04-uv_reactions.jpg',
      'ir.jpg': '02-biographical_data.jpg',
      'watermark.jpg': '03-watermark.jpg',
      'microprint.jpg': '02-biographical_data.jpg'
    },
    regions: [
      { regionType: 1, regionTypeName: 'PassportNumber', customRegionName: 'Vize Numarası (Sağ Üst Bölge ve Turuncu UV Floresan)', x: 550, y: 80, width: 350, height: 70 },
      { regionType: 2, regionTypeName: 'BirthDate', customRegionName: 'Hamili Bilgileri Alanı (Ad, Soyad, Pasaport No)', x: 120, y: 240, width: 450, height: 60 },
      { regionType: 3, regionTypeName: 'ExpiryDate', customRegionName: 'Vize Geçerlilik Bitiş Tarihi (Until / Do)', x: 450, y: 150, width: 280, height: 60 },
      { regionType: 5, regionTypeName: 'MrzLine', customRegionName: 'ICAO 9303 Formatlı Makine Okunabilir Vize MRZ Bandı', x: 40, y: 600, width: 870, height: 130 },
      { regionType: 7, regionTypeName: 'Custom', customRegionName: 'Çok Renkli UV Emniyet Lifleri (Mavi, Kırmızı, Sarı)', x: 100, y: 100, width: 750, height: 450 },
      { regionType: 7, regionTypeName: 'Custom', customRegionName: 'Sarı UV Görünmez Floresan Güvenlik Mürekkebi', x: 150, y: 150, width: 600, height: 350 }
    ],
    questions: [
      { id: 1, question: "Belarus Vize Etiketinde kağıt hamurunda filigran var mıdır?", options: ["Hayır, filigran bulunmamaktadır (Watermark: No)", "Evet, iki tonlu filigran vardır", "Evet, reaktif filigran vardır", "Yalnızca sahte filigran vardır"], correctAnswer: 0, explanation: "EdisonTD kayıtlarına göre vize etiketinde filigran bulunmamaktadır.", points: 10 },
      { id: 2, question: "365 nm UV ışık altında vize kağıdında parlayan güvenlik lifleri hangi renklerdedir?", options: ["Üç renkli: Mavi, Kırmızı, Sarı", "Yalnızca mavi", "Sadece kırmızı ve yeşil", "Lif bulunmaz"], correctAnswer: 0, explanation: "Vize etiketinde Mavi, Kırmızı ve Sarı renklerde ışıma yapan floresan emniyet lifleri mevcuttur.", points: 10 },
      { id: 3, question: "UV ışık altında vize numarası hangi renkte floresan ışıma yapar?", options: ["Turuncu (Orange)", "Mavi", "Yeşil", "Beyaz"], correctAnswer: 0, explanation: "Vize numarası UV ışık altında parlak turuncu (orange) floresan ışıma verir.", points: 10 },
      { id: 4, question: "UV ışık altında vize zemininde parlayan görünmez mürekkep hangi renktedir?", options: ["Sarı (Yellow)", "Kırmızı", "Mavi", "Mor"], correctAnswer: 0, explanation: "Zemindeki görünmez floresan güvenlik mürekkebi sarı (yellow) renkte tepki verir.", points: 10 },
      { id: 5, question: "EdisonTD resmi belge kodu nedir?", options: ["541.VSA.001.S.0", "541.NAP.004.S.0", "541.IDC.001.S.0", "558.VSA.001.S.0"], correctAnswer: 0, explanation: "Vize resmi belge kodu 541.VSA.001.S.0 olarak kayıtlıdır (VSA: Visa).", points: 10 },
      { id: 6, question: "Vizenin fiziksel formatı nedir?", options: ["Yapışkanlı Vize Çıkartması (Visa sticker)", "Ayrı kart", "Kaşe mühür", "Elektronik kağıt"], correctAnswer: 0, explanation: "Belge pasaport vize sayfalarına yapıştırılan güvenlik etiketidir (sticker).", points: 10 },
      { id: 7, question: "Vize üzerindeki baskı renkleri arasında hangisi yer alır?", options: ["Siyah/Mavi, Yeşil, Açık Mavi, Turuncu", "Sadece siyah beyaz", "Yalnızca gri", "Sadece kırmızı"], correctAnswer: 0, explanation: "Vize zemininde siyah/mavi, yeşil, açık mavi ve turuncu güvenlik renkleri mevcuttur.", points: 10 },
      { id: 8, question: "Vizenin alt kısmında yer alan alan nedir?", options: ["Makine Okunabilir Alan (MRZ Bandı)", "Hologram şerit", "Barkod", "İmza kutusu"], correctAnswer: 0, explanation: "Vizenin alt kısmında standart ICAO formatlı makine okunabilir MRZ bandı bulunur.", points: 10 },
      { id: 9, question: "Vize etiketinin kağıt yapısı nasıldır?", options: ["Pürüzsüz ve esnek güvenlik kağıdı (Smooth flexible paper)", "Sert karton", "Polikarbonat", "Laminasyonlu PVC"], correctAnswer: 0, explanation: "Vize etiketi pürüzsüz ve esnek özel emniyet kağıdından imal edilmiştir.", points: 10 },
      { id: 10, question: "Adli incelemede sahte Belarus vizesi tespitinde en kritik UV unsuru nedir?", options: ["Üç renkli lifler ve turuncu parlayan vize numarası", "Kağıdın kalınlığı", "Fotoğrafın boyutu", "Yazı fontu"], correctAnswer: 0, explanation: "UV altındaki 3 renkli lifler (mavi/kırmızı/sarı) ve turuncu parlayan numara en belirleyici güvenlik unsurudur.", points: 10 }
    ]
  },

  // 6. 9280 - Belarus Seyahat Belgesi (Travel Document)
  {
    id: 9280,
    country: 'Belarus',
    docType: 'Seyahat Belgesi',
    docTypeEn: 'Travel Document',
    docCode: '541.TRD.002.S.0',
    model: '002 - Model 2021',
    packageCode: 'BLR-TRD-002-9280',
    refPkgName: 'CEZAM_RefPkg_Belarus_Seyahat_Belgesi_9280.refpkg',
    cezaPkgName: 'BLR-TRD-002-9280_v1.0.0.cezapkg',
    coverDesc: 'Koyu Kahverengi (Dark Brown) sentetik kapak, mülteci / seyahat belgesi.',
    description: 'Belarus Seyahat Belgesi (Travel Document - Model 2021) [EdisonTD: 541.TRD.002.S.0 - No: 9280]. Koyu kahverengi sentetik kapak, 32 sayfa, 5 yıl geçerlilik süresi, üç renkli dikiş ipliği (Yeşil, Kırmızı, Beyaz), menteşeli biyoveri sayfası, OVD difraktif eleman, vize filigranı ve Yeşil/Kırmızı UV floresan korumalı adli referans belge kaydı.',
    spectralMap: {
      'vis.jpg': '03-personalisation.jpg',
      'uv.jpg': '08-uv_reaction_identity_page_card_front_.jpg',
      'ir.jpg': '05-binding.jpg',
      'watermark.jpg': '06-watermark_1_.jpg',
      'microprint.jpg': '07-image_of_bearer_1_.jpg'
    },
    regions: [
      { regionType: 0, regionTypeName: 'Photo', customRegionName: 'Biyometrik Renkli Portre ve OVD Güvenlik Elemanı', x: 120, y: 350, width: 520, height: 710 },
      { regionType: 1, regionTypeName: 'PassportNumber', customRegionName: 'Seyahat Belgesi Numarası (Sağ Üst)', x: 1350, y: 120, width: 580, height: 120 },
      { regionType: 2, regionTypeName: 'BirthDate', customRegionName: 'Doğum Tarihi Alanı (Date of Birth)', x: 700, y: 620, width: 500, height: 80 },
      { regionType: 3, regionTypeName: 'ExpiryDate', customRegionName: 'Son Geçerlilik Tarihi (5 Yıl Geçerlilik)', x: 700, y: 960, width: 500, height: 80 },
      { regionType: 4, regionTypeName: 'SewingThread', customRegionName: 'Üç Renkli Dikiş İpliği (Yeşil, Kırmızı, Beyaz) ve Menteşe', x: 10, y: 20, width: 80, height: 1400 },
      { regionType: 5, regionTypeName: 'MrzLine', customRegionName: 'ICAO 9303 TD3 2-Satırlı Makine Okunabilir Alan (MRZ Bandı)', x: 60, y: 1150, width: 1960, height: 260 },
      { regionType: 7, regionTypeName: 'Custom', customRegionName: 'Sayfa 1-32 Emniyet Filigranı', x: 700, y: 250, width: 700, height: 600 }
    ],
    questions: [
      { id: 1, question: "Belarus Seyahat Belgesinin (Travel Document) ön kapak rengi nedir?", options: ["Koyu Kahverengi (Dark brown)", "Koyu Mavi", "Koyu Yeşil", "Bordo"], correctAnswer: 0, explanation: "Belarus seyahat belgesi koyu kahverengi (dark brown) sentetik kapaklıdır.", points: 10 },
      { id: 2, question: "Belgenin standart geçerlilik süresi kaç yıldır?", options: ["5 Yıl", "10 Yıl", "1 Yıl", "Süresiz"], correctAnswer: 0, explanation: "Model 2021 seyahat belgesi 5 yıl süreli tanzim edilmektedir.", points: 10 },
      { id: 3, question: "Cilt dikişinde kullanılan iplik hangi renk kombinasyonundadır?", options: ["Üç renkli: Yeşil, Kırmızı, Beyaz", "Tek renk beyaz", "İki renkli sarı-kırmızı", "Siyah"], correctAnswer: 0, explanation: "Dikiş ipliği Yeşil, Kırmızı ve Beyaz olmak üzere 3 renklidir.", points: 10 },
      { id: 4, question: "Kitapçık toplam kaç sayfadan oluşmaktadır?", options: ["32 Sayfa", "50 Sayfa", "48 Sayfa", "24 Sayfa"], correctAnswer: 0, explanation: "Belge kitapçığı toplam 32 sayfadır (vize sayfaları 3-32 arasındadır).", points: 10 },
      { id: 5, question: "Hamili fotoğrafı üzerindeki optik güvenlik elemanı nedir?", options: ["OVD (Optik Değişken Eleman)", "Plastik bant", "Kabartma pul", "Vernik şerit"], correctAnswer: 0, explanation: "Fotoğraf üzerinde renk ve desen değiştiren difraktif OVD güvenlik elemanı yer alır.", points: 10 },
      { id: 6, question: "365 nm UV ışık altında kimlik sayfasında hangi renk floresan ışıma görülür?", options: ["Yeşil ve Kırmızı", "Mavi ve Beyaz", "Sarı ve Mor", "UV reaksiyonu yoktur"], correctAnswer: 0, explanation: "UV ışık altında Yeşil ve Kırmızı görünmez floresan emniyet mürekkepleri ışıma yapar.", points: 10 },
      { id: 7, question: "EdisonTD resmi belge kodu nedir?", options: ["541.TRD.002.S.0", "541.NAP.004.S.0", "541.ALP.003.S.0", "541.DIP.004.S.0"], correctAnswer: 0, explanation: "Belge kodu 541.TRD.002.S.0 olarak kayıtlıdır (TRD: Travel Document).", points: 10 },
      { id: 8, question: "Biyoveri sayfasının kitapçığa tutturulma yöntemi nedir?", options: ["Esnek Menteşe (Hinge) ile dikişe bağlı", "Doğrudan yapıştırılmış", "Zımbalanmış", "Geçmeli"], correctAnswer: 0, explanation: "Biyoveri sayfası esnek menteşe (hinge) şeridi ile dikiş omurgasına bağlanmıştır.", points: 10 },
      { id: 9, question: "Belgede yer alan makine okunabilir alan (MRZ) hangi standarda uygundur?", options: ["ICAO 9303 TD3 (2 Satır x 44 Karakter)", "TD1 (3 Satır)", "TD2 (2x36)", "QR Kod"], correctAnswer: 0, explanation: "Standart seyahat belgesi veri sayfalarında TD3 (2 satır 44 karakter) MRZ formatı kullanılır.", points: 10 },
      { id: 10, question: "Vize sayfalarında hangi sahtecilik önleyici eleman yer alır?", options: ["Kağıt hamuruna gömülü filigran", "Polimer pencere", "Metal tel", "Soğuk mühür"], correctAnswer: 0, explanation: "Sayfaların kağıt hamurunda ışığa tutulduğunda görünen emniyet filigranı yer almaktadır.", points: 10 }
    ]
  }
];

function generateEgitimHtml(doc) {
  return `<!DOCTYPE html>
<html lang="tr">
<head>
  <meta charset="UTF-8">
  <title>Belarus ${doc.docType} (${doc.model}) - Güvenlik ve İnceleme Rehberi</title>
  <style>
    body { font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Arial, sans-serif; line-height: 1.6; color: #1e293b; background: #f8fafc; margin: 0; padding: 24px; }
    .container { max-width: 1080px; margin: 0 auto; background: #ffffff; border-radius: 12px; box-shadow: 0 4px 16px rgba(0,0,0,0.06); padding: 36px; }
    .header-badge { display: inline-block; background: #1e40af; color: #ffffff; padding: 4px 12px; border-radius: 20px; font-size: 13px; font-weight: 600; text-transform: uppercase; margin-bottom: 12px; }
    h1 { margin: 0 0 8px 0; color: #0f172a; font-size: 28px; font-weight: 700; }
    .subtitle { color: #64748b; font-size: 16px; margin-bottom: 24px; }
    .spec-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(220px, 1fr)); gap: 16px; margin-bottom: 32px; background: #f1f5f9; padding: 20px; border-radius: 8px; }
    .spec-item { font-size: 14px; }
    .spec-label { font-weight: 600; color: #475569; display: block; }
    .spec-val { color: #0f172a; font-weight: 500; font-size: 15px; }
    .section-title { font-size: 20px; font-weight: 700; color: #0f172a; border-left: 4px solid #1e40af; padding-left: 12px; margin: 32px 0 16px 0; }
    .card-comparison { display: grid; grid-template-columns: repeat(auto-fit, minmax(460px, 1fr)); gap: 24px; margin-bottom: 32px; }
    .card-box { border: 1px solid #e2e8f0; border-radius: 8px; overflow: hidden; background: #ffffff; }
    .card-box img { width: 100%; height: auto; display: block; }
    .card-box-desc { padding: 16px; font-size: 14px; color: #334155; }
    .card-box-desc strong { color: #0f172a; }
    .feature-list { list-style: none; padding: 0; margin: 0; }
    .feature-list li { margin-bottom: 12px; padding-left: 28px; position: relative; font-size: 14px; }
    .feature-list li::before { content: "✓"; position: absolute; left: 0; color: #1e40af; font-weight: bold; }
    .alert-box { background: #eff6ff; border: 1px solid #bfdbfe; border-radius: 8px; padding: 16px; margin: 24px 0; color: #1e40af; font-size: 14px; }
  </style>
</head>
<body>
<div class="container">
  <div class="header-badge">EdisonTD #${doc.id} • Resmi Adli İnceleme Rehberi</div>
  <h1>Belarus ${doc.docType} (${doc.model})</h1>
  <div class="subtitle">Republic of Belarus • ${doc.docTypeEn} • Belge Kodu: ${doc.docCode}</div>

  <div class="spec-grid">
    <div class="spec-item"><span class="spec-label">Ülke / Kod</span><span class="spec-val">Belarus (BLR)</span></div>
    <div class="spec-item"><span class="spec-label">Belge Türü</span><span class="spec-val">${doc.docType}</span></div>
    <div class="spec-item"><span class="spec-label">Model Serisi</span><span class="spec-val">${doc.model}</span></div>
    <div class="spec-item"><span class="spec-label">Resmi Belge Kodu</span><span class="spec-val">${doc.docCode}</span></div>
  </div>

  <div class="section-title">1. Belge Genel Özellikleri ve Kapak/Ön Yüz</div>
  <p>${doc.coverDesc}</p>

  <div class="section-title">2. Temel Güvenlik Unsurları ve Adli Kontrol Noktaları</div>
  <ul class="feature-list">
    <li><strong>Kişiselleştirme ve Güvenlik:</strong> Yüksek güvenlikli dijital ve lazer baskı, ICAO standartlarında MRZ bandı.</li>
    <li><strong>Optik Değişken Elemanlar (OVD):</strong> Bakış açısına göre renk ve kinegram deseni değiştiren diffraktif optik emniyet elemanı.</li>
    <li><strong>365 nm UV Floresan Reaksiyonu:</strong> UV ışık altında Yeşil ve Kırmızı (Green, Red) görünmez floresan güvenlik mürekkepleri ile parlama.</li>
    <li><strong>Adli Muayene:</strong> Dikiş iplik yapısı, filigran detayları ve mikrobaskı çizgileri orijinallik tespitinde esastır.</li>
  </ul>

  <div class="alert-box">
    <strong>Hudut Muayene Protokolü:</strong> İncelemede öncelikle kapak rengi/deseni, dikiş iplik bütünlüğü, OVD optik yansımaları ve 365 nm UV ışık altındaki Yeşil/Kırmızı floresan tepkileri kontrol edilmelidir.
  </div>
</div>
</body>
</html>`;
}

function processDocument(doc) {
  const docId = doc.id.toString();
  const srcTempDir = path.join(__dirname, 'temp_' + docId);
  const buildCezaDir = path.join(__dirname, 'build_' + docId + '_cezapkg');
  const buildRefDir = path.join(__dirname, 'build_' + docId + '_refpkg');
  const uploadsRefDir = path.join(repoDir, 'Sahtecilik', 'Uploads', 'References', docId);

  [buildCezaDir, buildRefDir, uploadsRefDir].forEach(d => {
    if (!fs.existsSync(d)) fs.mkdirSync(d, { recursive: true });
  });

  const cezaImagesDir = path.join(buildCezaDir, 'images');
  const refImagesDir = path.join(buildRefDir, 'images');
  if (!fs.existsSync(cezaImagesDir)) fs.mkdirSync(cezaImagesDir, { recursive: true });
  if (!fs.existsSync(refImagesDir)) fs.mkdirSync(refImagesDir, { recursive: true });

  console.log(`\n======================================================`);
  console.log(`[*] Paketler oluşturuluyor -> ${docId} : ${doc.country} - ${doc.docType}`);
  console.log(`======================================================`);

  // Orijinal Görselleri Kopyala
  const files = fs.readdirSync(srcTempDir).filter(f => f.endsWith('.jpg'));
  for (const f of files) {
    const src = path.join(srcTempDir, f);
    fs.copyFileSync(src, path.join(cezaImagesDir, f));
    fs.copyFileSync(src, path.join(refImagesDir, f));
    fs.copyFileSync(src, path.join(buildRefDir, f));
    fs.copyFileSync(src, path.join(uploadsRefDir, f));
  }

  // Spektral Görselleri Kopyala
  for (const [specName, origName] of Object.entries(doc.spectralMap)) {
    const src = path.join(srcTempDir, origName);
    if (fs.existsSync(src)) {
      fs.copyFileSync(src, path.join(buildRefDir, specName));
      fs.copyFileSync(src, path.join(refImagesDir, specName));
      fs.copyFileSync(src, path.join(uploadsRefDir, specName));
    }
  }

  // 1. egitim.html
  const egitimHtml = generateEgitimHtml(doc);
  fs.writeFileSync(path.join(cezaImagesDir, 'egitim.html'), egitimHtml, 'utf8');

  // 2. CEZAM Eğitim Paketi JSON Dosyaları
  const cezaManifest = {
    packageCode: doc.packageCode,
    packageTitle: `Belarus ${doc.docType} (${doc.model}) Belge İnceleme ve Güvenlik Eğitimi`,
    packageVersion: "1.0.0",
    language: "tr-TR",
    createdAt: new Date().toISOString(),
    source: "EdisonTD",
    sourceUrl: `https://www.edisontd.nl/document-details/${docId}`,
    documentCode: doc.docCode,
    countryName: doc.country,
    documentType: doc.docType,
    requiresInternet: false
  };
  fs.writeFileSync(path.join(buildCezaDir, 'manifest.json'), JSON.stringify(cezaManifest, null, 2), 'utf8');

  const cezaCourse = {
    sourceId: null,
    courseKey: `course-blr-${docId}`,
    courseTitle: `Belarus ${doc.docType} (${doc.model}) Güvenlik ve Belge İnceleme Eğitimi`,
    courseDescription: doc.description,
    categoryName: "Pasaport ve Seyahat Belgesi İnceleme Eğitimleri",
    isActive: true,
    coverFileName: "images/cover.jpg",
    resourceFileName: "images/egitim.html"
  };
  fs.writeFileSync(path.join(buildCezaDir, 'course.json'), JSON.stringify(cezaCourse, null, 2), 'utf8');

  const cezaExam = [
    {
      sourceId: null,
      examKey: `exam-blr-${docId}`,
      courseKey: `course-blr-${docId}`,
      title: `Belarus ${doc.docType} (${doc.model}) Uzmanlık Değerlendirme Sınavı`,
      description: `${doc.docCode} kodlu Belarus belgesinin teknik parametrelerini, dikiş/kart yapısını, OVD ve UV özelliklerini ölçen 10 soruluk değerlendirme sınavı.`,
      durationMinutes: 15,
      passingScore: 70,
      isActive: true
    }
  ];
  fs.writeFileSync(path.join(buildCezaDir, 'exam.json'), JSON.stringify(cezaExam, null, 2), 'utf8');

  const cezaContents = [
    {
      sourceId: null,
      contentKey: `content-blr-${docId}-guide-html`,
      courseKey: `course-blr-${docId}`,
      contentType: "HTML",
      contentTitle: `Belarus ${doc.docType} - Kapsamlı Belge Güvenlik Rehberi`,
      contentDescription: `${doc.docType} için detaylı adli güvenlik unsurları rehberi.`,
      fileName: "images/egitim.html",
      sortOrder: 1
    }
  ];

  files.forEach((f, idx) => {
    cezaContents.push({
      sourceId: null,
      contentKey: `content-blr-${docId}-img-${idx + 1}`,
      courseKey: `course-blr-${docId}`,
      contentType: "Image",
      contentTitle: `${idx + 1} - ${f}`,
      contentDescription: `Adli inceleme görseli: ${f}`,
      fileName: `images/${f}`,
      sortOrder: idx + 2
    });
  });
  fs.writeFileSync(path.join(buildCezaDir, 'contents.json'), JSON.stringify(cezaContents, null, 2), 'utf8');

  const questionsWithKeys = doc.questions.map(q => ({
    ...q,
    examKey: `exam-blr-${docId}`
  }));
  fs.writeFileSync(path.join(buildCezaDir, 'questions.json'), JSON.stringify(questionsWithKeys, null, 2), 'utf8');

  // 3. Sahtecilik Referans Belge Paketi (.refpkg) JSON Dosyaları
  const nowIso = new Date().toISOString();
  const refManifest = {
    packageFormat: "CEZAM-RefPackage-V1",
    id: doc.id,
    country: doc.country,
    documentType: doc.docType,
    documentCode: doc.docCode,
    documentModel: doc.model,
    description: doc.description,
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
    regions: doc.regions
  };
  fs.writeFileSync(path.join(buildRefDir, 'manifest.json'), JSON.stringify(refManifest, null, 2), 'utf8');
  fs.writeFileSync(path.join(buildRefDir, 'regions.json'), JSON.stringify(doc.regions, null, 2), 'utf8');

  // 4. Arşivleri (.cezapkg ve .refpkg) Oluşturma
  console.log('  [*] ZIP paketleri oluşturuluyor...');
  const refPkgPath = path.join(desktopSahtecilikDir, doc.refPkgName);
  const cezaPkgPath = path.join(desktopCezaDir, doc.cezaPkgName);

  const psRefCmd = `powershell -Command "Add-Type -AssemblyName System.IO.Compression.FileSystem; if(Test-Path '${refPkgPath}'){ Remove-Item '${refPkgPath}' -Force }; [System.IO.Compression.ZipFile]::CreateFromDirectory('${buildRefDir}', '${refPkgPath}')"`;
  execSync(psRefCmd, { stdio: 'inherit' });
  console.log('    ✓ .refpkg oluşturuldu: ' + refPkgPath);

  const psCezaCmd = `powershell -Command "Add-Type -AssemblyName System.IO.Compression.FileSystem; if(Test-Path '${cezaPkgPath}'){ Remove-Item '${cezaPkgPath}' -Force }; [System.IO.Compression.ZipFile]::CreateFromDirectory('${buildCezaDir}', '${cezaPkgPath}')"`;
  execSync(psCezaCmd, { stdio: 'inherit' });
  console.log('    ✓ .cezapkg oluşturuldu: ' + cezaPkgPath);

  // Kütüphane konumlarına kopyala
  fs.copyFileSync(refPkgPath, path.join(offlineRefDir, doc.refPkgName));
  fs.copyFileSync(refPkgPath, path.join(repoPackagesDir, doc.refPkgName));

  fs.copyFileSync(cezaPkgPath, path.join(repoPackagesDir, doc.cezaPkgName));
  if (fs.existsSync(gzpcezaDir)) {
    fs.copyFileSync(cezaPkgPath, path.join(gzpcezaDir, doc.cezaPkgName));
  }

  // 5. SQL Betiği
  const sqlPath = path.join(repoDir, 'Scripts', `insert_${docId}.sql`);
  let sql = `-- =========================================================================================
-- EdisonTD #${docId} - Belarus ${doc.docType} (${doc.model}) Veritabanı Kayıt Betiği
-- Veritabanı: PasaportDB (veya CEZA)
-- Oluşturulma Tarihi: ${new Date().toISOString()}
-- =========================================================================================

SET NOCOUNT ON;

-- 1. Referans Belge Kaydını Ekle / Güncelle
IF NOT EXISTS (SELECT 1 FROM ReferenceDocuments WHERE Id = ${doc.id})
BEGIN
    SET IDENTITY_INSERT ReferenceDocuments ON;
    INSERT INTO ReferenceDocuments (
        Id, Country, DocumentType, Description,
        VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath,
        CreatedAt, CreatedBy, CreatedBySicil, CreatedGate, SharingScope
    )
    VALUES (
        ${doc.id},
        N'${doc.country}',
        N'${doc.docType}',
        N'${doc.description.replace(/'/g, "''")}',
        N'/Uploads/References/${docId}/vis.jpg',
        N'/Uploads/References/${docId}/uv.jpg',
        N'/Uploads/References/${docId}/ir.jpg',
        N'/Uploads/References/${docId}/watermark.jpg',
        N'/Uploads/References/${docId}/microprint.jpg',
        GETDATE(),
        N'Naşit DAYAN',
        N'313258',
        N'ANTALYA GAZİPAŞA HAVA LİMANI',
        N'GateOnly'
    );
    SET IDENTITY_INSERT ReferenceDocuments OFF;
    PRINT N'ReferenceDocuments: ${docId} nolu Belarus belgesi başarıyla eklendi.';
END
ELSE
BEGIN
    UPDATE ReferenceDocuments SET
        Country = N'${doc.country}',
        DocumentType = N'${doc.docType}',
        Description = N'${doc.description.replace(/'/g, "''")}',
        VisibleImagePath = N'/Uploads/References/${docId}/vis.jpg',
        UvImagePath = N'/Uploads/References/${docId}/uv.jpg',
        IrImagePath = N'/Uploads/References/${docId}/ir.jpg',
        WatermarkImagePath = N'/Uploads/References/${docId}/watermark.jpg',
        MicroPrintImagePath = N'/Uploads/References/${docId}/microprint.jpg',
        SharingScope = N'GateOnly'
    WHERE Id = ${doc.id};
    PRINT N'ReferenceDocuments: ${docId} nolu Belarus belgesi güncellendi.';
END

-- 2. Adli İnceleme Bölgelerini (DocumentRegions) Yenile
DELETE FROM DocumentRegions WHERE ReferenceDocumentId = ${doc.id};

`;

  doc.regions.forEach((reg) => {
    sql += `INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (${doc.id}, ${reg.regionType}, N'${reg.customRegionName.replace(/'/g, "''")}', ${reg.x}, ${reg.y}, ${reg.width}, ${reg.height});
`;
  });

  sql += `
PRINT N'DocumentRegions: ${docId} için ${doc.regions.length} adet adli güvenlik bölgesi tanımlandı.';
PRINT N'Tamamlandı.';
`;

  fs.writeFileSync(sqlPath, sql, 'utf8');
  console.log('    ✓ SQL betiği oluşturuldu: ' + sqlPath);

  // Geçici build dizinlerini temizle
  fs.rmSync(buildCezaDir, { recursive: true, force: true });
  fs.rmSync(buildRefDir, { recursive: true, force: true });
}

for (const doc of docsConfig) {
  try {
    processDocument(doc);
  } catch (err) {
    console.error(`Error processing doc ${doc.id}:`, err);
  }
}

console.log('\n=== BELARUS 6 ADET BELGE PAKETLEME VE DAĞITIM İŞLEMİ TAMAMLANDI ===');
