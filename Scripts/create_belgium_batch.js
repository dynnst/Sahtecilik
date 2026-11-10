const fs = require('fs');
const path = require('path');
const { execSync } = require('child_process');

console.log('=== Belçika 15 Adet Belge Paketi Toplu Üretici Başlatıldı ===');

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
  // 1. 9328 - Belçika Ulusal Pasaportu (Model 2022, 66 Sayfa)
  {
    id: 9328,
    country: 'Belçika',
    docType: 'Ulusal Biyometrik Pasaport (66 Sayfa)',
    docCode: '504.NAP.026.S.0',
    model: '026 - Model 2022 (66 Sayfa)',
    packageCode: 'BEL-NAP-026-9328',
    refPkgName: 'CEZAM_RefPkg_Belcika_Ulusal_Pasaport_66s_9328.refpkg',
    cezaPkgName: 'BEL-NAP-026-9328_v1.0.0.cezapkg',
    description: 'Belçika Ulusal Biyometrik Pasaportu (Model 2022 - 66 Sayfa) [EdisonTD: 504.NAP.026.S.0 - No: 9328]. Bordo sentetik kapak, 66 sayfalık sık seyahat edenler için kitapçık, menteşeli polikarbonat biyoveri sayfası, OVD difraktif eleman, çizgi roman motifli güvenlik desenleri, sayfa 3-66 filigran ve UV floresan korumalı adli referans belge kaydı.',
    spectralMap: {
      'vis.jpg': '03-personalisation.jpg',
      'uv.jpg': '08-uv_reaction_identity_page_card_front_.jpg',
      'ir.jpg': '04-binding.jpg',
      'watermark.jpg': '05-watermark_1_.jpg',
      'microprint.jpg': '06-image_of_bearer_1_.jpg'
    },
    isCard: false,
    questions: [
      { id: 1, question: "Belçika Model 2022 (9328) pasaportunun toplam sayfa sayısı nedir?", options: ["66 Sayfa", "34 Sayfa", "48 Sayfa", "32 Sayfa"], correctAnswer: 0, explanation: "504.NAP.026.S.0 kodlu Belçika pasaportu sık seyahat edenler için 66 sayfalık versiyondur.", points: 10 },
      { id: 2, question: "Belgenin kapak rengi nedir?", options: ["Koyu Kırmızı (Dark red / Bordo)", "Koyu Mavi", "Koyu Yeşil", "Siyah"], correctAnswer: 0, explanation: "Belçika ulusal pasaport kapağı koyu kırmızı (bordo) sentetik malzemeden üretilmiştir.", points: 10 },
      { id: 3, question: "Biyoveri sayfasının materyali nedir?", options: ["Polikarbonat", "Laminasyonlu kağıt", "PVC Plastik", "Sentetik kumaş"], correctAnswer: 0, explanation: "Model 2022 Belçika pasaportunda kimlik sayfası polikarbonat malzemeden üretilmiştir.", points: 10 },
      { id: 4, question: "Biyoveri sayfasının kitapçığa tutturulma yöntemi nedir?", options: ["Menteşe (Bound in with a hinge) ile dikişe bağlı", "Doğrudan yapışık", "Zımbalı", "Spiral"], correctAnswer: 0, explanation: "Polikarbonat sayfa esnek bir kumaş menteşe (hinge) vasıtasıyla dikişe bağlanmıştır.", points: 10 },
      { id: 5, question: "Model 2022 Belçika pasaportlarının iç sayfalarında hangi ünlü kültürel tema işlenmiştir?", options: ["Belçika Çizgi Roman Kahramanları (Tententen, Şirinler, Lucky Luke vb.)", "Tarihi Kaleler", "Müzik Aletleri", "Spor Dalları"], correctAnswer: 0, explanation: "Model 2022 Belçika pasaportlarında Tenten, Şirinler ve Spirou gibi ünlü çizgi roman kahramanları yer alır.", points: 10 },
      { id: 6, question: "Sayfa 3 ile 66 arasında kağıt hamurunda ne yer alır?", options: ["Emniyet Filigranı", "Manyetik tel", "Polimer pencere", "Barkod"], correctAnswer: 0, explanation: "Vize sayfalarında ışığa tutulduğunda görünen emniyet filigranı yer almaktadır.", points: 10 },
      { id: 7, question: "Hamili fotoğrafı üzerindeki optik güvenlik elemanı nedir?", options: ["OVD (Optik Değişken Difraktif Eleman)", "Klasik vernik", "Soğuk mühür", "Kabartma pul"], correctAnswer: 0, explanation: "Fotoğraf üzerinde renk ve desen değiştiren OVD difraktif güvenlik elemanı yer alır.", points: 10 },
      { id: 8, question: "365 nm UV ışık altında kimlik sayfasında hangi floresan renk tepkisi görülür?", options: ["Sarı ve Yeşil floresan ışıma", "Sadece parlak kırmızı", "Mavi tek renk", "UV tepkisi yoktur"], correctAnswer: 0, explanation: "UV ışık altında görünmez floresan emniyet mürekkepleri desenler halinde parlar.", points: 10 },
      { id: 9, question: "EdisonTD resmi belge kodu nedir?", options: ["504.NAP.026.S.0", "504.NAP.025.S.0", "504.IDC.023.S.0", "504.DIP.009.S.0"], correctAnswer: 0, explanation: "66 sayfalık pasaportun resmi EdisonTD kodu 504.NAP.026.S.0'dır.", points: 10 },
      { id: 10, question: "MRZ bandı hangi ICAO standardındadır?", options: ["ICAO 9303 TD3 (2 Satır x 44 Karakter)", "TD1 (3 Satır)", "TD2 (2x36)", "1 Satırlı Barkod"], correctAnswer: 0, explanation: "ID-3 pasaportlarda makine okunabilir alan 2 satır 44 karakterlik TD3 standardındadır.", points: 10 }
    ]
  },

  // 2. 9310 - Belçika Ulusal Pasaportu (Model 2022, 34 Sayfa)
  {
    id: 9310,
    country: 'Belçika',
    docType: 'Ulusal Biyometrik Pasaport (34 Sayfa)',
    docCode: '504.NAP.025.S.0',
    model: '025 - Model 2022 (34 Sayfa)',
    packageCode: 'BEL-NAP-025-9310',
    refPkgName: 'CEZAM_RefPkg_Belcika_Ulusal_Pasaport_34s_9310.refpkg',
    cezaPkgName: 'BEL-NAP-025-9310_v1.0.0.cezapkg',
    description: 'Belçika Standart Ulusal Biyometrik Pasaportu (Model 2022 - 34 Sayfa) [EdisonTD: 504.NAP.025.S.0 - No: 9310]. Koyu kırmızı sentetik kapak, 34 sayfa, menteşeli polikarbonat biyoveri sayfası, OVD optik eleman, çizgi roman kültürel motifleri, vize filigranı ve çok renkli UV floresan korumalı adli referans belge kaydı.',
    spectralMap: {
      'vis.jpg': '03-personalisation.jpg',
      'uv.jpg': '08-uv_reaction_identity_page_card_front_.jpg',
      'ir.jpg': '04-binding.jpg',
      'watermark.jpg': '05-watermark_1_.jpg',
      'microprint.jpg': '06-image_of_bearer_1_.jpg'
    },
    isCard: false,
    questions: [
      { id: 1, question: "Belçika Model 2022 standart pasaportunun toplam sayfa sayısı nedir?", options: ["34 Sayfa", "66 Sayfa", "32 Sayfa", "48 Sayfa"], correctAnswer: 0, explanation: "504.NAP.025.S.0 kodlu standart Belçika pasaportu 34 sayfadan oluşmaktadır.", points: 10 },
      { id: 2, question: "Standart pasaportun dış kapak rengi nedir?", options: ["Koyu Kırmızı (Dark red / Bordo)", "Mavi", "Yeşil", "Gri"], correctAnswer: 0, explanation: "Belçika ulusal pasaport kapağı koyu kırmızı (bordo) renklidir.", points: 10 },
      { id: 3, question: "Biyoveri sayfasının malzemesi nedir?", options: ["Yüksek güvenlikli Polikarbonat", "Kağıt", "Karton", "Plastik film"], correctAnswer: 0, explanation: "Kimlik sayfası monolitik polikarbonat kart yapısındadır.", points: 10 },
      { id: 4, question: "Kimlik kartı sayfasının deftere bağlanma yöntemi nedir?", options: ["Esnek Menteşe (Hinge) ile dikişe dahil edilmiştir", "Doğrudan preslenmiş", "Zımbalanmış", "Geçmeli"], correctAnswer: 0, explanation: "Polikarbonat veri sayfası esnek menteşe (hinge) ile dikişe bağlanmıştır.", points: 10 },
      { id: 5, question: "Vize sayfalarında (Sayfa 3-34) hangi güvenlik elemanı yer alır?", options: ["Kağıt hamuruna gömülü filigran", "Polimer pencere", "Metalik şerit", "Barkod"], correctAnswer: 0, explanation: "Sayfa 3-34 vize sayfalarında emniyet filigranı yer almaktadır.", points: 10 },
      { id: 6, question: "Hamili fotoğrafı üzerindeki güvenlik unsuru nedir?", options: ["OVD (Optik Değişken Difraktif Cihaz)", "Laminasyon filmi", "Soğuk damga", "Gümüş folyo"], correctAnswer: 0, explanation: "Fotoğraf üzerinde renk ve açı değiştiren OVD difraktif güvenlik elemanı bulunur.", points: 10 },
      { id: 7, question: "365 nm UV ışık altında kimlik sayfasında hangi floresan renkler parlar?", options: ["Sarı ve Yeşil floresan emisyonlar", "Yalnızca mavi", "Sadece parlak kırmızı", "UV reaksiyonu yoktur"], correctAnswer: 0, explanation: "UV ışık altında görünmez floresan güvenlik mürekkepleri sarı ve yeşil ışıma yapar.", points: 10 },
      { id: 8, question: "EdisonTD resmi belge kodu nedir?", options: ["504.NAP.025.S.0", "504.NAP.026.S.0", "504.IDC.023.S.0", "541.NAP.004.S.0"], correctAnswer: 0, explanation: "Belgenin resmi EdisonTD kodu 504.NAP.025.S.0'dır.", points: 10 },
      { id: 9, question: "Model 2022 serisi pasaportun tasarımında hangi görsel tema kullanılmıştır?", options: ["Belçika Çizgi Roman Sanatı (Comic strip art)", "Tarihi Mimari", "Doğa Manzaraları", "Krallar Portreleri"], correctAnswer: 0, explanation: "Pasaport vize sayfalarında dünyaca ünlü Belçika çizgi roman temaları işlenmiştir.", points: 10 },
      { id: 10, question: "MRZ bandı kaç satırdan oluşur?", options: ["2 Satır (ICAO TD3)", "3 Satır (TD1)", "1 Satır", "4 Satır"], correctAnswer: 0, explanation: "Standart ID-3 pasaportlarda MRZ bandı 2 satırdan oluşur.", points: 10 }
    ]
  },

  // 3. 9354 - Belçika Kimlik Kartı (Model 2021, Almanca)
  {
    id: 9354,
    country: 'Belçika',
    docType: 'Kimlik Kartı (Almanca)',
    docCode: '504.IDC.025.S.0',
    model: '025 - Model 2021 (Almanca)',
    packageCode: 'BEL-IDC-025-9354',
    refPkgName: 'CEZAM_RefPkg_Belcika_Kimlik_Karti_Almanca_9354.refpkg',
    cezaPkgName: 'BEL-IDC-025-9354_v1.0.0.cezapkg',
    description: 'Belçika Biyometrik Kimlik Kartı (Model 2021 - Birinci Dil Almanca) [EdisonTD: 504.IDC.025.S.0 - No: 9354]. ID-1 polikarbonat gövde, temassız/temaslı biyometrik çip, dokunsal kabartma desenleri, entegre renkli portre, arka yüz 3-satırlı ICAO TD1 MRZ ve Yeşil/Sarı UV floresan korumalı adli referans kart kaydı.',
    spectralMap: {
      'vis.jpg': '01-front.jpg',
      'uv.jpg': '07-uv_reaction_front.jpg',
      'ir.jpg': '02-back.jpg',
      'watermark.jpg': '08-uv_reaction_back.jpg',
      'microprint.jpg': '05-substrate_security_polymer_1_.jpg'
    },
    isCard: true,
    questions: [
      { id: 1, question: "Belçika Model 2021 (9354) kimlik kartının birinci dili nedir?", options: ["Almanca (German / Deutsch)", "Fransızca", "Hollandaca", "İngilizce"], correctAnswer: 0, explanation: "504.IDC.025.S.0 kodlu kimlik kartında birinci dil Almanca olarak basılmıştır.", points: 10 },
      { id: 2, question: "Kartın fiziksel formatı nedir?", options: ["ICAO ID-1 (Kredi Kartı Ebadı - 53.98 x 85.6 mm)", "ID-3 Pasaport", "A6 Ebadı", "ID-2"], correctAnswer: 0, explanation: "Kimlik kartı standart kredi kartı ebadındaki ID-1 formatındadır.", points: 10 },
      { id: 3, question: "Kartın gövde malzemesi nedir?", options: ["Polikarbonat", "PVC", "Kağıt Laminasyon", "Karton"], correctAnswer: 0, explanation: "Kart yüksek güvenlikli çok katmanlı polikarbonat malzemeden üretilmiştir.", points: 10 },
      { id: 4, question: "Kart üzerinde yer alan elektronik unsur nedir?", options: ["Entegre Biyometrik Akıllı Çip", "Manyetik şerit", "Optik disk", "Sadece QR kod"], correctAnswer: 0, explanation: "Kartta biyometrik parmak izi ve kimlik verilerini saklayan temaslı/temassız çip bulunur.", points: 10 },
      { id: 5, question: "Kartın arka yüzündeki MRZ bandı hangi standarttadır?", options: ["ICAO 9303 TD1 (3 Satır x 30 Karakter)", "TD3 (2 Satır x 44 Karakter)", "1 Satırlı Barkod", "2 Satır"], correctAnswer: 0, explanation: "ID-1 kimlik kartlarının arkasındaki MRZ bandı 3 satır 30 karakterlik TD1 formatındadır.", points: 10 },
      { id: 6, question: "Fotoğraf üzerinde hangi optik koruma elemanı mevcuttur?", options: ["OVD Difraktif Güvenlik Cihazı", "Renkli vernik", "Soğuk mühür", "Kabartma damga"], correctAnswer: 0, explanation: "Fotoğraf üzerinde renk ve desen değiştiren OVD difraktif eleman yer alır.", points: 10 },
      { id: 7, question: "Kartın yüzeyinde parmakla hissedilen güvenlik özelliği nedir?", options: ["Dokunsal Kabartma (Tactile relief / Embossed elements)", "Pürüzsüz bant", "Laminasyon çizgisi", "Kazıma izi"], correctAnswer: 0, explanation: "Polikarbonat yüzeyde parmak ucuyla hissedilebilen kabartma desenler ve yazılar bulunur.", points: 10 },
      { id: 8, question: "365 nm UV ışık altında kimlik kartında hangi floresan renkler görülür?", options: ["Yeşil ve Sarı floresan emisyonlar", "Yalnızca mavi", "Sadece kırmızı", "UV reaksiyonu yoktur"], correctAnswer: 0, explanation: "UV ışık altında kartın ön ve arka yüzünde yeşil ve sarı floresan desenler parlar.", points: 10 },
      { id: 9, question: "EdisonTD resmi belge kodu nedir?", options: ["504.IDC.025.S.0", "504.IDC.024.S.0", "504.IDC.023.S.0", "504.NAP.025.S.0"], correctAnswer: 0, explanation: "Almanca birinci dilli kartın resmi kodu 504.IDC.025.S.0'dır.", points: 10 },
      { id: 10, question: "Kartın köşeleri hangi yapıdadır?", options: ["Yuvarlak Köşeli (Round)", "Sivri", "Kesik", "Düz"], correctAnswer: 0, explanation: "ICAO ID-1 kart standartlarına uygun olarak yuvarlak köşelidir.", points: 10 }
    ]
  },

  // 4. 9343 - Belçika Kimlik Kartı (Model 2021, Fransızca)
  {
    id: 9343,
    country: 'Belçika',
    docType: 'Kimlik Kartı (Fransızca)',
    docCode: '504.IDC.024.S.0',
    model: '024 - Model 2021 (Fransızca)',
    packageCode: 'BEL-IDC-024-9343',
    refPkgName: 'CEZAM_RefPkg_Belcika_Kimlik_Karti_Fransizca_9343.refpkg',
    cezaPkgName: 'BEL-IDC-024-9343_v1.0.0.cezapkg',
    description: 'Belçika Biyometrik Kimlik Kartı (Model 2021 - Birinci Dil Fransızca) [EdisonTD: 504.IDC.024.S.0 - No: 9343]. ID-1 polikarbonat gövde, Carte d\'Identité ibaresi, akıllı çip, OVD difraktif eleman, dokunsal kabartma, 3-satırlı TD1 MRZ ve Yeşil/Sarı UV floresan korumalı adli referans kart kaydı.',
    spectralMap: {
      'vis.jpg': '01-front.jpg',
      'uv.jpg': '07-uv_reaction_front.jpg',
      'ir.jpg': '02-back.jpg',
      'watermark.jpg': '08-uv_reaction_back.jpg',
      'microprint.jpg': '05-substrate_security_polymer_1_.jpg'
    },
    isCard: true,
    questions: [
      { id: 1, question: "Belçika Model 2021 (9343) kimlik kartının birinci dili nedir?", options: ["Fransızca (French / Français)", "Almanca", "Hollandaca", "İngilizce"], correctAnswer: 0, explanation: "504.IDC.024.S.0 kodlu kimlik kartında birinci dil Fransızcadır (Carte d'Identité).", points: 10 },
      { id: 2, question: "Kartın ebat formatı nedir?", options: ["ICAO ID-1 (53.98 x 85.6 mm)", "ID-3", "A7", "ID-2"], correctAnswer: 0, explanation: "Kimlik kartı standart kredi kartı ebadındaki ID-1 formatındadır.", points: 10 },
      { id: 3, question: "Gövde yapısı hangi malzemedendir?", options: ["Çok katmanlı Polikarbonat", "PVC", "Kağıt Laminasyon", "Polyester"], correctAnswer: 0, explanation: "Kart polikarbonat malzemeden katmanlar halinde birleştirilerek üretilmiştir.", points: 10 },
      { id: 4, question: "Kartın arka yüzünde yer alan MRZ kaç satırdır?", options: ["3 Satır (ICAO TD1)", "2 Satır", "1 Satır", "4 Satır"], correctAnswer: 0, explanation: "ID-1 kartlarının arka yüzünde 3 satır 30 karakterlik TD1 MRZ alanı yer alır.", points: 10 },
      { id: 5, question: "365 nm UV ışık altında kartın ön yüzünde hangi renk parlama görülür?", options: ["Yeşil ve Sarı floresan tepki", "Sadece mavi", "Sadece kırmızı", "Işıma vermez"], correctAnswer: 0, explanation: "UV ışık altında yeşil ve sarı renkli görünmez floresan emniyet desenleri parlar.", points: 10 },
      { id: 6, question: "Fotoğraf üzerinde yer alan optik koruma elemanı nedir?", options: ["OVD Difraktif Optik Cihaz", "Plastik bant", "Kabartma damga", "Gümüş varak"], correctAnswer: 0, explanation: "Fotoğraf üzerinde kinegram/OVD optik difraktif güvenlik elemanı bulunur.", points: 10 },
      { id: 7, question: "Kartın üzerinde yer alan elektronik depolama birimi nedir?", options: ["Entegre Biyometrik Çip", "Manyetik şerit", "Barkod", "Optik şerit"], correctAnswer: 0, explanation: "Kart üzerinde parmak izi ve kişisel verileri barındıran elektronik çip yer alır.", points: 10 },
      { id: 8, question: "EdisonTD resmi belge kodu nedir?", options: ["504.IDC.024.S.0", "504.IDC.025.S.0", "504.IDC.023.S.0", "504.NAP.025.S.0"], correctAnswer: 0, explanation: "Fransızca birinci dilli kimlik kartının resmi kodu 504.IDC.024.S.0'dır.", points: 10 },
      { id: 9, question: "Polikarbonat yüzeyde yer alan fiziksel güvenlik unsuru nedir?", options: ["Dokunsal Lazer Kabartma (Tactile relief)", "Soğuk mühür", "Etiket", "Vernik"], correctAnswer: 0, explanation: "Yüzeyde parmakla hissedilebilen kabartma lazer gravür yazılar bulunur.", points: 10 },
      { id: 10, question: "Kartın kenar ve köşe yapısı nasıldır?", options: ["Yuvarlak Köşeli (Round)", "Keskin", "Küt", "Kırık"], correctAnswer: 0, explanation: "Kart kenarları yuvarlak köşeli olarak üretilmiştir.", points: 10 }
    ]
  },

  // 5. 9342 - Belçika Kimlik Kartı (Model 2021, Hollandaca/Flamanca)
  {
    id: 9342,
    country: 'Belçika',
    docType: 'Kimlik Kartı (Hollandaca)',
    docCode: '504.IDC.023.S.0',
    model: '023 - Model 2021 (Hollandaca/Flamanca)',
    packageCode: 'BEL-IDC-023-9342',
    refPkgName: 'CEZAM_RefPkg_Belcika_Kimlik_Karti_Hollandaca_9342.refpkg',
    cezaPkgName: 'BEL-IDC-023-9342_v1.0.0.cezapkg',
    description: 'Belçika Biyometrik Kimlik Kartı (Model 2021 - Birinci Dil Hollandaca/Flamanca) [EdisonTD: 504.IDC.023.S.0 - No: 9342]. ID-1 polikarbonat gövde, Identiteitskaart ibaresi, akıllı çip, OVD difraktif eleman, dokunsal kabartma, 3-satırlı TD1 MRZ ve Yeşil/Sarı UV floresan korumalı adli referans kart kaydı.',
    spectralMap: {
      'vis.jpg': '01-front.jpg',
      'uv.jpg': '07-uv_reaction_front.jpg',
      'ir.jpg': '02-back.jpg',
      'watermark.jpg': '08-uv_reaction_back.jpg',
      'microprint.jpg': '05-substrate_security_polymer_1_.jpg'
    },
    isCard: true,
    questions: [
      { id: 1, question: "Belçika Model 2021 (9342) kimlik kartının birinci dili nedir?", options: ["Hollandaca / Flamanca (Dutch / Nederlands)", "Fransızca", "Almanca", "İngilizce"], correctAnswer: 0, explanation: "504.IDC.023.S.0 kodlu kimlik kartında birinci dil Hollandacadır (Identiteitskaart).", points: 10 },
      { id: 2, question: "Kartın format standardı nedir?", options: ["ICAO ID-1 (53.98 x 85.6 mm)", "ID-3 Pasaport", "A6", "ID-2"], correctAnswer: 0, explanation: "Kimlik kartı kredi kartı ebadındaki ICAO ID-1 standardındadır.", points: 10 },
      { id: 3, question: "Kart gövdesinin üretim malzemesi nedir?", options: ["Polikarbonat", "PVC", "Kağıt", "Metal"], correctAnswer: 0, explanation: "Kart çok katmanlı polikarbonat gövdeye sahiptir.", points: 10 },
      { id: 4, question: "Arka yüzdeki makine okunabilir alan kaç satırdır?", options: ["3 Satır (ICAO TD1)", "2 Satır", "1 Satır", "4 Satır"], correctAnswer: 0, explanation: "ID-1 kimlik kartlarında 3 satır 30 karakterlik TD1 MRZ kullanılır.", points: 10 },
      { id: 5, question: "Fotoğraf üzerindeki optik değişken güvenlik cihazı nedir?", options: ["OVD Difraktif Cihaz", "Plastik film", "Soğuk mühür", "Vernik"], correctAnswer: 0, explanation: "Fotoğraf üzerinde renk ve desen değiştiren OVD difraktif güvenlik elemanı yer alır.", points: 10 },
      { id: 6, question: "365 nm UV ışık altında kart hangi renklerde floresan reaksiyon verir?", options: ["Yeşil ve Sarı", "Mavi tek renk", "Kırmızı tek renk", "Işıma yapmaz"], correctAnswer: 0, explanation: "UV ışık altında yeşil ve sarı renkli görünmez floresan emniyet mürekkepleri parlar.", points: 10 },
      { id: 7, question: "Kart üzerinde parmak izi gibi biyometrik verileri saklayan donanım nedir?", options: ["Entegre Akıllı Çip", "Manyetik şerit", "Optik disk", "Sadece barkod"], correctAnswer: 0, explanation: "Kart içinde biyometrik verileri barındıran entegre temaslı/temassız çip bulunur.", points: 10 },
      { id: 8, question: "EdisonTD resmi belge kodu nedir?", options: ["504.IDC.023.S.0", "504.IDC.024.S.0", "504.IDC.025.S.0", "504.NAP.025.S.0"], correctAnswer: 0, explanation: "Hollandaca birinci dilli kimlik kartının resmi kodu 504.IDC.023.S.0'dır.", points: 10 },
      { id: 9, question: "Yüzeyde parmakla hissedilen güvenlik unsuru nedir?", options: ["Dokunsal Kabartma (Tactile relief)", "Soğuk damga", "Metal pul", "Bant"], correctAnswer: 0, explanation: "Polikarbonat yüzeyde parmak ucuyla hissedilebilen kabartma rölyef hatları yer alır.", points: 10 },
      { id: 10, question: "Kartın köşe formu nasıldır?", options: ["Yuvarlak Köşeli", "Keskin", "Küt", "Kırık"], correctAnswer: 0, explanation: "Standart ID-1 formatı yuvarlak köşeli olarak üretilir.", points: 10 }
    ]
  },

  // 6. 9335 - Belçika Diplomatik Pasaportu (Model 2022)
  {
    id: 9335,
    country: 'Belçika',
    docType: 'Diplomatik Pasaport',
    docCode: '504.DIP.009.S.0',
    model: '009 - Model 2022',
    packageCode: 'BEL-DIP-009-9335',
    refPkgName: 'CEZAM_RefPkg_Belcika_Diplomatik_Pasaport_9335.refpkg',
    cezaPkgName: 'BEL-DIP-009-9335_v1.0.0.cezapkg',
    description: 'Belçika Diplomatik Biyometrik Pasaportu (Model 2022) [EdisonTD: 504.DIP.009.S.0 - No: 9335]. Koyu mavi sentetik kapak, altın varak diplomatik baskı, menteşeli polikarbonat biyoveri sayfası, OVD optik eleman, çizgi roman kültürel motifleri, vize emniyet filigranı ve UV floresan korumalı adli referans belge kaydı.',
    spectralMap: {
      'vis.jpg': '03-personalisation.jpg',
      'uv.jpg': '08-uv_reaction_identity_page_card_front_.jpg',
      'ir.jpg': '04-binding.jpg',
      'watermark.jpg': '05-watermark_1_.jpg',
      'microprint.jpg': '06-image_of_bearer_1_.jpg'
    },
    isCard: false,
    questions: [
      { id: 1, question: "Belçika Diplomatik Pasaportunun (Model 2022) ön kapak rengi nedir?", options: ["Koyu Mavi (Dark blue)", "Koyu Kırmızı (Bordo)", "Koyu Yeşil", "Siyah"], correctAnswer: 0, explanation: "Belçika diplomatik pasaportunun dış kapağı koyu mavi (dark blue) renklidir.", points: 10 },
      { id: 2, question: "Kapak üzerindeki baskı hangi renktedir?", options: ["Altın Varak (Gold Print)", "Gümüş", "Beyaz", "Siyah"], correctAnswer: 0, explanation: "Diplomatik pasaport kapağında altın varak baskı yer alır.", points: 10 },
      { id: 3, question: "Biyoveri sayfasının materyali nedir?", options: ["Polikarbonat", "Kağıt", "Laminasyonlu PVC", "Karton"], correctAnswer: 0, explanation: "Kimlik sayfası yüksek güvenlikli monolitik polikarbonat malzemeden üretilmiştir.", points: 10 },
      { id: 4, question: "Biyoveri sayfası pasaporta nasıl bağlanmıştır?", options: ["Esnek Kumaş Menteşe (Hinge) ile dikişe bağlı", "Doğrudan yapışık", "Zımbalı", "Spiral"], correctAnswer: 0, explanation: "Polikarbonat sayfa esnek bir kumaş menteşe (hinge) ile dikişe bağlanmıştır.", points: 10 },
      { id: 5, question: "Vize sayfalarında hangi sahtecilik önleyici eleman yer alır?", options: ["Kağıt hamuruna gömülü filigran", "Polimer pencere", "Metal tel", "Barkod"], correctAnswer: 0, explanation: "Vize sayfalarında ışığa tutulduğunda görünen emniyet filigranı yer almaktadır.", points: 10 },
      { id: 6, question: "Fotoğraf üzerinde yer alan optik koruma elemanı nedir?", options: ["OVD Difraktif Güvenlik Cihazı", "Klasik vernik", "Soğuk mühür", "Kabartma damga"], correctAnswer: 0, explanation: "Fotoğraf üzerinde renk ve desen değiştiren OVD difraktif güvenlik elemanı yer alır.", points: 10 },
      { id: 7, question: "365 nm UV ışık altında kimlik sayfasında hangi floresan renk tepkisi görülür?", options: ["Sarı ve Yeşil floresan ışıma", "Yalnızca mavi", "Sadece kırmızı", "UV tepkisi yoktur"], correctAnswer: 0, explanation: "UV ışık altında görünmez floresan emniyet mürekkepleri sarı ve yeşil ışıma yapar.", points: 10 },
      { id: 8, question: "EdisonTD resmi belge kodu nedir?", options: ["504.DIP.009.S.0", "504.NAP.025.S.0", "504.RFP.008.S.0", "504.ALP.014.S.0"], correctAnswer: 0, explanation: "Diplomatik pasaportun resmi EdisonTD kodu 504.DIP.009.S.0'dır.", points: 10 },
      { id: 9, question: "İç sayfalarda hangi görsel sanat teması işlenmiştir?", options: ["Belçika Çizgi Roman Kahramanları (Comic art)", "Klasik Resimler", "Hayvanlar", "Köprüler"], correctAnswer: 0, explanation: "Model 2022 Belçika pasaportlarının tamamında çizgi roman sanatı teması kullanılmıştır.", points: 10 },
      { id: 10, question: "MRZ bandı kaç karakter ve satırdan oluşur?", options: ["2 Satır x 44 Karakter (ICAO TD3)", "3 Satır x 30 Karakter", "1 Satırlı Barkod", "2 Satır x 36 Karakter"], correctAnswer: 0, explanation: "Standart ID-3 pasaport veri sayfalarında 2 satır 44 karakterlik TD3 standardı kullanılır.", points: 10 }
    ]
  },

  // 7. 9347 - Belçika Mülteci Seyahat Belgesi (Model 2022)
  {
    id: 9347,
    country: 'Belçika',
    docType: 'Mülteci Seyahat Belgesi',
    docCode: '504.RFP.008.S.0',
    model: '008 - Model 2022',
    packageCode: 'BEL-RFP-008-9347',
    refPkgName: 'CEZAM_RefPkg_Belcika_Multeci_Seyahat_Belgesi_9347.refpkg',
    cezaPkgName: 'BEL-RFP-008-9347_v1.0.0.cezapkg',
    description: 'Belçika Mülteci Seyahat Belgesi (Cenevre Sözleşmesi - Model 2022) [EdisonTD: 504.RFP.008.S.0 - No: 9347]. Mavi sentetik kapak, sol üst köşede Cenevre Sözleşmesi çift diyagonal şerit, menteşeli polikarbonat biyoveri sayfası, OVD elemanı, vize filigranı ve UV floresan korumalı adli referans belge kaydı.',
    spectralMap: {
      'vis.jpg': '03-personalisation.jpg',
      'uv.jpg': '08-uv_reaction_identity_page_card_front_.jpg',
      'ir.jpg': '04-binding.jpg',
      'watermark.jpg': '05-watermark_1_.jpg',
      'microprint.jpg': '06-image_of_bearer_1_.jpg'
    },
    isCard: false,
    questions: [
      { id: 1, question: "Cenevre Sözleşmesi kapsamındaki Mülteci Seyahat Belgesinin kapağında hangi ayırt edici görsel işaret bulunur?", options: ["Sol üst köşede çift diyagonal şerit", "Kırmızı haç", "Yıldız amblemi", "Gümüş çerçeve"], correctAnswer: 0, explanation: "Mülteci seyahat belgelerinde 1951 Cenevre Sözleşmesi standardı gereği sol üstte çift şerit yer alır.", points: 10 },
      { id: 2, question: "Belgenin kapak rengi nedir?", options: ["Mavi (Blue)", "Koyu Kırmızı (Bordo)", "Yeşil", "Siyah"], correctAnswer: 0, explanation: "Belçika mülteci seyahat belgesi mavi sentetik kapaklıdır.", points: 10 },
      { id: 3, question: "Biyoveri sayfasının materyali nedir?", options: ["Polikarbonat", "Kağıt", "Laminasyonlu PVC", "Karton"], correctAnswer: 0, explanation: "Kimlik sayfası polikarbonat malzemeden üretilmiştir.", points: 10 },
      { id: 4, question: "Biyoveri sayfası deftere nasıl tutturulmuştur?", options: ["Esnek Kumaş Menteşe (Hinge) ile dikişe bağlı", "Doğrudan yapışık", "Zımbalı", "Spiral"], correctAnswer: 0, explanation: "Polikarbonat sayfa esnek menteşe (hinge) vasıtasıyla dikişe bağlanmıştır.", points: 10 },
      { id: 5, question: "Vize sayfalarında hangi güvenlik unsuru yer alır?", options: ["Kağıt hamuruna gömülü filigran", "Polimer pencere", "Metal tel", "Barkod"], correctAnswer: 0, explanation: "Vize sayfalarında ışığa tutulduğunda görünen emniyet filigranı yer almaktadır.", points: 10 },
      { id: 6, question: "Hamili fotoğrafı üzerindeki optik güvenlik elemanı nedir?", options: ["OVD Difraktif Optik Cihaz", "Plastik bant", "Kabartma damga", "Gümüş folyo"], correctAnswer: 0, explanation: "Fotoğraf üzerinde renk ve desen değiştiren OVD difraktif güvenlik elemanı yer alır.", points: 10 },
      { id: 7, question: "365 nm UV ışık altında kimlik sayfasında hangi floresan renk tepkisi görülür?", options: ["Sarı ve Yeşil floresan ışıma", "Yalnızca mavi", "Sadece kırmızı", "UV tepkisi yoktur"], correctAnswer: 0, explanation: "UV ışık altında görünmez floresan emniyet mürekkepleri sarı ve yeşil ışıma yapar.", points: 10 },
      { id: 8, question: "EdisonTD resmi belge kodu nedir?", options: ["504.RFP.008.S.0", "504.ALP.014.S.0", "504.NAP.025.S.0", "504.DIP.009.S.0"], correctAnswer: 0, explanation: "Mülteci seyahat belgesinin resmi EdisonTD kodu 504.RFP.008.S.0'dır (RFP: Refugee Passport).", points: 10 },
      { id: 9, question: "Belgede yer alan makine okunabilir alan hangi standarttadır?", options: ["ICAO 9303 TD3 (2 Satır x 44 Karakter)", "TD1 (3 Satır)", "TD2 (2x36)", "Barkod"], correctAnswer: 0, explanation: "ID-3 pasaport veri sayfalarında standart TD3 (2 satır 44 karakter) MRZ formatı kullanılır.", points: 10 },
      { id: 10, question: "Bu belge hangi uluslararası sözleşmeye istinaden düzenlenir?", options: ["1951 Cenevre Mülteci Sözleşmesi (28 Temmuz 1951)", "Viyana Sözleşmesi", "Schengen Anlaşması", "Maastricht Antlaşması"], correctAnswer: 0, explanation: "Belge 28 Temmuz 1951 tarihli Cenevre Mülteci Sözleşmesine dayalı olarak tanzim edilir.", points: 10 }
    ]
  },

  // 8. 9345 - Belçika Yabancılar Seyahat Belgesi (Model 2022)
  {
    id: 9345,
    country: 'Belçika',
    docType: 'Yabancılar Seyahat Belgesi',
    docCode: '504.ALP.014.S.0',
    model: '014 - Model 2022',
    packageCode: 'BEL-ALP-014-9345',
    refPkgName: 'CEZAM_RefPkg_Belcika_Yabancilar_Seyahat_Belgesi_9345.refpkg',
    cezaPkgName: 'BEL-ALP-014-9345_v1.0.0.cezapkg',
    description: 'Belçika Yabancılar Seyahat Belgesi (Alien Travel Document - Model 2022) [EdisonTD: 504.ALP.014.S.0 - No: 9345]. Koyu gri sentetik kapak, vatansız ve yabancılar için seyahat belgesi, menteşeli polikarbonat biyoveri sayfası, OVD elemanı, vize filigranı ve çok renkli UV floresan korumalı adli referans belge kaydı.',
    spectralMap: {
      'vis.jpg': '03-personalisation.jpg',
      'uv.jpg': '08-uv_reaction_identity_page_card_front_.jpg',
      'ir.jpg': '04-binding.jpg',
      'watermark.jpg': '05-watermark_1_.jpg',
      'microprint.jpg': '06-image_of_bearer_1_.jpg'
    },
    isCard: false,
    questions: [
      { id: 1, question: "Belçika Yabancılar Seyahat Belgesinin (Alien Travel Document) kapak rengi nedir?", options: ["Koyu Gri (Dark gray)", "Koyu Kırmızı (Bordo)", "Mavi", "Yeşil"], correctAnswer: 0, explanation: "Belçika yabancılar seyahat belgesinin kapağı koyu gri (dark gray) renklidir.", points: 10 },
      { id: 2, question: "Bu belge kimlere tanzim edilir?", options: ["Belçika'da ikamet eden vatansız veya kendi ülkesinden pasaport alamayan yabancılara", "Yalnızca diplomatlara", "Yalnızca Belçika vatandaşlarına", "Sadece turistlere"], correctAnswer: 0, explanation: "Alien travel document vatansız veya kendi konsolosluğundan pasaport temin edemeyen yabancılara verilir.", points: 10 },
      { id: 3, question: "Biyoveri sayfasının materyali nedir?", options: ["Polikarbonat", "Kağıt", "Laminasyonlu PVC", "Karton"], correctAnswer: 0, explanation: "Kimlik sayfası polikarbonat malzemeden üretilmiştir.", points: 10 },
      { id: 4, question: "Biyoveri sayfası deftere nasıl tutturulmuştur?", options: ["Esnek Kumaş Menteşe (Hinge) ile dikişe bağlı", "Doğrudan yapışık", "Zımbalı", "Spiral"], correctAnswer: 0, explanation: "Polikarbonat sayfa esnek menteşe (hinge) vasıtasıyla dikişe bağlanmıştır.", points: 10 },
      { id: 5, question: "Vize sayfalarında hangi güvenlik unsuru yer alır?", options: ["Kağıt hamuruna gömülü filigran", "Polimer pencere", "Metalik şerit", "Barkod"], correctAnswer: 0, explanation: "Vize sayfalarında ışığa tutulduğunda görünen emniyet filigranı yer almaktadır.", points: 10 },
      { id: 6, question: "Fotoğraf üzerinde yer alan optik güvenlik elemanı nedir?", options: ["OVD Difraktif Optik Cihaz", "Plastik bant", "Kabartma damga", "Gümüş folyo"], correctAnswer: 0, explanation: "Fotoğraf üzerinde renk ve desen değiştiren OVD difraktif güvenlik elemanı yer alır.", points: 10 },
      { id: 7, question: "365 nm UV ışık altında kimlik sayfasında hangi floresan renk tepkisi görülür?", options: ["Sarı ve Yeşil floresan ışıma", "Yalnızca mavi", "Sadece kırmızı", "UV tepkisi yoktur"], correctAnswer: 0, explanation: "UV ışık altında görünmez floresan emniyet mürekkepleri sarı ve yeşil ışıma yapar.", points: 10 },
      { id: 8, question: "EdisonTD resmi belge kodu nedir?", options: ["504.ALP.014.S.0", "504.RFP.008.S.0", "504.NAP.025.S.0", "504.EMP.007.S.0"], correctAnswer: 0, explanation: "Yabancılar seyahat belgesinin resmi EdisonTD kodu 504.ALP.014.S.0'dır (ALP: Alien Passport).", points: 10 },
      { id: 9, question: "MRZ bandı hangi ICAO standardındadır?", options: ["ICAO 9303 TD3 (2 Satır x 44 Karakter)", "TD1 (3 Satır)", "TD2 (2x36)", "Barkod"], correctAnswer: 0, explanation: "Standart ID-3 pasaport veri sayfalarında TD3 (2 satır 44 karakter) MRZ formatı kullanılır.", points: 10 },
      { id: 10, question: "Model 2022 serisi vize sayfalarında hangi kültürel motifler yer alır?", options: ["Belçika Çizgi Roman Karakterleri", "Antik Heykeller", "Haritalar", "Bayraklar"], correctAnswer: 0, explanation: "Model 2022 serisinde çizgi roman kültürel mirası motifleri yer alır.", points: 10 }
    ]
  },

  // 9. 9352 - Belçika Geçici / Acil Pasaport (Model 2022)
  {
    id: 9352,
    country: 'Belçika',
    docType: 'Geçici / Acil Pasaport',
    docCode: '504.EMP.007.S.0',
    model: '007 - Model 2022',
    packageCode: 'BEL-EMP-007-9352',
    refPkgName: 'CEZAM_RefPkg_Belcika_Gecici_Pasaport_9352.refpkg',
    cezaPkgName: 'BEL-EMP-007-9352_v1.0.0.cezapkg',
    description: 'Belçika Geçici / Acil Pasaportu (Emergency Passport - Model 2022) [EdisonTD: 504.EMP.007.S.0 - No: 9352]. Koyu kırmızı sentetik kapak, Passeport Provisoire ibaresi, yapışkanlı laminat korumalı kağıt biyoveri sayfası, emniyet filigranı ve UV floresan korumalı adli referans acil pasaport kaydı.',
    spectralMap: {
      'vis.jpg': '03-personalisation.jpg',
      'uv.jpg': '08-uv_reaction_identity_page_card_front_.jpg',
      'ir.jpg': '04-binding.jpg',
      'watermark.jpg': '05-watermark_1_.jpg',
      'microprint.jpg': '06-laminate_1_.jpg'
    },
    isCard: false,
    questions: [
      { id: 1, question: "Belçika Geçici / Acil Pasaportunun (Emergency Passport) kullanım amacı nedir?", options: ["Yurtdışında pasaportunu kaybeden vatandaşların acil seyahatleri için", "10 yıllık standart kullanım için", "Yalnızca diplomatlar için", "Oturum izni yerine"], correctAnswer: 0, explanation: "Geçici acil pasaport acil durumlarda kısa süreli seyahat imkanı sağlamak için tanzim edilir.", points: 10 },
      { id: 2, question: "Geçici pasaportun biyoveri sayfasında hangi koruma yöntemi kullanılmıştır?", options: ["Yapışkanlı Güvenlik Laminatı (Adhesive laminate)", "Lazer kazıma polikarbonat", "Soğuk pres vernik", "Korumasız ham kağıt"], correctAnswer: 0, explanation: "Geçici pasaportlarda fotoğraf ve verilerin üzeri yapışkanlı emniyet laminatı ile kapatılır.", points: 10 },
      { id: 3, question: "Belgenin ön kapak rengi nedir?", options: ["Koyu Kırmızı (Dark red / Bordo)", "Mavi", "Yeşil", "Siyah"], correctAnswer: 0, explanation: "Geçici pasaportun kapağı da koyu kırmızı (bordo) renklidir.", points: 10 },
      { id: 4, question: "Kapak üzerinde belgenin geçici olduğunu belirten Fransızca ibare nedir?", options: ["Passeport Provisoire", "Passeport Diplomatique", "Titre de Voyage", "Carte d'Identité"], correctAnswer: 0, explanation: "Geçici pasaport kapağında 'Passeport Provisoire' ibaresi yer alır.", points: 10 },
      { id: 5, question: "İç sayfalarda sahteciliği önleyen hangi kağıt elemanı mevcuttur?", options: ["Emniyet Filigranı", "Manyetik tel", "Polimer pencere", "Barkod"], correctAnswer: 0, explanation: "İç sayfalarda ışığa tutulduğunda görünen emniyet filigranı yer alır.", points: 10 },
      { id: 6, question: "365 nm UV ışık altında kimlik sayfasında hangi floresan renk tepkisi görülür?", options: ["Sarı ve Yeşil floresan ışıma", "Yalnızca mavi", "Sadece kırmızı", "UV tepkisi yoktur"], correctAnswer: 0, explanation: "UV ışık altında görünmez floresan emniyet mürekkepleri sarı ve yeşil ışıma yapar.", points: 10 },
      { id: 7, question: "EdisonTD resmi belge kodu nedir?", options: ["504.EMP.007.S.0", "504.NAP.025.S.0", "504.ALP.014.S.0", "504.RFP.008.S.0"], correctAnswer: 0, explanation: "Geçici pasaportun resmi EdisonTD kodu 504.EMP.007.S.0'dır (EMP: Emergency Passport).", points: 10 },
      { id: 8, question: "Geçici pasaportların geçerlilik süresi genellikle ne kadardır?", options: ["Kısa süreli (Genellikle 6 ay - 1 yıl)", "10 Yıl", "5 Yıl", "Süresiz"], correctAnswer: 0, explanation: "Acil pasaportlar sınırlı geçerlilik süresine (en fazla 1 yıl) sahiptir.", points: 10 },
      { id: 9, question: "MRZ alanı hangi standarttadır?", options: ["ICAO 9303 TD3 (2 Satır x 44 Karakter)", "TD1 (3 Satır)", "TD2 (2x36)", "Barkod"], correctAnswer: 0, explanation: "Geçici pasaport veri sayfasında standart 2 satır 44 karakterlik TD3 MRZ kullanılır.", points: 10 },
      { id: 10, question: "Geçici pasaport çipli midir?", options: ["Genellikle biyometrik çip içermez (Klasik makine okunabilir)", "İçinde çift çip vardır", "Yalnızca retina çipi vardır", "SIM kart içerir"], correctAnswer: 0, explanation: "Geçici acil pasaportlar konsolosluklarda hızlı üretilmek üzere biyometrik çip barındırmaz.", points: 10 }
    ]
  },

  // 10. 9319 - Belçika Sürekli İkamet İzni (Titre de Séjour, Fransızca)
  {
    id: 9319,
    country: 'Belçika',
    docType: 'Sürekli İkamet İzni Kartı',
    docCode: '504.PRP.001.S.0',
    model: '001 - TITRE DE SEJOUR (Fransızca)',
    packageCode: 'BEL-PRP-001-9319',
    refPkgName: 'CEZAM_RefPkg_Belcika_Surekli_Ikamet_Izni_9319.refpkg',
    cezaPkgName: 'BEL-PRP-001-9319_v1.0.0.cezapkg',
    description: 'Belçika Sürekli İkamet İzni Kartı (Titre de Séjour - Model 001) [EdisonTD: 504.PRP.001.S.0 - No: 9319]. Polikarbonat ID-1 gövde, AB ortak formatı, entegre biyometrik akıllı çip, OVD difraktif kinegram, lazer gravür portre, arka yüz 3-satırlı TD1 MRZ ve Yeşil/Sarı UV floresan korumalı adli referans ikamet kartı kaydı.',
    spectralMap: {
      'vis.jpg': '01-front.jpg',
      'uv.jpg': '07-uv_reaction_front.jpg',
      'ir.jpg': '02-back.jpg',
      'watermark.jpg': '08-uv_reaction_back.jpg',
      'microprint.jpg': '05-image_of_bearer_1_.jpg'
    },
    isCard: true,
    questions: [
      { id: 1, question: "Belçika Sürekli İkamet İzni Kartının (Titre de Séjour) formatı nedir?", options: ["ICAO ID-1 (Kredi Kartı Ebadı - 53.98 x 85.6 mm)", "ID-3 Pasaport", "A6 Ebadı", "ID-2"], correctAnswer: 0, explanation: "AB standart ikamet izinleri kredi kartı boyutundaki ID-1 formatındadır.", points: 10 },
      { id: 2, question: "Kartın materyali nedir?", options: ["Polikarbonat", "Kağıt", "Laminasyonlu PVC", "Kuşe kağıt"], correctAnswer: 0, explanation: "İkamet izni kartı çok katmanlı polikarbonat malzemeden üretilmiştir.", points: 10 },
      { id: 3, question: "Kart üzerinde yabancının biyometrik verilerini depolayan donanım nedir?", options: ["Entegre Biyometrik Akıllı Çip", "Manyetik şerit", "Barkod", "Optik şerit"], correctAnswer: 0, explanation: "Kartta biyometrik parmak izi ve yüz görüntüsünü barındıran akıllı çip yer alır.", points: 10 },
      { id: 4, question: "Kartın arka yüzünde yer alan MRZ kaç satırdır?", options: ["3 Satır (ICAO TD1)", "2 Satır", "1 Satır", "4 Satır"], correctAnswer: 0, explanation: "ID-1 kartlarının arka yüzünde 3 satır 30 karakterlik TD1 MRZ alanı yer alır.", points: 10 },
      { id: 5, question: "Fotoğraf üzerinde hangi optik koruma elemanı mevcuttur?", options: ["OVD Difraktif Kinegram Elemanı", "Plastik bant", "Kabartma damga", "Gümüş folyo"], correctAnswer: 0, explanation: "Fotoğraf üzerinde renk ve desen değiştiren OVD difraktif eleman yer alır.", points: 10 },
      { id: 6, question: "365 nm UV ışık altında kartın ön yüzünde hangi renk parlama görülür?", options: ["Yeşil ve Sarı floresan tepki", "Sadece mavi", "Sadece kırmızı", "Işıma vermez"], correctAnswer: 0, explanation: "UV ışık altında yeşil ve sarı renkli görünmez floresan emniyet desenleri parlar.", points: 10 },
      { id: 7, question: "Kartın yüzeyinde parmakla hissedilen kabartma güvenlik unsuru nedir?", options: ["Dokunsal Lazer Kabartma (Tactile relief)", "Soğuk mühür", "Etiket", "Vernik"], correctAnswer: 0, explanation: "Polikarbonat yüzeyde parmak ucuyla hissedilebilen kabartma yazılar mevcuttur.", points: 10 },
      { id: 8, question: "EdisonTD resmi belge kodu nedir?", options: ["504.PRP.001.S.0", "504.ARP.051.S.0", "504.IDC.024.S.0", "504.AIC.003.S.0"], correctAnswer: 0, explanation: "Sürekli ikamet izninin resmi EdisonTD kodu 504.PRP.001.S.0'dır (PRP: Permanent Residence Permit).", points: 10 },
      { id: 9, question: "Bu belge hangi uluslararası çerçeveye uygun olarak tanzim edilir?", options: ["Avrupa Birliği Tek Tip İkamet İzni Formatı", "Cenevre Sözleşmesi", "OECD Standartları", "NATO Kriterleri"], correctAnswer: 0, explanation: "Kart Avrupa Birliği'nin üye ülkeler için belirlediği standart ikamet kartı formatındadır.", points: 10 },
      { id: 10, question: "Kişiselleştirme yöntemi nedir?", options: ["Lazer Kazıma ve Entegre Dijital Baskı", "Daktilo", "Elle yazma", "Yapıştırma fotoğraf"], correctAnswer: 0, explanation: "Kişiselleştirme verileri polikarbonat katman içine lazer kazıma ile entegre edilmiştir.", points: 10 }
    ]
  },

  // 11. 8881 - Belçika AB Vizesi (EU-visa model BNL)
  {
    id: 8881,
    country: 'Belçika',
    docType: 'Avrupa Birliği Vize Etiketi',
    docCode: '504.VSA.002.S.0',
    model: '002 - EU-visa model BNL (Sticker)',
    packageCode: 'BEL-VSA-002-8881',
    refPkgName: 'CEZAM_RefPkg_Belcika_AB_Vize_Etiketi_8881.refpkg',
    cezaPkgName: 'BEL-VSA-002-8881_v1.0.0.cezapkg',
    description: 'Belçika Ortak Avrupa Birliği Vize Etiketi (EU-Visa Model BNL) [EdisonTD: 504.VSA.002.S.0 - No: 8881]. Çok renkli güvenlik kağıdı, optik değişken kinegram, mikroyazı ("EU" ve "B"), gizli görüntü (latent image), görünmez UV güvenlik lifleri ve ICAO 9303 vize MRZ bandı içeren adli referans vize kaydı.',
    spectralMap: {
      'vis.jpg': '01-front.jpg',
      'uv.jpg': '05-uv_reaction.jpg',
      'ir.jpg': '02-personalisation.jpg',
      'watermark.jpg': '03-substrate_security_paper_1_.jpg',
      'microprint.jpg': '04-image_of_bearer_1_.jpg'
    },
    isCard: false,
    questions: [
      { id: 1, question: "Belçika AB Vize Etiketinde (8881) sağ üst tarafta yer alan metalik optik güvenlik elemanı nedir?", options: ["Difraktif Kinegram / Hologram Elemanı", "Normal gümüş bant", "Soğuk damga", "Plastik kaplama"], correctAnswer: 0, explanation: "Ortak AB vize etiketlerinde sağ tarafta yüksek güvenlikli optik değişken kinegram yer alır.", points: 10 },
      { id: 2, question: "365 nm UV ışık altında vize kağıdında hangi güvenlik unsuru ışıma yapar?", options: ["Floresan Güvenlik Lifleri ve Özel UV Reaksiyonları", "Sadece mavi parıldama", "Hiçbir tepki vermez", "Yalnızca kağıt beyazı"], correctAnswer: 0, explanation: "UV ışık altında kağıt hamuruna gömülü floresan emniyet lifleri ve mürekkepler parlar.", points: 10 },
      { id: 3, question: "Vize etiketinin fiziksel formatı nedir?", options: ["Yapışkanlı Vize Çıkartması (Visa sticker)", "Ayrı polikarbonat kart", "Mühür kaşesi", "Elektronik barkod"], correctAnswer: 0, explanation: "Belge pasaportun vize sayfalarına yapıştırılan güvenlik etiketidir (sticker).", points: 10 },
      { id: 4, question: "Optik bıyık ve mikroyazı hatlarında hangi harfler gizlenmiştir?", options: ["'EU' ve 'B' (Belçika kodu)", "'BE' ve 'USA'", "'UN' ve 'NATO'", "'EU' ve 'NL'"], correctAnswer: 0, explanation: "Mikroyazı ve latent image detaylarında 'EU' ve düzenleyen ülke kodu olarak 'B' yer alır.", points: 10 },
      { id: 5, question: "Vizenin alt kısmında yer alan makine okunabilir alan hangi standarttadır?", options: ["ICAO 9303 Formatlı 2 Satırlı Vize MRZ Alanı", "TD1 3 Satır", "Barkod 128", "QR Kod"], correctAnswer: 0, explanation: "Vize etiketlerinde ICAO standartlarında 2 satırlı makine okunabilir MRZ bandı bulunur.", points: 10 },
      { id: 6, question: "EdisonTD resmi belge kodu nedir?", options: ["504.VSA.002.S.0", "541.VSA.001.S.0", "504.NAP.025.S.0", "504.IDC.023.S.0"], correctAnswer: 0, explanation: "Belçika vizesinin resmi EdisonTD kodu 504.VSA.002.S.0'dır (VSA: Visa).", points: 10 },
      { id: 7, question: "Bu vize hangi bölgeye giriş hakkı sağlar?", options: ["Schengen Bölgesi ve Belçika", "Yalnızca İngiltere", "Sadece Amerika", "Yalnızca Asya"], correctAnswer: 0, explanation: "Belçika tarafından tanzim edilen ortak AB vizesi Schengen bölgesinde geçerlidir.", points: 10 },
      { id: 8, question: "Vize zemininde yer alan ince güvenlik desenlerine ne ad verilir?", options: ["Guilloche ve İris Baskı", "Fotokopi deseni", "Ofset nokta", "Piksel grid"], correctAnswer: 0, explanation: "Sahteciliğe karşı kopyalanamayan iç içe geçmiş ince guilloche desenleri kullanılır.", points: 10 },
      { id: 9, question: "Vize etiketi kağıdı optik parlatıcı (OBA) içerir mi?", options: ["Hayır, UV altında donuk (OBA içermeyen) özel güvenlik kağıdıdır", "Evet, parlak beyaz fotokopi kağıdıdır", "Sarı kuşe kağıttır", "Plastik filmdir"], correctAnswer: 0, explanation: "Resmi güvenlik evraklarında kullanılan kağıtlar UV altında parlamayan (OBA içermeyen) kağıtlardır.", points: 10 },
      { id: 10, question: "Adli incelemede sahte Schengen vizesi tespitinde en kritik nokta nedir?", options: ["Kinegram optik kırınımı, mikrobaskılar ve UV floresan liflerin varlığı", "Vize üzerindeki yazı tipi", "Etiketin ağırlığı", "Pasaportun kapağı"], correctAnswer: 0, explanation: "Kinegramın optik değişkenliği, mikro yazılar ve UV lifler sahtecilik tespitinde esastır.", points: 10 }
    ]
  },

  // 12. 7285 - Belçika Özel Yabancı Kimlik Kartı (Special ID card)
  {
    id: 7285,
    country: 'Belçika',
    docType: 'Özel Yabancı Kimlik Kartı',
    docCode: '504.AIC.003.S.0',
    model: '003 - Special ID card',
    packageCode: 'BEL-AIC-003-7285',
    refPkgName: 'CEZAM_RefPkg_Belcika_Ozel_Yabanci_Kimlik_7285.refpkg',
    cezaPkgName: 'BEL-AIC-003-7285_v1.0.0.cezapkg',
    description: 'Belçika Özel Yabancı Kimlik Kartı (Special ID Card - Model 003) [EdisonTD: 504.AIC.003.S.0 - No: 7285]. Sentetik gövde, optik değişken elemanlar, siyah-beyaz entegre portre, arka yüz TD1 MRZ ve Kırmızı ile Beyaz/Mavi çift renkli UV floresan korumalı adli referans yabancı kimlik kartı kaydı.',
    spectralMap: {
      'vis.jpg': '01-front.jpg',
      'uv.jpg': '07-uv_reactions.jpg',
      'ir.jpg': '02-back.jpg',
      'watermark.jpg': '08-uv_reactions.jpg',
      'microprint.jpg': '05-substrate_security_feature.jpg'
    },
    isCard: true,
    questions: [
      { id: 1, question: "Belçika Özel Yabancı Kimlik Kartı (Special ID card) hangi yabancılara tanzim edilir?", options: ["Diplomatik misyon personeli ve özel statülü uluslararası kuruluş görevlilerine", "Sıradan turistlere", "Öğrencilere", "Mültecilere"], correctAnswer: 0, explanation: "Özel kimlik kartı Belçika'daki diplomatik misyonlar ve uluslararası kuruluş personeline verilir.", points: 10 },
      { id: 2, question: "Kartın gövde malzemesi nedir?", options: ["Sentetik / Polimer Yapı", "Kağıt Laminasyon", "Karton", "Metal"], correctAnswer: 0, explanation: "Kart yüksek dayanımlı sentetik güvenlik malzemesinden üretilmiştir.", points: 10 },
      { id: 3, question: "Fotoğrafın karta basılma yöntemi ve renk özelliği nedir?", options: ["Siyah-Beyaz Entegre Dijital Portre", "Renkli yapıştırma fotoğraf", "Lazer gravür kabartmasız", "Polaroid"], correctAnswer: 0, explanation: "Hamili fotoğrafı karta entegre siyah-beyaz formatta basılmıştır.", points: 10 },
      { id: 4, question: "365 nm UV ışık altında kartta hangi renk floresan tepki görülür?", options: ["Kırmızı ve Beyaz/Mavi floresan ışıma", "Sadece yeşil", "Yalnızca sarı", "Işıma vermez"], correctAnswer: 0, explanation: "UV ışık altında Kırmızı ve Beyaz/Mavi görünmez floresan güvenlik desenleri parlar.", points: 10 },
      { id: 5, question: "Kartın arka yüzünde yer alan MRZ kaç satırdır?", options: ["3 Satır (ICAO TD1)", "2 Satır", "1 Satır", "4 Satır"], correctAnswer: 0, explanation: "ID-1 kartlarının arka yüzünde 3 satır 30 karakterlik TD1 MRZ alanı yer alır.", points: 10 },
      { id: 6, question: "Kartın fiziksel boyutu nedir?", options: ["ICAO ID-1 Standardı (Kredi Kartı Ebadı)", "ID-3 Pasaport", "A6", "ID-2"], correctAnswer: 0, explanation: "Kart standart kredi kartı boyutundadır.", points: 10 },
      { id: 7, question: "EdisonTD resmi belge kodu nedir?", options: ["504.AIC.003.S.0", "504.IDC.024.S.0", "504.PRP.001.S.0", "504.ARP.051.S.0"], correctAnswer: 0, explanation: "Özel kimlik kartının resmi kodu 504.AIC.003.S.0'dır (AIC: Alien Identity Card).", points: 10 },
      { id: 8, question: "Belgede kağıt hamurunda filigran var mıdır?", options: ["Hayır, sentetik kartta filigran bulunmaz", "Evet, iki tonlu filigran vardır", "Evet, gömülü metal tel vardır", "Sadece optik filigran vardır"], correctAnswer: 0, explanation: "EdisonTD kayıtlarına göre sentetik kart yapısında filigran bulunmaz.", points: 10 },
      { id: 9, question: "Kartın zemininde hangi renkler hakimdir?", options: ["Mavi, Pembe, Mor, Beyaz ve Optik Değişken Renkler", "Sadece gri", "Yalnızca siyah beyaz", "Sadece koyu kırmızı"], correctAnswer: 0, explanation: "Kart zemininde mavi, pembe, mor ve optik değişken renk tonları yer alır.", points: 10 },
      { id: 10, question: "Kartın kişiselleştirme verileri nasıl yazılmıştır?", options: ["Makine ile yazılmış (Machine written)", "El yazısı", "Daktilo", "Mühür kaşesi"], correctAnswer: 0, explanation: "Kişiselleştirme verileri kart basım makineleriyle entegre olarak basılmıştır.", points: 10 }
    ]
  },

  // 13. 9903 - Belçika Yabancı İkamet İzni Kartı (Model 2022, EU art. 8)
  {
    id: 9903,
    country: 'Belçika',
    docType: 'Yabancı İkamet İzni (Model 2022)',
    docCode: '504.ARP.051.S.0',
    model: '051 - Model 2022 (EU art. 8)',
    packageCode: 'BEL-ARP-051-9903',
    refPkgName: 'CEZAM_RefPkg_Belcika_Yabanci_Ikamet_Izni_9903.refpkg',
    cezaPkgName: 'BEL-ARP-051-9903_v1.0.0.cezapkg',
    description: 'Belçika Yeni Nesil AB İkamet İzni Kartı (Model 2022 - EU art. 8) [EdisonTD: 504.ARP.051.S.0 - No: 9903]. Çok renkli polikarbonat gövde, temaslı/temassız çip, dokunsal kabartma, OVD optik eleman, mikroyazı (turuncu/pembe), arka yüz TD1 MRZ ve Beyaz/Mavi & Sarı UV floresan korumalı adli referans kart kaydı.',
    spectralMap: {
      'vis.jpg': '01-front.jpg',
      'uv.jpg': '09-uv_reaction_front.jpg',
      'ir.jpg': '02-back.jpg',
      'watermark.jpg': '10-uv_reaction_back.jpg',
      'microprint.jpg': '11-security_feature_front_1_.jpg'
    },
    isCard: true,
    questions: [
      { id: 1, question: "Belçika Model 2022 Yabancı İkamet İzni Kartı (9903) hangi AB standardına göre üretilmiştir?", options: ["Avrupa Birliği 2022 Yeni Nesil Standart İkamet Kartı (EU art. 8)", "1951 Cenevre Sözleşmesi", "OECD Formatı", "Sadece ulusal format"], correctAnswer: 0, explanation: "Kart Avrupa Birliği'nin güncel tek tip ikamet izni yönetmeliğine (EU art. 8) göre üretilmiştir.", points: 10 },
      { id: 2, question: "Kartın gövde malzemesi nedir?", options: ["Polikarbonat", "PVC", "Kağıt", "Karton"], correctAnswer: 0, explanation: "Kart çok katmanlı polikarbonat malzemeden üretilmiştir.", points: 10 },
      { id: 3, question: "365 nm UV ışık altında kartın ön yüzünde hangi floresan renk tepkisi görülür?", options: ["Beyaz/Mavi ve Sarı floresan ışıma", "Sadece parlak kırmızı", "Tek renk yeşil", "UV tepkisi vermez"], correctAnswer: 0, explanation: "UV ışık altında Beyaz/Mavi ve Sarı görünmez floresan emniyet desenleri parlar.", points: 10 },
      { id: 4, question: "Kartın mikro baskı hatlarında hangi renkler mevcuttur?", options: ["Turuncu ve Pembe (Orange, Pink)", "Sadece siyah", "Yalnızca beyaz", "Kahverengi"], correctAnswer: 0, explanation: "Ön yüzde turuncu ve pembe renklerde yüksek çözünürlüklü mikro yazılar yer alır.", points: 10 },
      { id: 5, question: "Kartın arka yüzünde yer alan MRZ alanı kaç satırdır?", options: ["3 Satır (ICAO TD1)", "2 Satır", "1 Satır", "4 Satır"], correctAnswer: 0, explanation: "ID-1 ikamet kartlarının arkasında 3 satır 30 karakterlik TD1 MRZ yer alır.", points: 10 },
      { id: 6, question: "Hamili fotoğrafı üzerindeki güvenlik önlemi nedir?", options: ["OVD Optik Değişken Difraktif Eleman", "Plastik film", "Soğuk mühür", "Kabartma pul"], correctAnswer: 0, explanation: "Fotoğraf üzerinde renk ve desen değiştiren OVD difraktif güvenlik elemanı yer alır.", points: 10 },
      { id: 7, question: "Kart üzerinde yer alan dokunsal güvenlik elemanı nedir?", options: ["Yüzeyde parmakla hissedilen kabartma (Relief/embossing)", "Düz zemin", "Manyetik şerit", "Soğuk damga"], correctAnswer: 0, explanation: "Polikarbonat yüzeyde dokunarak hissedilen kabartma güvenlik hatları bulunur.", points: 10 },
      { id: 8, question: "EdisonTD resmi belge kodu nedir?", options: ["504.ARP.051.S.0", "504.PRP.001.S.0", "504.AIC.003.S.0", "504.IDC.024.S.0"], correctAnswer: 0, explanation: "Belgenin resmi EdisonTD kodu 504.ARP.051.S.0'dır (ARP: Alien Residence Permit).", points: 10 },
      { id: 9, question: "Kart üzerinde yabancının biyometrik verilerini tutan birim nedir?", options: ["Entegre Biyometrik Akıllı Çip", "Manyetik şerit", "Barkod", "Optik disk"], correctAnswer: 0, explanation: "Kart içinde biyometrik verileri barındıran akıllı çip yer alır.", points: 10 },
      { id: 10, question: "Kartın formatı nedir?", options: ["ICAO ID-1 Standardı (53.98 x 85.6 mm)", "ID-3", "A7", "ID-2"], correctAnswer: 0, explanation: "Kart standart kredi kartı boyutundadır.", points: 10 }
    ]
  },

  // 14. 8915 - Belçika Seyahat Belgesi (Model 2019, 32 Sayfa, Fransızca, Gri Kapak)
  {
    id: 8915,
    country: 'Belçika',
    docType: 'Seyahat Belgesi (Model 2019)',
    docCode: '504.TRD.006.S.0',
    model: '006 - Model 2019 (Fransızca, Gri Kapak)',
    packageCode: 'BEL-TRD-006-8915',
    refPkgName: 'CEZAM_RefPkg_Belcika_Seyahat_Belgesi_Model2019_8915.refpkg',
    cezaPkgName: 'BEL-TRD-006-8915_v1.0.0.cezapkg',
    description: 'Belçika Seyahat Belgesi (Model 2019 - Fransızca, Gri Kapak, 32 Sayfa) [EdisonTD: 504.TRD.006.S.0 - No: 8915]. Koyu gri sentetik kapak, 32 sayfalık seyahat kitapçığı, menteşeli polikarbonat biyoveri sayfası, OVD elemanı, vize filigranı, floresan güvenlik lifleri ve UV korumalı adli referans belge kaydı.',
    spectralMap: {
      'vis.jpg': '03-personalisation.jpg',
      'uv.jpg': '07-uv_reaction_identity_page_card_front_.jpg',
      'ir.jpg': '04-binding.jpg',
      'watermark.jpg': '05-watermark_2_.jpg',
      'microprint.jpg': '06-image_of_bearer_1_.jpg'
    },
    isCard: false,
    questions: [
      { id: 1, question: "Belçika Model 2019 Seyahat Belgesinin kapak rengi nedir?", options: ["Koyu Gri (Dark gray)", "Koyu Kırmızı (Bordo)", "Mavi", "Yeşil"], correctAnswer: 0, explanation: "Model 2019 seyahat belgesi koyu gri sentetik kapaklıdır.", points: 10 },
      { id: 2, question: "Belgenin birinci dili nedir?", options: ["Fransızca (French)", "Almanca", "Hollandaca", "İngilizce"], correctAnswer: 0, explanation: "504.TRD.006.S.0 kodlu belgede birinci dil Fransızcadır.", points: 10 },
      { id: 3, question: "Kitapçığın sayfa sayısı nedir?", options: ["32 Sayfa (Toplam 34)", "50 Sayfa", "66 Sayfa", "48 Sayfa"], correctAnswer: 0, explanation: "Belge 32 sayfalık seyahat kitapçığı formatındadır.", points: 10 },
      { id: 4, question: "Biyoveri sayfasının materyali nedir?", options: ["Polikarbonat", "Kağıt", "Laminasyonlu PVC", "Karton"], correctAnswer: 0, explanation: "Kimlik sayfası polikarbonat malzemeden üretilmiştir.", points: 10 },
      { id: 5, question: "Kimlik sayfası deftere nasıl tutturulmuştur?", options: ["Esnek Menteşe (Hinge) ile dikişe bağlı", "Doğrudan yapışık", "Zımbalı", "Spiral"], correctAnswer: 0, explanation: "Polikarbonat sayfa esnek menteşe (hinge) vasıtasıyla dikişe bağlanmıştır.", points: 10 },
      { id: 6, question: "Sayfaların kağıt hamurunda hangi koruyucu unsur yer alır?", options: ["Emniyet Filigranı ve Güvenlik Lifleri", "Manyetik tel", "Polimer pencere", "Barkod"], correctAnswer: 0, explanation: "Sayfalarda ışığa tutulduğunda görünen emniyet filigranı ve güvenlik lifleri yer alır.", points: 10 },
      { id: 7, question: "365 nm UV ışık altında kimlik sayfasında hangi güvenlik unsurları parlar?", options: ["Floresan Güvenlik Lifleri ve Özel UV Reaksiyonları", "Sadece beyaz parlama", "Kırmızı tek renk", "UV tepkisi yoktur"], correctAnswer: 0, explanation: "UV ışık altında floresan emniyet lifleri ve görünmez mürekkepler parlama yapar.", points: 10 },
      { id: 8, question: "EdisonTD resmi belge kodu nedir?", options: ["504.TRD.006.S.0", "504.TRD.003.S.0", "504.ALP.014.S.0", "504.NAP.025.S.0"], correctAnswer: 0, explanation: "Model 2019 belgesinin resmi EdisonTD kodu 504.TRD.006.S.0'dır (TRD: Travel Document).", points: 10 },
      { id: 9, question: "Fotoğraf üzerinde yer alan optik güvenlik elemanı nedir?", options: ["OVD Difraktif Güvenlik Cihazı", "Plastik bant", "Kabartma damga", "Gümüş folyo"], correctAnswer: 0, explanation: "Fotoğraf üzerinde renk ve desen değiştiren OVD difraktif güvenlik elemanı yer alır.", points: 10 },
      { id: 10, question: "MRZ bandı hangi ICAO standardındadır?", options: ["ICAO 9303 TD3 (2 Satır x 44 Karakter)", "TD1 (3 Satır)", "TD2 (2x36)", "Barkod"], correctAnswer: 0, explanation: "Standart ID-3 pasaport veri sayfalarında TD3 (2 satır 44 karakter) MRZ formatı kullanılır.", points: 10 }
    ]
  },

  // 15. 8399 - Belçika Seyahat Belgesi (Model 2017, 32 Sayfa, Fransızca, Gri Kapak)
  {
    id: 8399,
    country: 'Belçika',
    docType: 'Seyahat Belgesi (Model 2017)',
    docCode: '504.TRD.003.S.0',
    model: '003 - Model 2017 (Fransızca, Gri Kapak)',
    packageCode: 'BEL-TRD-003-8399',
    refPkgName: 'CEZAM_RefPkg_Belcika_Seyahat_Belgesi_Model2017_8399.refpkg',
    cezaPkgName: 'BEL-TRD-003-8399_v1.0.0.cezapkg',
    description: 'Belçika Seyahat Belgesi (Model 2017 - Fransızca, Gri Kapak, 32 Sayfa) [EdisonTD: 504.TRD.003.S.0 - No: 8399]. Koyu gri sentetik kapak, 32 sayfa, menteşeli polikarbonat biyoveri sayfası, sayfa 1-32 kağıt filigranı, UV floresan güvenlik lifleri ve ICAO TD3 MRZ bandı içeren adli referans belge kaydı.',
    spectralMap: {
      'vis.jpg': '03-personalisation.jpg',
      'uv.jpg': '08-uv_reaction_identity_page_card_front_.jpg',
      'ir.jpg': '04-binding.jpg',
      'watermark.jpg': '06-watermark_1_.jpg',
      'microprint.jpg': '07-image_of_bearer_1_.jpg'
    },
    isCard: false,
    questions: [
      { id: 1, question: "Belçika Model 2017 Seyahat Belgesinin kapak rengi nedir?", options: ["Koyu Gri (Dark gray)", "Koyu Kırmızı", "Mavi", "Yeşil"], correctAnswer: 0, explanation: "Model 2017 seyahat belgesi koyu gri sentetik kapaklıdır.", points: 10 },
      { id: 2, question: "Belgenin birinci dili nedir?", options: ["Fransızca (French)", "Almanca", "Hollandaca", "İngilizce"], correctAnswer: 0, explanation: "504.TRD.003.S.0 kodlu belgede birinci dil Fransızcadır.", points: 10 },
      { id: 3, question: "Kitapçığın sayfa sayısı nedir?", options: ["32 Sayfa (Toplam 34)", "50 Sayfa", "66 Sayfa", "48 Sayfa"], correctAnswer: 0, explanation: "Belge 32 sayfalık seyahat kitapçığı formatındadır.", points: 10 },
      { id: 4, question: "Biyoveri sayfasının materyali nedir?", options: ["Polikarbonat", "Kağıt", "Laminasyonlu PVC", "Karton"], correctAnswer: 0, explanation: "Kimlik sayfası polikarbonat malzemeden üretilmiştir.", points: 10 },
      { id: 5, question: "Kimlik sayfası deftere nasıl tutturulmuştur?", options: ["Esnek Menteşe (Hinge) ile dikişe bağlı", "Doğrudan yapışık", "Zımbalı", "Spiral"], correctAnswer: 0, explanation: "Polikarbonat sayfa esnek menteşe (hinge) vasıtasıyla dikişe bağlanmıştır.", points: 10 },
      { id: 6, question: "Sayfaların kağıt hamurunda hangi koruyucu unsur yer alır?", options: ["Emniyet Filigranı ve Güvenlik Lifleri", "Manyetik tel", "Polimer pencere", "Barkod"], correctAnswer: 0, explanation: "Sayfalarda ışığa tutulduğunda görünen emniyet filigranı ve güvenlik lifleri yer alır.", points: 10 },
      { id: 7, question: "365 nm UV ışık altında kimlik sayfasında hangi güvenlik unsurları parlar?", options: ["Floresan Güvenlik Lifleri ve Özel UV Reaksiyonları", "Sadece beyaz parlama", "Kırmızı tek renk", "UV tepkisi yoktur"], correctAnswer: 0, explanation: "UV ışık altında floresan emniyet lifleri ve görünmez mürekkepler parlama yapar.", points: 10 },
      { id: 8, question: "EdisonTD resmi belge kodu nedir?", options: ["504.TRD.003.S.0", "504.TRD.006.S.0", "504.ALP.014.S.0", "504.NAP.025.S.0"], correctAnswer: 0, explanation: "Model 2017 belgesinin resmi EdisonTD kodu 504.TRD.003.S.0'dır (TRD: Travel Document).", points: 10 },
      { id: 9, question: "Fotoğraf üzerinde yer alan optik güvenlik elemanı nedir?", options: ["OVD Difraktif Güvenlik Cihazı", "Plastik bant", "Kabartma damga", "Gümüş folyo"], correctAnswer: 0, explanation: "Fotoğraf üzerinde renk ve desen değiştiren OVD difraktif güvenlik elemanı yer alır.", points: 10 },
      { id: 10, question: "MRZ bandı hangi ICAO standardındadır?", options: ["ICAO 9303 TD3 (2 Satır x 44 Karakter)", "TD1 (3 Satır)", "TD2 (2x36)", "Barkod"], correctAnswer: 0, explanation: "Standart ID-3 pasaport veri sayfalarında TD3 (2 satır 44 karakter) MRZ formatı kullanılır.", points: 10 }
    ]
  }
];

