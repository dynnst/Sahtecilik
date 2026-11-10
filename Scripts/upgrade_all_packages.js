const fs = require('fs');
const path = require('path');
const { execSync } = require('child_process');

console.log('=== TÜM ÖNCEKİ REFERANS BELGE PAKETLERİNİ GÜNCELLEME BAŞLATILDI ===\n');

const repoDir = path.resolve(__dirname, '..');
const desktopSahtecilikDir = 'C:\\Users\\fb\\Desktop\\SAHTECİLİK PAKETLER';
const offlineRefDir = path.join(repoDir, 'Sahtecilik', 'App_Data', 'OfflineReferenceImages');
const repoPackagesDir = path.join(repoDir, 'Scripts', 'packages');

[desktopSahtecilikDir, offlineRefDir, repoPackagesDir].forEach(d => {
  if (!fs.existsSync(d)) fs.mkdirSync(d, { recursive: true });
});

// 31 Dokümanın tanımı
const documents = [
  // ===================== AVUSTURYA =====================
  {
    id: 9637,
    dbIds: [7034],
    country: 'Avusturya',
    docType: 'Ulusal Biyometrik Pasaport',
    docCode: '503.NAP.013.S.0',
    model: 'Model 2023 (34 Sayfa)',
    refPkgName: 'CEZAM_RefPkg_Avusturya_Biyometrik_Pasaport_9637.refpkg',
    spectralMap: {
      'vis.jpg': '05-personalisation.jpg',
      'uv.jpg': '11-uv-reaction-identity-page-card-front-.jpg',
      'ir.jpg': '10-image-security-1-.jpg',
      'watermark.jpg': '08-watermark-1-.jpg',
      'microprint.jpg': '12-security-feature-1-.jpg'
    },
    extraImages: [
      { file: '01-cover.jpg', type: 12, typeName: 'Cover', title: 'Pasaport Dış Kapağı', desc: 'Bordo polimer kapak üzeri altın yaldız Avusturya kartalı', angle: null },
      { file: '02-cover.jpg', type: 13, typeName: 'Back', title: 'Pasaport Arka Kapağı', desc: 'Arka kapak dış yüzeyi', angle: null },
      { file: '03-front-endpaper.jpg', type: 99, typeName: 'Other', title: 'Ön Kapak İçi (Front Endpaper)', desc: 'Tarihsel motifli ön kapak içi güvenlik zemini', angle: null },
      { file: '04-rear-endpaper.jpg', type: 13, typeName: 'Back', title: 'Arka Kapak İçi (Rear Endpaper)', desc: 'Arka kapak içi güvenlik desenleri', angle: null },
      { file: '06-authorization-method.jpg', type: 99, typeName: 'Other', title: 'Yetki ve Makam Sayfası', desc: 'Düzenleyen yetkili makam ve imza sayfası', angle: null },
      { file: '07-binding.jpg', type: 14, typeName: 'Binding', title: 'Cilt Dikiş İpliği (3 Renkli)', desc: 'Mavi, pembe ve beyaz üç renkli floresan emniyet dikişi', angle: null },
      { file: '09-image-of-bearer-1-.jpg', type: 99, typeName: 'Other', title: 'Hamili Fotoğrafı Detayı', desc: 'Biyometrik lazer portre ve optik değişken eleman', angle: null },
      { file: 'cover_austria_historical.jpg', type: 12, typeName: 'Cover', title: 'Tarihsel Kapak ve Arma', desc: 'Avusturya federal devlet arması detayı', angle: null }
    ]
  },
  {
    id: 9306,
    dbIds: [7038],
    country: 'Avusturya',
    docType: 'Ulusal Kimlik Kartı',
    docCode: '503.IDC.009.S.0',
    model: 'Model 2021 (ID-1 Format)',
    refPkgName: 'CEZAM_RefPkg_Avusturya_Kimlik_Karti_9306.refpkg',
    spectralMap: {
      'vis.jpg': '01-front.jpg',
      'uv.jpg': '07-uv_reaction_front.jpg',
      'ir.jpg': '05-substrate_security_polymer_1_.jpg',
      'watermark.jpg': '04-validity_details_of_described_document.jpg',
      'microprint.jpg': '06-image_of_bearer_1_.jpg'
    },
    extraImages: [
      { file: '02-back.jpg', type: 13, typeName: 'Back', title: 'Kimlik Kartı Arka Yüz (Back / MRZ)', desc: '3-satırlı ICAO TD1 MRZ alanı ve kabartma desenler', angle: null },
      { file: '03-personalisation.jpg', type: 99, typeName: 'Other', title: 'Kişiselleştirme ve Portre Alanı', desc: 'Lazer kazıma portre ve şeffaf pencere', angle: null },
      { file: '08-uv_reaction_back.jpg', type: 1, typeName: 'Uv365', title: 'Arka Yüz UV Emisyonu (365 nm)', desc: 'Arka yüzde çift renkli UV floresan emisyonu', angle: '365 nm' }
    ]
  },

  // ===================== AZERBAYCAN =====================
  {
    id: 9797,
    dbIds: [7039, 7047],
    country: 'Azerbaycan',
    docType: 'Ulusal Biyometrik Pasaport',
    docCode: '558.NAP.006.S.0',
    model: 'Model 2024 (50 Sayfa)',
    refPkgName: 'CEZAM_RefPkg_Azerbaycan_Biyometrik_Pasaport_9797.refpkg',
    spectralMap: {
      'vis.jpg': '03-personalisation.jpg',
      'uv.jpg': '08-uv_reaction_identity_page_card_front_.jpg',
      'ir.jpg': '07-image_security_1_.jpg',
      'watermark.jpg': '05-watermark_1_.jpg',
      'microprint.jpg': '06-image_of_bearer_1_.jpg'
    },
    extraImages: [
      { file: '01-cover.jpg', type: 12, typeName: 'Cover', title: 'Pasaport Dış Kapağı', desc: 'Koyu yeşil kapak üzeri altın yaldız Azerbaycan arması', angle: null },
      { file: '02-front_endpaper.jpg', type: 99, typeName: 'Other', title: 'Ön Kapak İçi (Front Endpaper)', desc: 'Bakü mimarisi temalı güvenlik zemini', angle: null },
      { file: '04-binding.jpg', type: 14, typeName: 'Binding', title: 'Cilt Dikiş İpliği', desc: 'Tek renk beyaz dikiş ipliği ve menteşe bağı', angle: null },
      { file: '09-security_feature_7_.jpg', type: 99, typeName: 'Other', title: 'Sayfa 50 Barkod Alanı', desc: 'Pasaport son sayfası barkod ve güvenlik unsuru', angle: null },
      { file: '10-security_feature_8_.jpg', type: 99, typeName: 'Other', title: 'Vize Sayfaları Tasarımı', desc: 'Azerbaycan tarihi anıtları temalı vize sayfaları', angle: null },
      { file: '11-security_feature_9_.jpg', type: 99, typeName: 'Other', title: 'Menteşe ve Dikiş Yapısı', desc: 'Polikarbonat sayfa menteşe bağlantı ayrıntısı', angle: null },
      { file: '12-security_feature_10_.jpg', type: 13, typeName: 'Back', title: 'Arka Kapak İçi', desc: 'Arka kapak içi güvenlik desenleri', angle: null }
    ]
  },
  {
    id: 7488,
    dbIds: [7040],
    country: 'Azerbaycan',
    docType: 'Diplomatik Pasaport',
    docCode: '558.DIP.004.S.0',
    model: 'Model 004 (50 Sayfa)',
    refPkgName: 'CEZAM_RefPkg_Azerbaycan_Diplomatik_Pasaport_7488.refpkg',
    spectralMap: {
      'vis.jpg': '03-biographical_data.jpg',
      'uv.jpg': '07-uv_reaction_identity_page_card.jpg',
      'ir.jpg': '08-security_features.jpg',
      'watermark.jpg': '05-watermark.jpg',
      'microprint.jpg': '06-image_of_bearer.jpg'
    },
    extraImages: [
      { file: '01-cover.jpg', type: 12, typeName: 'Cover', title: 'Diplomatik Pasaport Dış Kapağı', desc: 'Koyu kırmızı kapak ve altın varak diplomatik baskı', angle: null },
      { file: '02-front_endpaper.jpg', type: 99, typeName: 'Other', title: 'Ön Kapak İçi', desc: 'Güvenlik desenli ön kapak içi', angle: null },
      { file: '04-binding.jpg', type: 14, typeName: 'Binding', title: 'Cilt Dikiş İpliği', desc: 'Diplomatik seriye özel dikiş ipliği', angle: null }
    ]
  },

  // ===================== BELARUS =====================
  {
    id: 9271,
    dbIds: [7046],
    country: 'Belarus',
    docType: 'Ulusal Biyometrik Pasaport',
    docCode: '541.NAP.004.S.0',
    model: 'Model 2021 (32 Sayfa)',
    refPkgName: 'CEZAM_RefPkg_Belarus_Ulusal_Pasaport_9271.refpkg',
    spectralMap: {
      'vis.jpg': '03-personalisation.jpg',
      'uv.jpg': '08-uv_reaction_identity_page_card_front_.jpg',
      'ir.jpg': '05-substrate_1.jpg',
      'watermark.jpg': '06-laminate.jpg',
      'microprint.jpg': '07-image_of_bearer_1_.jpg'
    },
    extraImages: [
      { file: '01-cover.jpg', type: 12, typeName: 'Cover', title: 'Pasaport Dış Kapağı', desc: 'Koyu mavi kapak üzeri altın yaldız Belarus arması', angle: null },
      { file: '02-front_endpaper.jpg', type: 99, typeName: 'Other', title: 'Ön Kapak İçi', desc: 'Geleneksel motifli ön kapak içi', angle: null },
      { file: '04-binding.jpg', type: 14, typeName: 'Binding', title: 'Cilt Dikiş İpliği (3 Renkli)', desc: 'Yeşil, kırmızı ve beyaz üç renkli dikiş ipliği', angle: null }
    ]
  },
  {
    id: 9273,
    dbIds: [7044],
    country: 'Belarus',
    docType: 'Diplomatik Pasaport',
    docCode: '541.DIP.004.S.0',
    model: 'Model 2021 (32 Sayfa)',
    refPkgName: 'CEZAM_RefPkg_Belarus_Diplomatik_Pasaport_9273.refpkg',
    spectralMap: {
      'vis.jpg': '03-personalisation.jpg',
      'uv.jpg': '08-uv_reaction_identity_page_card_front_.jpg',
      'ir.jpg': '07-image_security_1_.jpg',
      'watermark.jpg': '05-watermark_1_.jpg',
      'microprint.jpg': '06-image_of_bearer_1_.jpg'
    },
    extraImages: [
      { file: '01-cover.jpg', type: 12, typeName: 'Cover', title: 'Diplomatik Pasaport Dış Kapağı', desc: 'Koyu yeşil kapak üzeri altın yaldız diplomatik arma', angle: null },
      { file: '02-front_endpaper.jpg', type: 99, typeName: 'Other', title: 'Ön Kapak İçi', desc: 'Diplomatik güvenlik desenli ön kapak içi', angle: null },
      { file: '04-binding.jpg', type: 14, typeName: 'Binding', title: 'Cilt Dikiş İpliği', desc: 'Üç renkli emniyet dikiş ipliği', angle: null }
    ]
  },
  {
    id: 9274,
    dbIds: [7045],
    country: 'Belarus',
    docType: 'Kimlik Kartı',
    docCode: '541.IDC.001.S.0',
    model: 'Model 2021 (ID-1 Format)',
    refPkgName: 'CEZAM_RefPkg_Belarus_Kimlik_Karti_9274.refpkg',
    spectralMap: {
      'vis.jpg': '01-front.jpg',
      'uv.jpg': '07-uv_reaction_front.jpg',
      'ir.jpg': '06-image_security_1_.jpg',
      'watermark.jpg': '04-authorization_method.jpg',
      'microprint.jpg': '05-image_of_bearer_1_.jpg'
    },
    extraImages: [
      { file: '02-back.jpg', type: 13, typeName: 'Back', title: 'Kimlik Kartı Arka Yüz (TD1 MRZ)', desc: '3 satırlı ICAO TD1 MRZ alanı ve çip temas noktaları', angle: null },
      { file: '03-personalisation.jpg', type: 99, typeName: 'Other', title: 'Kişiselleştirme Portresi', desc: 'Biyometrik lazer/renkli portre', angle: null },
      { file: '08-uv_reaction_back.jpg', type: 1, typeName: 'Uv365', title: 'Arka Yüz UV Emisyonu', desc: 'Arka yüzde çift renkli UV floresan emisyonu', angle: '365 nm' }
    ]
  },
  {
    id: 9280,
    dbIds: [7041],
    country: 'Belarus',
    docType: 'Seyahat Belgesi',
    docCode: '541.TRD.002.S.0',
    model: 'Model 2021 (32 Sayfa)',
    refPkgName: 'CEZAM_RefPkg_Belarus_Seyahat_Belgesi_9280.refpkg',
    spectralMap: {
      'vis.jpg': '03-personalisation.jpg',
      'uv.jpg': '08-uv_reaction_identity_page_card_front_.jpg',
      'ir.jpg': '04-validity_details_of_described_document.jpg',
      'watermark.jpg': '06-watermark_1_.jpg',
      'microprint.jpg': '07-image_of_bearer_1_.jpg'
    },
    extraImages: [
      { file: '01-cover.jpg', type: 12, typeName: 'Cover', title: 'Seyahat Belgesi Dış Kapağı', desc: 'Koyu kahverengi kapak üzeri altın yaldız baskı', angle: null },
      { file: '02-front_endpaper.jpg', type: 99, typeName: 'Other', title: 'Ön Kapak İçi', desc: 'Güvenlik desenli ön kapak içi', angle: null },
      { file: '05-binding.jpg', type: 14, typeName: 'Binding', title: 'Cilt Dikiş İpliği', desc: 'Üç renkli güvenlik dikiş ipliği', angle: null }
    ]
  },
  {
    id: 5700,
    dbIds: [7042],
    country: 'Belarus',
    docType: 'Vize Etiketi',
    docCode: '541.VSA.001.S.0',
    model: 'Model 001',
    refPkgName: 'CEZAM_RefPkg_Belarus_Vize_Etiketi_5700.refpkg',
    spectralMap: {
      'vis.jpg': '01-front.jpg',
      'uv.jpg': '04-uv_reactions.jpg',
      'ir.jpg': '02-biographical_data.jpg',
      'watermark.jpg': '03-watermark.jpg',
      'microprint.jpg': '02-biographical_data.jpg'
    },
    extraImages: []
  },
  {
    id: 9284,
    dbIds: [7043],
    country: 'Belarus',
    docType: 'Yabancılar Seyahat Belgesi',
    docCode: '541.ALP.003.S.0',
    model: 'Model 2021 (32 Sayfa)',
    refPkgName: 'CEZAM_RefPkg_Belarus_Yabancilar_Seyahat_Belgesi_9284.refpkg',
    spectralMap: {
      'vis.jpg': '03-personalisation.jpg',
      'uv.jpg': '08-uv_reaction_identity_page_card_front_.jpg',
      'ir.jpg': '07-image_security_1_.jpg',
      'watermark.jpg': '05-watermark_1_.jpg',
      'microprint.jpg': '06-image_of_bearer_1_.jpg'
    },
    extraImages: [
      { file: '01-cover.jpg', type: 12, typeName: 'Cover', title: 'Yabancılar Seyahat Belgesi Dış Kapağı', desc: 'Koyu yeşil kapak üzeri altın yaldız baskı', angle: null },
      { file: '02-front_endpaper.jpg', type: 99, typeName: 'Other', title: 'Ön Kapak İçi', desc: 'Güvenlik desenli ön kapak içi', angle: null },
      { file: '04-binding.jpg', type: 14, typeName: 'Binding', title: 'Cilt Dikiş İpliği', desc: 'Üç renkli dikiş ipliği', angle: null }
    ]
  },

  // ===================== BELÇİKA =====================
  {
    id: 9328,
    dbIds: [7065],
    country: 'Belçika',
    docType: 'Ulusal Biyometrik Pasaport (66 Sayfa)',
    docCode: '504.NAP.026.S.0',
    model: '026 - Model 2022 (66 Sayfa)',
    refPkgName: 'CEZAM_RefPkg_Belcika_Ulusal_Pasaport_66s_9328.refpkg',
    spectralMap: {
      'vis.jpg': '03-personalisation.jpg',
      'uv.jpg': '08-uv_reaction_identity_page_card_front_.jpg',
      'ir.jpg': '04-binding.jpg',
      'watermark.jpg': '05-watermark_1_.jpg',
      'microprint.jpg': '06-image_of_bearer_1_.jpg'
    },
    extraImages: [
      { file: '01-cover.jpg', type: 12, typeName: 'Cover', title: 'Pasaport Dış Kapağı', desc: 'Bordo sentetik kapak üzeri altın yaldız Belçika arması', angle: null },
      { file: '02-front_endpaper.jpg', type: 99, typeName: 'Other', title: 'Ön Kapak İçi (Front Endpaper)', desc: 'Çizgi roman motifli ön kapak içi güvenlik zemini', angle: null },
      { file: '07-image_security_1_.jpg', type: 11, typeName: 'OvdAngle', title: 'OVD Difraktif Güvenlik Elemanı', desc: 'Fotoğraf üzerinde renk değiştiren difraktif OVD', angle: 'Açılı Işık' }
    ]
  },
  {
    id: 9310,
    dbIds: [7063, 7064],
    country: 'Belçika',
    docType: 'Ulusal Biyometrik Pasaport (34 Sayfa)',
    docCode: '504.NAP.025.S.0',
    model: '025 - Model 2022 (34 Sayfa)',
    refPkgName: 'CEZAM_RefPkg_Belcika_Ulusal_Pasaport_34s_9310.refpkg',
    spectralMap: {
      'vis.jpg': '03-personalisation.jpg',
      'uv.jpg': '08-uv_reaction_identity_page_card_front_.jpg',
      'ir.jpg': '04-binding.jpg',
      'watermark.jpg': '05-watermark_1_.jpg',
      'microprint.jpg': '06-image_of_bearer_1_.jpg'
    },
    extraImages: [
      { file: '01-cover.jpg', type: 12, typeName: 'Cover', title: 'Pasaport Dış Kapağı', desc: 'Bordo sentetik kapak üzeri altın yaldız baskı', angle: null },
      { file: '02-front_endpaper.jpg', type: 99, typeName: 'Other', title: 'Ön Kapak İçi (Front Endpaper)', desc: 'Çizgi roman motifli ön kapak içi', angle: null },
      { file: '07-image_security_1_.jpg', type: 11, typeName: 'OvdAngle', title: 'OVD Difraktif Güvenlik Elemanı', desc: 'Fotoğraf üzeri değişken renkli optik güvenlik elemanı', angle: 'Açılı Işık' }
    ]
  },
  {
    id: 9354,
    dbIds: [7061, 7062],
    country: 'Belçika',
    docType: 'Kimlik Kartı (Almanca)',
    docCode: '504.IDC.025.S.0',
    model: 'Model 2021 (Almanca)',
    refPkgName: 'CEZAM_RefPkg_Belcika_Kimlik_Karti_Almanca_9354.refpkg',
    spectralMap: {
      'vis.jpg': '01-front.jpg',
      'uv.jpg': '07-uv_reaction_front.jpg',
      'ir.jpg': '05-substrate_security_polymer_1_.jpg',
      'watermark.jpg': '04-validity_details_of_described_document.jpg',
      'microprint.jpg': '06-image_of_bearer_1_.jpg'
    },
    extraImages: [
      { file: '02-back.jpg', type: 13, typeName: 'Back', title: 'Kimlik Kartı Arka Yüz (Back / MRZ)', desc: '3-satırlı ICAO TD1 MRZ alanı ve temaslı çip', angle: null },
      { file: '03-personalisation.jpg', type: 99, typeName: 'Other', title: 'Kişiselleştirme Alanı', desc: 'Lazer kazıma portre ve kişisel veriler', angle: null },
      { file: '08-uv_reaction_back.jpg', type: 1, typeName: 'Uv365', title: 'Arka Yüz UV Emisyonu', desc: 'Kart arkasında sarı/yeşil floresan güvenlik deseni', angle: '365 nm' }
    ]
  },
  {
    id: 9343,
    dbIds: [7060],
    country: 'Belçika',
    docType: 'Kimlik Kartı (Fransızca)',
    docCode: '504.IDC.024.S.0',
    model: 'Model 2021 (Fransızca)',
    refPkgName: 'CEZAM_RefPkg_Belcika_Kimlik_Karti_Fransizca_9343.refpkg',
    spectralMap: {
      'vis.jpg': '01-front.jpg',
      'uv.jpg': '07-uv_reaction_front.jpg',
      'ir.jpg': '05-substrate_security_polymer_1_.jpg',
      'watermark.jpg': '04-validity_details_of_described_document.jpg',
      'microprint.jpg': '06-image_of_bearer_1_.jpg'
    },
    extraImages: [
      { file: '02-back.jpg', type: 13, typeName: 'Back', title: 'Kimlik Kartı Arka Yüz (Back / MRZ)', desc: 'Fransızca seri arka yüz 3 satırlı TD1 MRZ', angle: null },
      { file: '03-personalisation.jpg', type: 99, typeName: 'Other', title: 'Kişiselleştirme Alanı', desc: 'Entegre renkli biyometrik portre', angle: null },
      { file: '08-uv_reaction_back.jpg', type: 1, typeName: 'Uv365', title: 'Arka Yüz UV Emisyonu', desc: 'Arka yüz floresan emisyon deseni', angle: '365 nm' }
    ]
  },
  {
    id: 9342,
    dbIds: [7059],
    country: 'Belçika',
    docType: 'Kimlik Kartı (Hollandaca)',
    docCode: '504.IDC.023.S.0',
    model: 'Model 2021 (Hollandaca)',
    refPkgName: 'CEZAM_RefPkg_Belcika_Kimlik_Karti_Hollandaca_9342.refpkg',
    spectralMap: {
      'vis.jpg': '01-front.jpg',
      'uv.jpg': '07-uv_reaction_front.jpg',
      'ir.jpg': '05-substrate_security_polymer_1_.jpg',
      'watermark.jpg': '04-validity_details_of_described_document.jpg',
      'microprint.jpg': '06-image_of_bearer_1_.jpg'
    },
    extraImages: [
      { file: '02-back.jpg', type: 13, typeName: 'Back', title: 'Kimlik Kartı Arka Yüz (Back / MRZ)', desc: 'Hollandaca seri arka yüz 3 satırlı TD1 MRZ', angle: null },
      { file: '03-personalisation.jpg', type: 99, typeName: 'Other', title: 'Kişiselleştirme Alanı', desc: 'Entegre lazer portre alanı', angle: null },
      { file: '08-uv_reaction_back.jpg', type: 1, typeName: 'Uv365', title: 'Arka Yüz UV Emisyonu', desc: 'Arka yüz floresan emisyon deseni', angle: '365 nm' }
    ]
  },
  {
    id: 9335,
    dbIds: [7058],
    country: 'Belçika',
    docType: 'Diplomatik Pasaport',
    docCode: '504.DIP.009.S.0',
    model: 'Model 2022',
    refPkgName: 'CEZAM_RefPkg_Belcika_Diplomatik_Pasaport_9335.refpkg',
    spectralMap: {
      'vis.jpg': '03-personalisation.jpg',
      'uv.jpg': '08-uv_reaction_identity_page_card_front_.jpg',
      'ir.jpg': '04-binding.jpg',
      'watermark.jpg': '05-watermark_1_.jpg',
      'microprint.jpg': '06-image_of_bearer_1_.jpg'
    },
    extraImages: [
      { file: '01-cover.jpg', type: 12, typeName: 'Cover', title: 'Diplomatik Pasaport Dış Kapağı', desc: 'Bordo kapak üzeri Passeport Diplomatique altın varak baskı', angle: null },
      { file: '02-front_endpaper.jpg', type: 99, typeName: 'Other', title: 'Ön Kapak İçi', desc: 'Diplomatik seri güvenlik desenli ön kapak içi', angle: null },
      { file: '07-image_security_1_.jpg', type: 11, typeName: 'OvdAngle', title: 'OVD Difraktif Güvenlik Elemanı', desc: 'Fotoğraf üzerinde renk değiştiren difraktif OVD', angle: 'Açılı Işık' }
    ]
  },
  {
    id: 9347,
    dbIds: [7057],
    country: 'Belçika',
    docType: 'Mülteci Seyahat Belgesi',
    docCode: '504.REF.006.S.0',
    model: 'Model 2022',
    refPkgName: 'CEZAM_RefPkg_Belcika_Multeci_Seyahat_Belgesi_9347.refpkg',
    spectralMap: {
      'vis.jpg': '03-personalisation.jpg',
      'uv.jpg': '08-uv_reaction_identity_page_card_front_.jpg',
      'ir.jpg': '04-binding.jpg',
      'watermark.jpg': '05-watermark_1_.jpg',
      'microprint.jpg': '06-image_of_bearer_1_.jpg'
    },
    extraImages: [
      { file: '01-cover.jpg', type: 12, typeName: 'Cover', title: 'Mülteci Belgesi Dış Kapağı', desc: 'Mavi kapak üzeri iki çapraz çizgi (Titre de Voyage)', angle: null },
      { file: '02-front_endpaper.jpg', type: 99, typeName: 'Other', title: 'Ön Kapak İçi', desc: 'Mülteci seyahat belgesi ön kapak içi', angle: null },
      { file: '07-image_security_1_.jpg', type: 11, typeName: 'OvdAngle', title: 'OVD Difraktif Güvenlik Elemanı', desc: 'Fotoğraf üzeri optik değişken eleman', angle: 'Açılı Işık' }
    ]
  },
  {
    id: 9345,
    dbIds: [7056],
    country: 'Belçika',
    docType: 'Yabancılar Seyahat Belgesi',
    docCode: '504.ALP.009.S.0',
    model: 'Model 2022',
    refPkgName: 'CEZAM_RefPkg_Belcika_Yabancilar_Seyahat_Belgesi_9345.refpkg',
    spectralMap: {
      'vis.jpg': '03-personalisation.jpg',
      'uv.jpg': '08-uv_reaction_identity_page_card_front_.jpg',
      'ir.jpg': '04-binding.jpg',
      'watermark.jpg': '05-watermark_1_.jpg',
      'microprint.jpg': '06-image_of_bearer_1_.jpg'
    },
    extraImages: [
      { file: '01-cover.jpg', type: 12, typeName: 'Cover', title: 'Yabancılar Pasaportu Dış Kapağı', desc: 'Koyu mavi kapak üzeri Reisdocument baskısı', angle: null },
      { file: '02-front_endpaper.jpg', type: 99, typeName: 'Other', title: 'Ön Kapak İçi', desc: 'Yabancılar serisi ön kapak içi', angle: null },
      { file: '07-image_security_1_.jpg', type: 11, typeName: 'OvdAngle', title: 'OVD Difraktif Güvenlik Elemanı', desc: 'Fotoğraf üzeri optik değişken eleman', angle: 'Açılı Işık' }
    ]
  },
  {
    id: 9352,
    dbIds: [7055],
    country: 'Belçika',
    docType: 'Geçici / Acil Pasaport',
    docCode: '504.EMP.006.S.0',
    model: 'Model 2022',
    refPkgName: 'CEZAM_RefPkg_Belcika_Gecici_Pasaport_9352.refpkg',
    spectralMap: {
      'vis.jpg': '03-personalisation.jpg',
      'uv.jpg': '08-uv_reaction_identity_page_card_front_.jpg',
      'ir.jpg': '04-binding.jpg',
      'watermark.jpg': '05-watermark_1_.jpg',
      'microprint.jpg': '07-image_of_bearer_1_.jpg'
    },
    extraImages: [
      { file: '01-cover.jpg', type: 12, typeName: 'Cover', title: 'Acil Pasaport Dış Kapağı', desc: 'Koyu yeşil kapak üzeri Passeport Provisoire baskısı', angle: null },
      { file: '02-front_endpaper.jpg', type: 99, typeName: 'Other', title: 'Ön Kapak İçi', desc: 'Güvenlik desenli ön kapak içi', angle: null },
      { file: '06-laminate_1_.jpg', type: 99, typeName: 'Other', title: 'Güvenlik Laminatı', desc: 'Optik güvenlik laminatı ve zemin deseni', angle: null }
    ]
  },
  {
    id: 9319,
    dbIds: [7054],
    country: 'Belçika',
    docType: 'Sürekli İkamet İzni Kartı',
    docCode: '504.RPC.004.S.0',
    model: 'Model 2021',
    refPkgName: 'CEZAM_RefPkg_Belcika_Surekli_Ikamet_Izni_9319.refpkg',
    spectralMap: {
      'vis.jpg': '01-front.jpg',
      'uv.jpg': '07-uv_reaction_front.jpg',
      'ir.jpg': '04-substrate_security_polymer_1_.jpg',
      'watermark.jpg': '03-personalisation.jpg',
      'microprint.jpg': '05-image_of_bearer_1_.jpg'
    },
    extraImages: [
      { file: '02-back.jpg', type: 13, typeName: 'Back', title: 'İkamet Kartı Arka Yüz (TD1 MRZ)', desc: '3-satırlı ICAO TD1 MRZ alanı ve temaslı çip', angle: null },
      { file: '06-image_of_bearer_2_.jpg', type: 99, typeName: 'Other', title: 'Hayalet / İkincil Portre', desc: 'Lazer kazıma gölge portre ve optik pencere', angle: null },
      { file: '08-uv_reaction_back.jpg', type: 1, typeName: 'Uv365', title: 'Arka Yüz UV Emisyonu', desc: 'Arka yüz floresan emisyon deseni', angle: '365 nm' }
    ]
  },
  {
    id: 8881,
    dbIds: [7053],
    country: 'Belçika',
    docType: 'Avrupa Birliği Vize Etiketi',
    docCode: '504.VSA.003.S.0',
    model: 'Model 2019',
    refPkgName: 'CEZAM_RefPkg_Belcika_AB_Vize_Etiketi_8881.refpkg',
    spectralMap: {
      'vis.jpg': '01-front.jpg',
      'uv.jpg': '05-uv_reaction.jpg',
      'ir.jpg': '03-substrate_security_paper_1_.jpg',
      'watermark.jpg': '02-personalisation.jpg',
      'microprint.jpg': '04-image_of_bearer_1_.jpg'
    },
    extraImages: [
      { file: '06-security_feature_1_.jpg', type: 99, typeName: 'Other', title: 'Mikrometin ve Giyos Detayı', desc: 'Optik büyütmeyle mikrobaskı satırları', angle: null },
      { file: '07-security_feature_2_.jpg', type: 99, typeName: 'Other', title: 'Kinegram / OVD Elemanı', desc: 'Çok renkli difraktif kinegram unsuru', angle: 'Açılı Işık' },
      { file: '08-security_feature_4_.jpg', type: 99, typeName: 'Other', title: 'Vize Numarası ve Mürekkep', desc: 'Lazer/mürekkep vize numaralandırma detayı', angle: null }
    ]
  },
  {
    id: 7285,
    dbIds: [7052],
    country: 'Belçika',
    docType: 'Özel Yabancı Kimlik Kartı',
    docCode: '504.IDC.019.S.0',
    model: 'Model 2015',
    refPkgName: 'CEZAM_RefPkg_Belcika_Ozel_Yabanci_Kimlik_7285.refpkg',
    spectralMap: {
      'vis.jpg': '01-front.jpg',
      'uv.jpg': '07-uv_reactions.jpg',
      'ir.jpg': '05-substrate_security_feature.jpg',
      'watermark.jpg': '04-validity_details.jpg',
      'microprint.jpg': '06-photograph.jpg'
    },
    extraImages: [
      { file: '02-back.jpg', type: 13, typeName: 'Back', title: 'Kart Arka Yüz (Back / MRZ)', desc: '3 satırlı TD1 MRZ alanı ve temaslı çip', angle: null },
      { file: '03-biographical_data.jpg', type: 99, typeName: 'Other', title: 'Biyoveri Alanı Detayı', desc: 'Lazer kazıma kişisel veriler', angle: null },
      { file: '08-uv_reactions.jpg', type: 1, typeName: 'Uv365', title: 'Arka Yüz UV Emisyonu', desc: 'Arka yüz floresan güvenlik deseni', angle: '365 nm' }
    ]
  },
  {
    id: 9903,
    dbIds: [7048, 7051],
    country: 'Belçika',
    docType: 'Yabancı İkamet İzni (Model 2022)',
    docCode: '504.RPC.005.S.0',
    model: 'Model 2022 (AB Standart)',
    refPkgName: 'CEZAM_RefPkg_Belcika_Yabanci_Ikamet_Izni_9903.refpkg',
    spectralMap: {
      'vis.jpg': '01-front.jpg',
      'uv.jpg': '09-uv_reaction_front.jpg',
      'ir.jpg': '05-substrate_security_polymer_1_.jpg',
      'watermark.jpg': '04-validity_details_of_described_document.jpg',
      'microprint.jpg': '07-image_of_bearer_1_.jpg'
    },
    extraImages: [
      { file: '02-back.jpg', type: 13, typeName: 'Back', title: 'Kart Arka Yüz (TD1 MRZ)', desc: '3 satırlı ICAO TD1 MRZ alanı ve çip', angle: null },
      { file: '03-personalisation.jpg', type: 99, typeName: 'Other', title: 'Kişiselleştirme Alanı', desc: 'Lazer kazıma portre ve kişisel veriler', angle: null },
      { file: '06-substrate_security_polymer_1_.jpg', type: 99, typeName: 'Other', title: 'Polimer Güvenlik Katmanı', desc: 'Optik şeffaf pencere ve mikrometinler', angle: null },
      { file: '08-image_security_1_.jpg', type: 11, typeName: 'OvdAngle', title: 'OVD Optik Değişken Cihaz', desc: 'Açılı ışık altında renk değiştiren difraktif eleman', angle: 'Açılı Işık' },
      { file: '10-uv_reaction_back.jpg', type: 1, typeName: 'Uv365', title: 'Arka Yüz UV Emisyonu', desc: 'Arka yüz çift renkli UV floresan emisyonu', angle: '365 nm' },
      { file: '11-security_feature_front_1_.jpg', type: 99, typeName: 'Other', title: 'Ön Yüz Güvenlik Detayı (1)', desc: 'Dokunsal kabartma ve pozitif/negatif giyos', angle: null },
      { file: '12-security_feature_front_2_.jpg', type: 99, typeName: 'Other', title: 'Ön Yüz Güvenlik Detayı (2)', desc: 'Holografik emniyet şeridi ve mikroçip', angle: null }
    ]
  },
  {
    id: 8915,
    dbIds: [7050],
    country: 'Belçika',
    docType: 'Seyahat Belgesi (Model 2019)',
    docCode: '504.TRD.007.S.0',
    model: 'Model 2019',
    refPkgName: 'CEZAM_RefPkg_Belcika_Seyahat_Belgesi_Model2019_8915.refpkg',
    spectralMap: {
      'vis.jpg': '03-personalisation.jpg',
      'uv.jpg': '07-uv_reaction_identity_page_card_front_.jpg',
      'ir.jpg': '04-binding.jpg',
      'watermark.jpg': '05-watermark_2_.jpg',
      'microprint.jpg': '06-image_of_bearer_1_.jpg'
    },
    extraImages: [
      { file: '01-cover.jpg', type: 12, typeName: 'Cover', title: 'Seyahat Belgesi Dış Kapağı', desc: 'Gri sentetik kapak üzeri Titre de Voyage altın baskı', angle: null },
      { file: '02-front_endpaper.jpg', type: 99, typeName: 'Other', title: 'Ön Kapak İçi', desc: 'Güvenlik desenli ön kapak içi', angle: null },
      { file: '08-uv_reaction.jpg', type: 1, typeName: 'Uv365', title: 'İç Sayfa UV Reaksiyonu', desc: 'Vize sayfaları floresan emisyon desenleri', angle: '365 nm' }
    ]
  },
  {
    id: 8399,
    dbIds: [7049],
    country: 'Belçika',
    docType: 'Seyahat Belgesi (Model 2017)',
    docCode: '504.TRD.006.S.0',
    model: 'Model 2017',
    refPkgName: 'CEZAM_RefPkg_Belcika_Seyahat_Belgesi_Model2017_8399.refpkg',
    spectralMap: {
      'vis.jpg': '03-personalisation.jpg',
      'uv.jpg': '08-uv_reaction_identity_page_card_front_.jpg',
      'ir.jpg': '04-binding.jpg',
      'watermark.jpg': '06-watermark_1_.jpg',
      'microprint.jpg': '07-image_of_bearer_1_.jpg'
    },
    extraImages: [
      { file: '01-cover.jpg', type: 12, typeName: 'Cover', title: 'Seyahat Belgesi Dış Kapağı', desc: 'Mavi kapak üzeri altın yaldız seyahat belgesi arması', angle: null },
      { file: '02-front_endpaper.jpg', type: 99, typeName: 'Other', title: 'Ön Kapak İçi', desc: 'Güvenlik desenli ön kapak içi', angle: null },
      { file: '05-other_page_s_.jpg', type: 99, typeName: 'Other', title: 'Vize Sayfaları Tasarımı', desc: 'Vize ve resmi açıklama sayfaları genel planı', angle: null }
    ]
  },

  // ===================== BOSNA-HERSEK =====================
  {
    id: 7915,
    dbIds: [], // Yeni eklenecek
    country: 'Bosna-Hersek',
    docType: 'Pasaport',
    docCode: '563.NAP.010.S.0',
    model: 'Model 2014 (010)',
    refPkgName: 'CEZAM_RefPkg_Bosna_Hersek_Ulusal_Pasaport_7915.refpkg',
    spectralMap: {
      'vis.jpg': '3e2c0d51-db33-4672-bcc5-c7c631b15800-7915-image.jpg',
      'uv.jpg': 'f1d55e22-1293-44aa-9c29-bcf9f24510c3-7915-image.jpg',
      'ir.jpg': 'e62ce72c-b672-4479-bab3-8e3b76b5a8e0-7915-image.jpg',
      'watermark.jpg': '24830b57-066c-41b9-8f62-b83bca4d01e8-7915-image.jpg',
      'microprint.jpg': '9beec0c7-4c5a-43d3-98be-4edbd50c82c5-7915-image.jpg'
    },
    extraImages: [
      { file: '0e6bb629-2ec3-4eed-bac3-4f460087db0b-7915-image.jpg', type: 12, typeName: 'Cover', title: 'Pasaport Dış Kapağı', desc: 'Koyu lacivert kapak ve Bosna-Hersek arması', angle: null },
      { file: 'c62cf87f-bc80-4742-9b97-641758fd1dff-7915-image.jpg', type: 99, typeName: 'Other', title: 'Ön Kapak İçi (Front Endpaper)', desc: 'Güvenlik desenli ön kapak içi', angle: null },
      { file: '2da81a96-0af0-4ba0-abfd-5a66df96f765-7915-image.jpg', type: 14, typeName: 'Binding', title: 'Cilt Dikiş İpliği', desc: 'Emniyet dikiş ipliği ve menteşe bağlantısı', angle: null }
    ]
  },
  {
    id: 5437,
    dbIds: [],
    country: 'Bosna-Hersek',
    docType: 'Kimlik Kartı',
    docCode: '563.IDC.001.S.0',
    model: 'Model 001 (ICAO Model)',
    refPkgName: 'CEZAM_RefPkg_Bosna_Hersek_Kimlik_Karti_5437.refpkg',
    spectralMap: {
      'vis.jpg': 'ba690c86-5909-48e9-8322-7e018f660a27-5437-image.jpg',
      'uv.jpg': 'cc6a8213-478a-48c1-b78d-ef2014720b82-5437-image.jpg',
      'ir.jpg': '887b5483-9361-4bb7-a871-40a225add453-5437-image.jpg',
      'watermark.jpg': '877cb8c3-3734-4378-929a-ff575030bfb9-5437-image.jpg',
      'microprint.jpg': '0f5d477f-9ece-4a8f-927b-27089db8ba39-5437-image.jpg'
    },
    extraImages: [
      { file: '6e867e34-897d-4499-b134-6907f354af7b-5437-image.jpg', type: 99, typeName: 'Other', title: 'Kişiselleştirme Alanı', desc: 'Biyometrik portre ve kimlik numarası', angle: null },
      { file: '296c7f5f-8df7-46c2-8504-b71049db9ab2-5437-image.jpg', type: 99, typeName: 'Other', title: 'Hamili Fotoğrafı Detayı', desc: 'Optik büyütmeyle lazer portre', angle: null },
      { file: 'f6dc5477-796b-442a-898d-2e3f33161931-5437-image.jpg', type: 11, typeName: 'OvdAngle', title: 'OVD Optik Güvenlik Elemanı', desc: 'Açılı ışıkta desen değiştiren difraktif eleman', angle: 'Açılı Işık' }
    ]
  },
  {
    id: 6396,
    dbIds: [],
    country: 'Bosna-Hersek',
    docType: 'Diplomatik Pasaport',
    docCode: '563.DIP.005.S.0',
    model: 'Model 005 (Electronic Passport)',
    refPkgName: 'CEZAM_RefPkg_Bosna_Hersek_Diplomatik_Pasaport_6396.refpkg',
    spectralMap: {
      'vis.jpg': 'e8060e6e-8672-4da1-b6a9-277d856494eb-6396-image.jpg',
      'uv.jpg': 'dbfb0e89-12f5-4f9d-bb99-16b7f4e37510-6396-image.jpg',
      'ir.jpg': '57ef90b0-bd4e-4946-9864-57e9465643a3-6396-image.jpg',
      'watermark.jpg': '3227f6ff-b7e2-4c90-90ce-046b5f168471-6396-image.jpg',
      'microprint.jpg': '19d203c8-d143-4a71-980e-6da2ef7fe009-6396-image.jpg'
    },
    extraImages: [
      { file: 'c9e67442-053d-4a57-ac7f-0471684c37bb-6396-image.jpg', type: 12, typeName: 'Cover', title: 'Diplomatik Pasaport Dış Kapağı', desc: 'Koyu lacivert kapak üzeri altın yaldız diplomatik mühür', angle: null },
      { file: '4f47454e-34b6-44d2-aef9-ab8543fd65a6-6396-image.jpg', type: 99, typeName: 'Other', title: 'Ön Kapak İçi', desc: 'Diplomatik güvenlik desenli ön kapak içi', angle: null },
      { file: '1f064b46-d477-4fb1-95ff-ebffbd434614-6396-image.jpg', type: 1, typeName: 'Uv365', title: 'İç Sayfalar UV Emisyonu', desc: 'Vize sayfaları floresan emisyon deseni', angle: '365 nm' }
    ]
  },
  {
    id: 7453,
    dbIds: [],
    country: 'Bosna-Hersek',
    docType: 'Yabancılar Seyahat Belgesi',
    docCode: '563.ALP.001.S.0',
    model: 'Model 001',
    refPkgName: 'CEZAM_RefPkg_Bosna_Hersek_Yabancilar_Seyahat_Belgesi_7453.refpkg',
    spectralMap: {
      'vis.jpg': '4fddba8d-0935-48d2-928c-8ee27f9328eb-7453-image.jpg',
      'uv.jpg': '26685ec9-fb5a-4de6-88d4-b4ee85f1a950-7453-image.jpg',
      'ir.jpg': '5e75ad35-1d3b-4a56-90f7-839622ca7d4d-7453-image.jpg',
      'watermark.jpg': 'e269d432-bae0-47ad-b4be-619b08fe212f-7453-image.jpg',
      'microprint.jpg': '1d17c385-0f6d-4f91-9396-20d5463ce4a2-7453-image.jpg'
    },
    extraImages: [
      { file: '00e29501-49d5-4e80-bea0-2b4a481e5beb-7453-image.jpg', type: 12, typeName: 'Cover', title: 'Yabancılar Pasaportu Dış Kapağı', desc: 'Açık mavi kapak üzeri Putna Isprava za Strance baskısı', angle: null },
      { file: '3f3e3701-0e97-48e9-90ff-f92d4b0b2d46-7453-image.jpg', type: 99, typeName: 'Other', title: 'Ön Kapak İçi', desc: 'Yabancılar serisi ön kapak içi', angle: null },
      { file: '74eab1cf-c0bc-4648-82d9-e03730606813-7453-image.jpg', type: 99, typeName: 'Other', title: 'Hamili Fotoğrafı Detayı', desc: 'Optik büyütmeyle portre alanı', angle: null }
    ]
  },
  {
    id: 10259,
    dbIds: [],
    country: 'Bosna-Hersek',
    docType: 'Vize Etiketi',
    docCode: '563.VSA.001.S.0',
    model: 'Model 001',
    refPkgName: 'CEZAM_RefPkg_Bosna_Hersek_Vize_Etiketi_10259.refpkg',
    spectralMap: {
      'vis.jpg': '9482416e-0e7a-427c-8a48-ff1409ff262d-10259-image.jpg',
      'uv.jpg': 'e761e6a3-956a-4d21-b5b9-412152467e3b-10259-image.jpg',
      'ir.jpg': '6e73a863-3473-4f32-9a0d-af6c5a0436f9-10259-image.jpg',
      'watermark.jpg': '2abdae37-792e-4160-802f-317ab10f556e-10259-image.jpg',
      'microprint.jpg': '9b44ce03-4a08-4698-8b50-6f0e781ae30e-10259-image.jpg'
    },
    extraImages: [
      { file: 'bcf9b09c-4148-4886-af9d-28d62b4a4335-10259-image.jpg', type: 99, typeName: 'Other', title: 'Geçerlilik ve Damga Alanı', desc: 'Vize geçerlilik tarihi ve resmi yetkili makam mühür alanı', angle: null }
    ]
  },
  {
    id: 7892,
    dbIds: [],
    country: 'Bosna-Hersek',
    docType: 'Seyahat Belgesi',
    docCode: '563.TRD.002.S.0',
    model: 'Model 002',
    refPkgName: 'CEZAM_RefPkg_Bosna_Hersek_Seyahat_Belgesi_7892.refpkg',
    spectralMap: {
      'vis.jpg': '71d79f73-86c8-4f06-920f-ce9049648ea4-7892-image.jpg',
      'uv.jpg': '6df6d53e-899c-4db5-a46f-38287eaecfc2-7892-image.jpg',
      'ir.jpg': 'c549b22e-ebcc-4f98-9eb9-56729bfce935-7892-image.jpg',
      'watermark.jpg': 'f495038e-e09a-450b-a7a1-b190855d2ba7-7892-image.jpg',
      'microprint.jpg': '6bf8b3db-d9c3-4cce-8943-28beb3990e93-7892-image.jpg'
    },
    extraImages: [
      { file: '0313250b-9c20-46a2-b396-a8d677df2fbf-7892-image.jpg', type: 13, typeName: 'Back', title: 'Belge Arka Yüz (Back / MRZ)', desc: 'Belge arka yüzü ve makine okunabilir alan', angle: null },
      { file: '22dbf223-57e8-4cb5-9b13-3199666f6e6b-7892-image.jpg', type: 99, typeName: 'Other', title: 'Hamili Fotoğrafı Alanı', desc: 'Biyometrik portre ve güvenlik baskısı', angle: null }
    ]
  }
];