function generateEgitimHtml(doc) {
  return `<!DOCTYPE html>
<html lang="tr">
<head>
  <meta charset="UTF-8">
  <title>Belçika ${doc.docType} (${doc.model}) - Güvenlik ve İnceleme Rehberi</title>
  <style>
    body { font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Arial, sans-serif; line-height: 1.6; color: #1e293b; background: #f8fafc; margin: 0; padding: 24px; }
    .container { max-width: 1080px; margin: 0 auto; background: #ffffff; border-radius: 12px; box-shadow: 0 4px 16px rgba(0,0,0,0.06); padding: 36px; }
    .header-badge { display: inline-block; background: #b91c1c; color: #ffffff; padding: 4px 12px; border-radius: 20px; font-size: 13px; font-weight: 600; text-transform: uppercase; margin-bottom: 12px; }
    h1 { margin: 0 0 8px 0; color: #0f172a; font-size: 28px; font-weight: 700; }
    .subtitle { color: #64748b; font-size: 16px; margin-bottom: 24px; }
    .spec-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(220px, 1fr)); gap: 16px; margin-bottom: 32px; background: #f1f5f9; padding: 20px; border-radius: 8px; }
    .spec-item { font-size: 14px; }
    .spec-label { font-weight: 600; color: #475569; display: block; }
    .spec-val { color: #0f172a; font-weight: 500; font-size: 15px; }
    .section-title { font-size: 20px; font-weight: 700; color: #0f172a; border-left: 4px solid #b91c1c; padding-left: 12px; margin: 32px 0 16px 0; }
    .feature-list { list-style: none; padding: 0; margin: 0; }
    .feature-list li { margin-bottom: 12px; padding-left: 28px; position: relative; font-size: 14px; }
    .feature-list li::before { content: "✓"; position: absolute; left: 0; color: #b91c1c; font-weight: bold; }
    .alert-box { background: #fef2f2; border: 1px solid #fecaca; border-radius: 8px; padding: 16px; margin: 24px 0; color: #991b1b; font-size: 14px; }
  </style>
</head>
<body>
<div class="container">
  <div class="header-badge">EdisonTD #${doc.id} • Resmi Adli İnceleme Rehberi</div>
  <h1>Belçika ${doc.docType} (${doc.model})</h1>
  <div class="subtitle">Royaume de Belgique • Koninkrijk België • Belge Kodu: ${doc.docCode}</div>

  <div class="spec-grid">
    <div class="spec-item"><span class="spec-label">Ülke / Kod</span><span class="spec-val">Belçika (BEL)</span></div>
    <div class="spec-item"><span class="spec-label">Belge Türü</span><span class="spec-val">${doc.docType}</span></div>
    <div class="spec-item"><span class="spec-label">Model Serisi</span><span class="spec-val">${doc.model}</span></div>
    <div class="spec-item"><span class="spec-label">Resmi Belge Kodu</span><span class="spec-val">${doc.docCode}</span></div>
  </div>

  <div class="section-title">1. Temel Güvenlik Unsurları ve Adli Kontrol Noktaları</div>
  <ul class="feature-list">
    <li><strong>Kişiselleştirme ve Güvenlik:</strong> Yüksek güvenlikli polikarbonat katman içine entegre edilmiş dijital ve lazer baskı, ICAO standartlarında MRZ bandı.</li>
    <li><strong>Optik Değişken Elemanlar (OVD):</strong> Bakış açısına göre renk ve kinegram deseni değiştiren diffraktif optik emniyet elemanı.</li>
    <li><strong>365 nm UV Floresan Reaksiyonu:</strong> UV ışık altında parlama yapan görünmez floresan emniyet mürekkepleri ve lifler.</li>
    <li><strong>Adli Muayene:</strong> Dikiş iplik yapısı, filigran detayları ve mikrobaskı çizgileri orijinallik tespitinde esastır.</li>
  </ul>

  <div class="alert-box">
    <strong>Hudut Muayene Protokolü:</strong> İncelemede öncelikle kapak rengi/deseni, dikiş iplik bütünlüğü, OVD optik yansımaları ve 365 nm UV ışık altındaki floresan tepkileri kontrol edilmelidir.
  </div>
</div>
</body>
</html>`;
}