const allSqlInserts = [];

for (const doc of documents) {
  const docId = doc.id.toString();
  const srcTempDir = path.join(__dirname, 'temp_' + docId);
  const buildRefDir = path.join(__dirname, 'build_' + docId + '_refpkg');
  const uploadsRefDir = path.join(repoDir, 'Sahtecilik', 'Uploads', 'References', docId);

  [buildRefDir, uploadsRefDir].forEach(d => {
    if (!fs.existsSync(d)) fs.mkdirSync(d, { recursive: true });
  });

  const refImagesDir = path.join(buildRefDir, 'images');
  if (!fs.existsSync(refImagesDir)) fs.mkdirSync(refImagesDir, { recursive: true });

  console.log(`[*] Paket İşleniyor -> ID: ${docId} | ${doc.country} - ${doc.docType} (${doc.extraImages.length} ek görsel)`);

  // Orijinal Görselleri Kopyala
  if (fs.existsSync(srcTempDir)) {
    const rawFiles = fs.readdirSync(srcTempDir).filter(f => f.endsWith('.jpg') || f.endsWith('.png'));
    for (const f of rawFiles) {
      const src = path.join(srcTempDir, f);
      fs.copyFileSync(src, path.join(refImagesDir, f));
      fs.copyFileSync(src, path.join(buildRefDir, f));
      fs.copyFileSync(src, path.join(uploadsRefDir, f));
    }
  }

  // 5 Ana Spektral Görseli kopyala
  for (const [specName, origName] of Object.entries(doc.spectralMap)) {
    const src = path.join(srcTempDir, origName);
    if (fs.existsSync(src)) {
      fs.copyFileSync(src, path.join(buildRefDir, specName));
      fs.copyFileSync(src, path.join(refImagesDir, specName));
      fs.copyFileSync(src, path.join(uploadsRefDir, specName));
    }
  }

  // Ek Spektral Görseller (ReferenceDocumentImages)
  const additionalImagesManifest = [];
  let sortOrder = 6;

  for (const extra of doc.extraImages) {
    const src = path.join(srcTempDir, extra.file);
    if (fs.existsSync(src)) {
      const extraSpecName = `extra_${sortOrder}_${extra.typeName}.jpg`;
      fs.copyFileSync(src, path.join(buildRefDir, extraSpecName));
      fs.copyFileSync(src, path.join(refImagesDir, extraSpecName));
      fs.copyFileSync(src, path.join(uploadsRefDir, extraSpecName));

      // Ayrıca veritabanındaki her dbId klasörüne de kopyala!
      for (const dbId of doc.dbIds) {
        const dbUploadDir = path.join(repoDir, 'Sahtecilik', 'Uploads', 'References', dbId.toString());
        if (!fs.existsSync(dbUploadDir)) fs.mkdirSync(dbUploadDir, { recursive: true });
        fs.copyFileSync(src, path.join(dbUploadDir, extraSpecName));
      }

      additionalImagesManifest.push({
        channelType: extra.type,
        channelTypeName: extra.typeName,
        title: extra.title,
        archiveFileName: extraSpecName,
        description: extra.desc,
        wavelengthOrAngle: extra.angle,
        sortOrder: sortOrder
      });

      // SQL Insert oluştur
      const targetDbIds = doc.dbIds.length > 0 ? doc.dbIds : [doc.id];
      for (const targetId of targetDbIds) {
        allSqlInserts.push(`INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (${targetId}, ${extra.type}, N'${extra.title.replace(/'/g, "''")}', N'/Uploads/References/${targetId}/${extraSpecName}', ${extra.desc ? `N'${extra.desc.replace(/'/g, "''")}'` : 'NULL'}, ${extra.angle ? `N'${extra.angle.replace(/'/g, "''")}'` : 'NULL'}, ${sortOrder}, GETDATE());`);
      }

      sortOrder++;
    }
  }

  // Mevcut regions'ı oku (varsa build dizinindeki veya scriptteki)
  let regions = [];
  const regionsPath = path.join(buildRefDir, 'regions.json');
  if (fs.existsSync(regionsPath)) {
    try { regions = JSON.parse(fs.readFileSync(regionsPath, 'utf8')); } catch (e) {}
  }
  if (!regions || regions.length === 0) {
    regions = [
      { regionType: 0, regionTypeName: 'Photo', customRegionName: 'Biyometrik Portre Fotoğrafı', x: 100, y: 300, width: 500, height: 700 },
      { regionType: 1, regionTypeName: 'PassportNumber', customRegionName: 'Belge Numarası', x: 1300, y: 100, width: 500, height: 100 },
      { regionType: 5, regionTypeName: 'MrzLine', customRegionName: 'Makine Okunabilir Alan (MRZ)', x: 50, y: 1100, width: 1900, height: 250 }
    ];
  }

  // Manifest JSON
  const nowIso = new Date().toISOString();
  const refManifest = {
    exportVersion: "1.0",
    packageFormat: "CEZAM-RefPackage-V1",
    documentId: doc.id,
    id: doc.id,
    country: doc.country,
    documentType: doc.docType,
    documentCode: doc.docCode,
    documentModel: doc.model,
    description: `${doc.country} ${doc.docType} [EdisonTD: ${doc.docCode} - No: ${doc.id}]. Adli referans belge kaydı.`,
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
    regions: regions,
    additionalImages: additionalImagesManifest
  };

  fs.writeFileSync(path.join(buildRefDir, 'manifest.json'), JSON.stringify(refManifest, null, 2), 'utf8');
  fs.writeFileSync(path.join(buildRefDir, 'regions.json'), JSON.stringify(regions, null, 2), 'utf8');

  // Arşiv (.refpkg) Oluşturma
  const desktopPkgPath = path.join(desktopSahtecilikDir, doc.refPkgName);
  const offlinePkgPath = path.join(offlineRefDir, doc.refPkgName);
  const repoPkgPath = path.join(repoPackagesDir, doc.refPkgName);

  const psRefCmd = `powershell -NoProfile -Command "Add-Type -AssemblyName System.IO.Compression.FileSystem; [System.IO.Compression.ZipFile]::CreateFromDirectory('${buildRefDir}', '${desktopPkgPath}')"`;
  
  if (fs.existsSync(desktopPkgPath)) fs.unlinkSync(desktopPkgPath);
  execSync(psRefCmd, { stdio: 'ignore' });

  // Çoğalt (Desktop -> offlineRefDir & repoPackagesDir)
  fs.copyFileSync(desktopPkgPath, offlinePkgPath);
  fs.copyFileSync(desktopPkgPath, repoPkgPath);
  console.log(`  ✓ .refpkg güncellendi (${additionalImagesManifest.length} ek katman): ${doc.refPkgName}`);
}

// SQL Dosyasını Yaz
const sqlHeader = `-- =========================================================================
-- Önceki Tüm Paketler İçin ReferenceDocumentImages Veritabanı Güncelleme Betiği
-- Oluşturulma Tarihi: ${new Date().toISOString()}
-- =========================================================================
SET NOCOUNT ON;

`;

// Önce var olan tüm eski kayıtları temizle (tekrar eklenmesin diye)
const cleanUpSql = `-- 1. İlgili dokümanların eski ek görsellerini temizle
DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId IN (${documents.flatMap(d => d.dbIds.length > 0 ? d.dbIds : [d.id]).join(', ')});
PRINT N'✓ Eski ek görsel kayıtları temizlendi.';

-- 2. Yeni ek spektral görselleri ekle
`;

const fullSql = sqlHeader + cleanUpSql + allSqlInserts.join('\n') + '\nPRINT N\'✓ Tüm dokümanların dinamik spektral katmanları başarıyla yüklendi.\';\n';

const sqlPath = path.join(repoDir, 'Scripts', 'update_all_previous_images.sql');
fs.writeFileSync(sqlPath, fullSql, 'utf8');
console.log(`\n[✓] SQL güncelleme betiği oluşturuldu: ${sqlPath}`);