function getRegionsForDoc(doc) {
  if (doc.isCard) {
    return [
      { regionType: 0, regionTypeName: 'Photo', customRegionName: 'Biyometrik Renkli Portre ve OVD Güvenlik Elemanı', x: 100, y: 250, width: 550, height: 750 },
      { regionType: 1, regionTypeName: 'PassportNumber', customRegionName: 'Kimlik Kartı / Belge Numarası', x: 1300, y: 150, width: 650, height: 150 },
      { regionType: 2, regionTypeName: 'BirthDate', customRegionName: 'Doğum Tarihi (Date of Birth)', x: 750, y: 550, width: 500, height: 90 },
      { regionType: 3, regionTypeName: 'ExpiryDate', customRegionName: 'Son Geçerlilik Tarihi (Date of Expiry)', x: 750, y: 880, width: 500, height: 90 },
      { regionType: 5, regionTypeName: 'MrzLine', customRegionName: 'ICAO 9303 TD1 3-Satırlı MRZ Alanı (Arka Yüz)', x: 80, y: 1000, width: 1940, height: 280 },
      { regionType: 7, regionTypeName: 'Custom', customRegionName: 'Biyometrik Çip ve Optik Değişken Eleman (OVD)', x: 1350, y: 450, width: 600, height: 450 }
    ];
  } else if (doc.id === 8881) {
    return [
      { regionType: 1, regionTypeName: 'PassportNumber', customRegionName: 'Vize Numarası (Sağ Üst Bölge)', x: 1350, y: 120, width: 600, height: 120 },
      { regionType: 2, regionTypeName: 'BirthDate', customRegionName: 'Hamili Bilgileri Alanı (Ad, Soyad, Pasaport No)', x: 250, y: 480, width: 900, height: 120 },
      { regionType: 3, regionTypeName: 'ExpiryDate', customRegionName: 'Vize Geçerlilik Bitiş Tarihi', x: 900, y: 300, width: 550, height: 120 },
      { regionType: 5, regionTypeName: 'MrzLine', customRegionName: 'ICAO 9303 Formatlı 2 Satırlı Vize MRZ Alanı', x: 80, y: 1200, width: 1940, height: 260 },
      { regionType: 7, regionTypeName: 'Custom', customRegionName: 'Optik Değişken Kinegram Güvenlik Cihazı', x: 1450, y: 350, width: 550, height: 750 },
      { regionType: 7, regionTypeName: 'Custom', customRegionName: 'Floresan Güvenlik Lifleri (Mavi/Kırmızı/Yeşil)', x: 200, y: 200, width: 1500, height: 900 }
    ];
  } else {
    // Booklets / Passports
    return [
      { regionType: 0, regionTypeName: 'Photo', customRegionName: 'Biyometrik Portre ve OVD Güvenlik Elemanı', x: 120, y: 350, width: 520, height: 710 },
      { regionType: 1, regionTypeName: 'PassportNumber', customRegionName: 'Pasaport Numarası (Sağ Üst Bölge)', x: 1350, y: 120, width: 580, height: 120 },
      { regionType: 2, regionTypeName: 'BirthDate', customRegionName: 'Doğum Tarihi (Date of Birth)', x: 700, y: 620, width: 500, height: 80 },
      { regionType: 3, regionTypeName: 'ExpiryDate', customRegionName: 'Son Geçerlilik Tarihi (Date of Expiry)', x: 700, y: 960, width: 500, height: 80 },
      { regionType: 4, regionTypeName: 'SewingThread', customRegionName: 'Cilt Dikiş İpliği ve Polikarbonat Menteşe (Hinge)', x: 10, y: 20, width: 80, height: 1400 },
      { regionType: 5, regionTypeName: 'MrzLine', customRegionName: 'ICAO 9303 TD3 2-Satırlı Makine Okunabilir Alan (MRZ Bandı)', x: 60, y: 1150, width: 1960, height: 260 },
      { regionType: 7, regionTypeName: 'Custom', customRegionName: 'Vize Sayfaları Emniyet Filigranı', x: 700, y: 250, width: 700, height: 600 }
    ];
  }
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
    packageTitle: `Belçika ${doc.docType} (${doc.model}) Belge İnceleme ve Güvenlik Eğitimi`,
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
    courseKey: `course-bel-${docId}`,
    courseTitle: `Belçika ${doc.docType} (${doc.model}) Güvenlik ve Belge İnceleme Eğitimi`,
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
      examKey: `exam-bel-${docId}`,
      courseKey: `course-bel-${docId}`,
      title: `Belçika ${doc.docType} (${doc.model}) Uzmanlık Değerlendirme Sınavı`,
      description: `${doc.docCode} kodlu Belçika belgesinin teknik parametrelerini, dikiş/kart yapısını, OVD ve UV özelliklerini ölçen 10 soruluk değerlendirme sınavı.`,
      durationMinutes: 15,
      passingScore: 70,
      isActive: true
    }
  ];
  fs.writeFileSync(path.join(buildCezaDir, 'exam.json'), JSON.stringify(cezaExam, null, 2), 'utf8');

  const cezaContents = [
    {
      sourceId: null,
      contentKey: `content-bel-${docId}-guide-html`,
      courseKey: `course-bel-${docId}`,
      contentType: "HTML",
      contentTitle: `Belçika ${doc.docType} - Kapsamlı Belge Güvenlik Rehberi`,
      contentDescription: `${doc.docType} için detaylı adli güvenlik unsurları rehberi.`,
      fileName: "images/egitim.html",
      sortOrder: 1
    }
  ];

  files.forEach((f, idx) => {
    cezaContents.push({
      sourceId: null,
      contentKey: `content-bel-${docId}-img-${idx + 1}`,
      courseKey: `course-bel-${docId}`,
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
    examKey: `exam-bel-${docId}`
  }));
  fs.writeFileSync(path.join(buildCezaDir, 'questions.json'), JSON.stringify(questionsWithKeys, null, 2), 'utf8');

  // 3. Sahtecilik Referans Belge Paketi (.refpkg) JSON Dosyaları
  const regions = getRegionsForDoc(doc);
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
    regions: regions
  };
  fs.writeFileSync(path.join(buildRefDir, 'manifest.json'), JSON.stringify(refManifest, null, 2), 'utf8');
  fs.writeFileSync(path.join(buildRefDir, 'regions.json'), JSON.stringify(regions, null, 2), 'utf8');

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
-- EdisonTD #${docId} - Belçika ${doc.docType} (${doc.model}) Veritabanı Kayıt Betiği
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
    PRINT N'ReferenceDocuments: ${docId} nolu Belçika belgesi başarıyla eklendi.';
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
    PRINT N'ReferenceDocuments: ${docId} nolu Belçika belgesi güncellendi.';
END

-- 2. Adli İnceleme Bölgelerini (DocumentRegions) Yenile
DELETE FROM DocumentRegions WHERE ReferenceDocumentId = ${doc.id};

`;

  regions.forEach((reg) => {
    sql += `INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (${doc.id}, ${reg.regionType}, N'${reg.customRegionName.replace(/'/g, "''")}', ${reg.x}, ${reg.y}, ${reg.width}, ${reg.height});
`;
  });

  sql += `
PRINT N'DocumentRegions: ${docId} için ${regions.length} adet adli güvenlik bölgesi tanımlandı.';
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

console.log('\n=== BELÇİKA 15 ADET BELGE PAKETLEME VE DAĞITIM İŞLEMİ TAMAMLANDI ===');
