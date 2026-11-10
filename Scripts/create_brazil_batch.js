const fs = require('fs');
const path = require('path');
const { execSync } = require('child_process');

console.log('=== Brezilya 9 Adet Referans Belge Paketi Üretici Başlatıldı ===\n');

const repoDir = path.resolve(__dirname, '..');
const desktopSahtecilikDir = 'C:\\Users\\fb\\Desktop\\SAHTECİLİK PAKETLER';
const offlineRefDir = path.join(repoDir, 'Sahtecilik', 'App_Data', 'OfflineReferenceImages');
const repoPackagesDir = path.join(repoDir, 'Scripts', 'packages');

[desktopSahtecilikDir, offlineRefDir, repoPackagesDir].forEach(d => {
  if (!fs.existsSync(d)) fs.mkdirSync(d, { recursive: true });
});

const brazilDocuments = [
  // 1. 9842 - Ulusal Pasaport (Model 2023 - Federal Police)
  {
    id: 9842,
    country: 'Brezilya',
    docType: 'Pasaport',
    docCode: '403.NAP.014.S.0',
    model: 'Model 2023 (Federal Polis)',
    refPkgName: 'CEZAM_RefPkg_Brezilya_Ulusal_Pasaport_9842.refpkg',
    description: 'Brezilya Ulusal Biyometrik Pasaportu (Model 2023 - Federal Polis) [EdisonTD: 403.NAP.014.S.0 - No: 9842]. Koyu mavi polimer/deri kapak, menteşeli polikarbonat biyoveri sayfası, ICAO TD3 MRZ bandı, çok renkli UV floresan emisyonları, çift emniyet filigranı ve lazer kişiselleştirme korumalı adli referans pasaport kaydı.',
    spectralMap: {
      'vis.jpg': '07968b5d-d67a-40fe-82a3-e47856de4809-9842-image.jpg',
      'uv.jpg': 'a32a0e48-cdbd-44c7-808d-a1ab593d0623-9842-image.jpg',
      'ir.jpg': 'fa4a946d-4f90-4fcd-bdf5-2af8fafd4032-9842-image.jpg',
      'watermark.jpg': '2acd535c-e131-4e5f-adaa-3f2b2f4cc7ce-9842-image.jpg',
      'microprint.jpg': 'd2984f18-fe51-4eec-8b56-5285950dc331-9842-image.jpg'
    },
    extraImages: [
      { file: '53911fe2-1e13-44dc-97ed-c8604b2fc11b-9842-image.jpg', type: 12, typeName: 'Cover', title: 'Pasaport Dış Kapağı', desc: 'Koyu mavi kabartma yaldızlı Brezilya arması', angle: null },
      { file: '58de815a-6d09-4e34-bf7d-5fbf176800c1-9842-image.jpg', type: 99, typeName: 'Other', title: 'Ön Kapak İçi (Front Endpaper)', desc: 'Brezilya biyoçeşitliliği temalı güvenlik zemini', angle: null },
      { file: '04a800fb-d7f8-4f9a-a9f5-084a64244123-9842-image.jpg', type: 13, typeName: 'Back', title: 'Arka Kapak İçi (Rear Endpaper)', desc: 'Harita ve fauna desenli arka kapak içi', angle: null },
      { file: '5c8d921e-1264-4b37-a3f8-c54b3e22d53d-9842-image.jpg', type: 14, typeName: 'Binding', title: 'Cilt Dikiş İpliği', desc: 'Özel bükümlü floresan emniyet dikiş ipliği', angle: null },
      { file: 'c7fd9a29-7f25-4ca1-93aa-4905654da917-9842-image.jpg', type: 5, typeName: 'Watermark', title: 'Vize Sayfası Filigranı (2)', desc: 'Çok tonlu gölgeli emniyet filigranı', angle: 'İletilen Işık' },
      { file: 'a61ba7ff-30a2-482d-bfd9-55626ffec5bb-9842-image.jpg', type: 99, typeName: 'Other', title: 'Vize Sayfaları Tasarımı', desc: 'Brezilya flora ve faunası temalı vize sayfaları', angle: null }
    ],
    docKind: 'passport_2100'
  },

  // 2. 10019 - Diplomatik Pasaport (Model 2023 - Dışişleri Bakanlığı)
  {
    id: 10019,
    country: 'Brezilya',
    docType: 'Diplomatik Pasaport',
    docCode: '403.DIP.005.S.0',
    model: 'Model 2023 (Dışişleri Bakanlığı)',
    refPkgName: 'CEZAM_RefPkg_Brezilya_Diplomatik_Pasaport_10019.refpkg',
    description: 'Brezilya Diplomatik Biyometrik Pasaportu (Model 2023 - Dışişleri Bakanlığı) [EdisonTD: 403.DIP.005.S.0 - No: 10019]. Kırmızı sentetik kapak üzeri altın yaldız Passaporte Diplomático baskısı, menteşeli polikarbonat biyoveri sayfası, çift filigran, UV floresan reaksiyonlar ve ICAO TD3 MRZ bandı içeren adli referans belge kaydı.',
    spectralMap: {
      'vis.jpg': '6402dd92-3151-41dd-9dab-d551172fb655-10019-image.jpg',
      'uv.jpg': '876b060a-8e2c-48a9-8b5e-19da9a87af7e-10019-image.jpg',
      'ir.jpg': '4e06eb38-b186-446d-a8e0-98f414e169ba-10019-image.jpg',
      'watermark.jpg': '029a3426-d497-435b-96a4-7148c93c9456-10019-image.jpg',
      'microprint.jpg': '99a0615a-0bcf-4fa9-826c-722e6a2252de-10019-image.jpg'
    },
    extraImages: [
      { file: 'b2e94eca-8fac-473e-bd1d-b103366eab9e-10019-image.jpg', type: 12, typeName: 'Cover', title: 'Diplomatik Pasaport Dış Kapağı', desc: 'Kırmızı kapak ve altın yaldız diplomatik arma', angle: null },
      { file: '9daab6a7-15bf-4a5f-bcb0-c1dc307d917a-10019-image.jpg', type: 99, typeName: 'Other', title: 'Ön Kapak İçi', desc: 'Güvenlik desenli ön kapak içi', angle: null },
      { file: '0c052589-5842-492a-bd8a-b7fd0421a674-10019-image.jpg', type: 13, typeName: 'Back', title: 'Arka Kapak İçi', desc: 'Harita ve fauna desenli arka kapak içi', angle: null },
      { file: 'c4f594a4-638c-43e6-8420-f7b00a9b6d77-10019-image.jpg', type: 14, typeName: 'Binding', title: 'Cilt Dikiş İpliği', desc: 'Diplomatik seriye özel emniyet dikiş ipliği', angle: null },
      { file: 'a2e6aca3-e8b0-4c0d-8b53-c5428ab44a7e-10019-image.jpg', type: 5, typeName: 'Watermark', title: 'Vize Sayfası Filigranı (2)', desc: 'Özel diplomatik vize filigranı', angle: 'İletilen Işık' },
      { file: 'bb70ec7e-84eb-46ac-953c-787cb9629906-10019-image.jpg', type: 99, typeName: 'Other', title: 'Diplomatik Vize Sayfaları', desc: 'Flora ve fauna temalı diplomatik vize sayfaları', angle: null }
    ],
    docKind: 'passport_2100'
  },

  // 3. 6594 - Yabancılar Seyahat Belgesi (ES Serisi)
  {
    id: 6594,
    country: 'Brezilya',
    docType: 'Yabancılar Seyahat Belgesi',
    docCode: '403.ALP.002.S.0',
    model: 'Model ES Serisi',
    refPkgName: 'CEZAM_RefPkg_Brezilya_Yabancilar_Seyahat_Belgesi_6594.refpkg',
    description: 'Brezilya Yabancılar Seyahat Belgesi (Alien Travel Document - ES Serisi) [EdisonTD: 403.ALP.002.S.0 - No: 6594]. Sarı sentetik kapak üzeri Passaporte para Estrangeiro ibaresi, laminasyonlu biyoveri sayfası, ICAO TD3 MRZ bandı, emniyet filigranı ve UV floresan reaksiyonlu adli referans yabancı seyahat belgesi kaydı.',
    spectralMap: {
      'vis.jpg': 'ffdf68d9-72e6-488b-889d-9e9962574b81-6594-image.jpg',
      'uv.jpg': 'ec30a315-dd5b-43c9-95b2-a6a067b3939e-6594-image.jpg',
      'ir.jpg': 'ed35ffd1-be2d-48a0-bec1-c6f907b68aa9-6594-image.jpg',
      'watermark.jpg': 'a157ef1d-e208-4b73-81bc-c24f32879425-6594-image.jpg',
      'microprint.jpg': '8d5ed884-1cd5-4429-89e3-47d8e262c664-6594-image.jpg'
    },
    extraImages: [
      { file: '31a72303-9b71-4541-9a9e-82eaeb9b168c-6594-image.jpg', type: 12, typeName: 'Cover', title: 'Yabancılar Pasaportu Dış Kapağı', desc: 'Sarı kapak ve Passaporte para Estrangeiro ibaresi', angle: null },
      { file: '7dd29c71-c3fa-4460-9cf7-c4024e57f153-6594-image.jpg', type: 99, typeName: 'Other', title: 'Ön Kapak İçi', desc: 'Güvenlik desenli ön kapak içi', angle: null },
      { file: '2a89ee3c-8865-4bdf-9337-1ff844b7361d-6594-image.jpg', type: 14, typeName: 'Binding', title: 'Cilt Dikiş İpliği', desc: 'Defter dikiş ipliği ve kenar bağlantısı', angle: null }
    ],
    docKind: 'passport_1040'
  },

  // 4. 10279 - Resmi / Görev Pasaportu (Model 2023)
  {
    id: 10279,
    country: 'Brezilya',
    docType: 'Resmi / Görev Pasaportu',
    docCode: '403.OFP.004.S.0',
    model: 'Model 2023 (Sayfa 3 Laminatlı)',
    refPkgName: 'CEZAM_RefPkg_Brezilya_Resmi_Pasaport_10279.refpkg',
    description: 'Brezilya Resmi / Hizmet Pasaportu (Official Passport - Model 2023) [EdisonTD: 403.OFP.004.S.0 - No: 10279]. Yeşil kapaklı Passaporte Oficial, Sayfa 3 üzerinde güvenlik laminatı, optik değişken cihaz (OVD), ICAO TD3 MRZ bandı, çift filigran ve UV floresan reaksiyonlu adli referans resmi pasaport kaydı.',
    spectralMap: {
      'vis.jpg': 'bf40f89d-52f6-45bb-8522-4d751a947107-10279-image.jpg',
      'uv.jpg': 'b6430f7f-3cc8-4bab-b614-b437cebe8a03-10279-image.jpg',
      'ir.jpg': '06052832-d3a4-4033-881c-2f581f03a86a-10279-image.jpg',
      'watermark.jpg': '070cf035-36d1-4069-9d32-a6a9511288b2-10279-image.jpg',
      'microprint.jpg': 'ebe7ad48-4dbb-4adc-a654-20fe4375fc5a-10279-image.jpg'
    },
    extraImages: [
      { file: 'ae13f5c5-f909-4fce-969f-d7d48d676ea7-10279-image.jpg', type: 12, typeName: 'Cover', title: 'Resmi Pasaport Dış Kapağı', desc: 'Yeşil kapak ve Passaporte Oficial ibaresi', angle: null },
      { file: '20360b8a-183c-4abc-80a7-75e29c33c2f8-10279-image.jpg', type: 99, typeName: 'Other', title: 'Ön Kapak İçi', desc: 'Güvenlik desenli ön kapak içi', angle: null },
      { file: '70aa8474-c280-4050-9f93-53624a9961d5-10279-image.jpg', type: 13, typeName: 'Back', title: 'Arka Kapak İçi', desc: 'Fauna ve harita desenli arka kapak içi', angle: null },
      { file: 'd5dd2377-4763-4e40-8b44-641fff261f3a-10279-image.jpg', type: 14, typeName: 'Binding', title: 'Cilt Dikiş İpliği', desc: 'Resmi pasaport emniyet dikiş hattı', angle: null },
      { file: 'dbe6a192-2059-43e1-b761-8a9d38716a14-10279-image.jpg', type: 99, typeName: 'Other', title: 'Güvenlikli Kağıt Substratı', desc: 'Optik parlatıcı içermeyen güvenlik hamuru', angle: null },
      { file: 'f53ae3e6-266d-4a64-92f3-c8933f478cc7-10279-image.jpg', type: 99, typeName: 'Other', title: 'Optik Güvenlik Unsuru (4)', desc: 'Laminasyon altı gizli desen', angle: null },
      { file: 'd952213e-d133-4872-bbc3-2c131e6627f7-10279-image.jpg', type: 99, typeName: 'Other', title: 'Optik Güvenlik Unsuru (5)', desc: 'Mikrometin ve giyos detayları', angle: null }
    ],
    docKind: 'passport_2100'
  },

  // 5. 3724 - Hizmet Pasaportu (SA Serisi)
  {
    id: 3724,
    country: 'Brezilya',
    docType: 'Hizmet Pasaportu',
    docCode: '403.SEP.001.S.0',
    model: 'Model SA Serisi',
    refPkgName: 'CEZAM_RefPkg_Brezilya_Hizmet_Pasaportu_3724.refpkg',
    description: 'Brezilya Hizmet Pasaportu (Service Passport - SA Serisi) [EdisonTD: 403.SEP.001.S.0 - No: 3724]. Açık mavi kapaklı Passaporte de Serviço, laminat korumalı kağıt biyoveri sayfası, ICAO TD3 MRZ alanı, emniyet filigranı ve UV ışık altında özel güvenlik reaksiyonları içeren adli referans pasaport kaydı.',
    spectralMap: {
      'vis.jpg': '042da84c-b8be-4a0c-8fb8-c7169c934a2d-3724-image.jpg',
      'uv.jpg': '047bf89e-49fc-4c18-8fba-1f7d3d7384ff-3724-image.jpg',
      'ir.jpg': '66b5c3ce-8ca2-421d-821b-86707cd5abfe-3724-image.jpg',
      'watermark.jpg': '45f3318a-2b57-497b-bdcd-5847d54f2f33-3724-image.jpg',
      'microprint.jpg': '8ab79ce5-6cdb-4e4a-a162-889d4c974516-3724-image.jpg'
    },
    extraImages: [
      { file: 'dd707a07-488b-4035-b003-2070a58df839-3724-image.jpg', type: 12, typeName: 'Cover', title: 'Hizmet Pasaportu Dış Kapağı', desc: 'Açık mavi kapak ve Passaporte de Serviço ibaresi', angle: null },
      { file: 'c082374b-9b04-4510-aa22-b5afa2811a9f-3724-image.jpg', type: 99, typeName: 'Other', title: 'Ön Kapak İçi', desc: 'Güvenlik desenli ön kapak içi', angle: null }
    ],
    docKind: 'passport_classic'
  },

  // 6. 8895 - Acil / Geçici Pasaport (PE Serisi)
  {
    id: 8895,
    country: 'Brezilya',
    docType: 'Acil Pasaport',
    docCode: '403.EMP.002.S.0',
    model: 'Model PE Serisi',
    refPkgName: 'CEZAM_RefPkg_Brezilya_Acil_Pasaport_8895.refpkg',
    description: 'Brezilya Acil / Geçici Pasaportu (Emergency Passport - PE Serisi) [EdisonTD: 403.EMP.002.S.0 - No: 8895]. Açık mavi kapaklı Passaporte de Emergência, yapışkanlı laminat korumalı kağıt biyoveri sayfası, ICAO TD3 MRZ bandı, emniyet filigranı ve UV emisyon korumalı adli referans acil pasaport kaydı.',
    spectralMap: {
      'vis.jpg': '663d7e55-37aa-4f3c-8155-6b3187bd7c11-8895-image.jpg',
      'uv.jpg': 'a3c792fd-82a5-4639-b404-b28b64043aec-8895-image.jpg',
      'ir.jpg': '8f56af59-d37c-4818-816e-3a984124eccb-8895-image.jpg',
      'watermark.jpg': '45f3a564-6aaf-4e69-a36b-c4bb209ad750-8895-image.jpg',
      'microprint.jpg': '33fa2267-a89d-45af-b2ce-ba68bc09d287-8895-image.jpg'
    },
    extraImages: [
      { file: 'a86dbffe-3b45-41a6-a1d6-59adf12d4a5e-8895-image.jpg', type: 12, typeName: 'Cover', title: 'Acil Pasaport Dış Kapağı', desc: 'Açık mavi kapak ve Passaporte de Emergência ibaresi', angle: null },
      { file: 'f5e4132e-920b-4cf4-8a43-bb08a19807e2-8895-image.jpg', type: 99, typeName: 'Other', title: 'Ön Kapak İçi', desc: 'Güvenlik zeminli ön kapak içi', angle: null },
      { file: 'f2ed1b58-ea38-40ff-9e16-ad7f6d6603be-8895-image.jpg', type: 14, typeName: 'Binding', title: 'Cilt Dikiş İpliği', desc: 'Defter dikiş ipliği ve ciltleme kontrolü', angle: null }
    ],
    docKind: 'passport_2100'
  },

  // 7. 10021 - Özel Geçiş Belgesi / Laissez-Passer (Model 2023)
  {
    id: 10021,
    country: 'Brezilya',
    docType: 'Geçiş Belgesi (Laissez-Passer)',
    docCode: '403.LAP.005.S.0',
    model: 'Model 2023 (Federal Polis)',
    refPkgName: 'CEZAM_RefPkg_Brezilya_Gecis_Belgesi_10021.refpkg',
    description: 'Brezilya Özel Giriş / Geçiş Belgesi (Laissez-Passer - Model 2023) [EdisonTD: 403.LAP.005.S.0 - No: 10021]. Sarı kapaklı Laissez-Passer seyahat belgesi, menteşeli polikarbonat biyoveri sayfası, ICAO TD3 MRZ bandı, çift emniyet filigranı ve çok renkli UV floresan korumalı adli referans seyahat belgesi kaydı.',
    spectralMap: {
      'vis.jpg': 'ee6e5e7a-44d8-43f0-8e43-d18aec930edb-10021-image.jpg',
      'uv.jpg': '248edaa0-ceb6-4595-895f-ea20dcbab465-10021-image.jpg',
      'ir.jpg': '9e9e6360-b09b-4bc6-b502-177cf3eb7da7-10021-image.jpg',
      'watermark.jpg': '789557b0-d4ed-49e2-b2f3-ca0628075d07-10021-image.jpg',
      'microprint.jpg': '2cab1026-1eaa-4d2e-8ada-77a700a95d5c-10021-image.jpg'
    },
    extraImages: [
      { file: '7a257538-86aa-462d-a665-0dc29fcafba0-10021-image.jpg', type: 12, typeName: 'Cover', title: 'Laissez-Passer Dış Kapağı', desc: 'Sarı kapak ve Laissez-Passer ibaresi', angle: null },
      { file: '1ff6e46b-6044-4463-9708-cf33a25613ef-10021-image.jpg', type: 99, typeName: 'Other', title: 'Ön Kapak İçi', desc: 'Güvenlik desenli ön kapak içi', angle: null },
      { file: 'b8ddaa35-4916-4615-a0f1-7c9ef99ae25a-10021-image.jpg', type: 13, typeName: 'Back', title: 'Arka Kapak İçi', desc: 'Fauna ve harita desenli arka kapak içi', angle: null },
      { file: '0d19d451-d4c7-4900-a9d2-ba481e2fbe93-10021-image.jpg', type: 14, typeName: 'Binding', title: 'Cilt Dikiş İpliği', desc: 'Özel bükümlü emniyet dikiş ipliği', angle: null },
      { file: 'fcf1a688-4ec1-4c32-815a-5c6f6c27f92b-10021-image.jpg', type: 5, typeName: 'Watermark', title: 'Vize Sayfası Filigranı (2)', desc: 'İkinci emniyet filigranı detayı', angle: 'İletilen Işık' },
      { file: '4edc6867-0d31-4b58-b3f7-6cf0ba140c1d-10021-image.jpg', type: 99, typeName: 'Other', title: 'Vize Sayfaları Tasarımı', desc: 'Brezilya biyoçeşitliliği temalı sayfalar', angle: null }
    ],
    docKind: 'passport_2100'
  },

  // 8. 3725 - Gemiadamı Cüzdanı / Pasaportu
  {
    id: 3725,
    country: 'Brezilya',
    docType: 'Gemiadamı Cüzdanı',
    docCode: '403.SIB.001.S.0',
    model: 'Model 001 (Yeşil Kapak)',
    refPkgName: 'CEZAM_RefPkg_Brezilya_Gemiadami_Cuzdani_3725.refpkg',
    description: 'Brezilya Gemiadamı Kimlik Cüzdanı ve Pasaportu (Seaman Book - Model 001) [EdisonTD: 403.SIB.001.S.0 - No: 3725]. Yeşil sentetik kapak, denizcilik ve gemiadamları için uluslararası seyahat belgesi, laminatlı biyoveri sayfası, filigran ve UV emisyon korumalı adli referans belge kaydı.',
    spectralMap: {
      'vis.jpg': '5b6baae8-78d1-4fb4-acaf-bdc1715fde65-3725-image.jpg',
      'uv.jpg': '82a43a97-f292-4a68-a8e6-54d21ff4fd54-3725-image.jpg',
      'ir.jpg': '787988f4-a8bc-4c3a-a7e6-ad164d369162-3725-image.jpg',
      'watermark.jpg': '34fceba9-3cad-4fb7-aa15-7d9ccbcb1827-3725-image.jpg',
      'microprint.jpg': '7093a996-5cb0-4cc7-a153-9a39b6732b36-3725-image.jpg'
    },
    extraImages: [
      { file: '77bf97d7-6cda-4a1f-9292-75b79529353d-3725-image.jpg', type: 12, typeName: 'Cover', title: 'Gemiadamı Cüzdanı Dış Kapağı', desc: 'Yeşil kapak ve denizcilik arması', angle: null },
      { file: 'a805ca26-9aeb-45a9-bfa0-6edbf77bdae0-3725-image.jpg', type: 99, typeName: 'Other', title: 'Ön Kapak İçi', desc: 'Güvenlik desenli ön kapak içi', angle: null }
    ],
    docKind: 'passport_classic'
  },

  // 9. 5760 - Yeniden Giriş İzni (Permit to Re-enter)
  {
    id: 5760,
    country: 'Brezilya',
    docType: 'Yeniden Giriş İzni',
    docCode: '403.PTR.001.S.0',
    model: 'Model 001 (Tek Sayfa Form)',
    refPkgName: 'CEZAM_RefPkg_Brezilya_Yeniden_Giris_Izni_5760.refpkg',
    description: 'Brezilya Yeniden Giriş İzni (Permit to Re-enter - Model 001) [EdisonTD: 403.PTR.001.S.0 - No: 5760]. Tek sayfa güvenlikli kağıt doküman, hamili fotoğrafı, resmi mühür ve imza alanları, kağıt hamuruna gömülü filigran ve UV floresan güvenlik lifleri içeren adli referans izin belgesi kaydı.',
    spectralMap: {
      'vis.jpg': 'e7402504-f500-4c17-9041-ac5d5ecc93df-5760-image.jpg',
      'uv.jpg': '39a60711-d610-42a0-a288-2c6d5a8272e5-5760-image.jpg',
      'ir.jpg': '80139c93-fd99-4b21-8c57-536d89751443-5760-image.jpg',
      'watermark.jpg': 'efccaca4-b245-4f7b-a8fe-ab965d67e84a-5760-image.jpg',
      'microprint.jpg': '852766e0-65d3-45cb-a5cb-f757d7a32423-5760-image.jpg'
    },
    extraImages: [
      { file: 'c39ba1dd-a2fb-4948-ba7b-deaec3aa7cb7-5760-image.jpg', type: 0, typeName: 'Visible', title: 'Belge Ön Yüz Genel Görünüm', desc: 'Tek sayfa izin belgesi genel planı', angle: null }
    ],
    docKind: 'sheet_1040'
  }
];

function getRegionsForDoc(doc) {
  if (doc.docKind === 'passport_2100') {
    // 2100 x ~1450 Passport Bio Page
    return [
      { regionType: 0, regionTypeName: 'Photo', customRegionName: 'Biyometrik Portre Fotoğrafı ve OVD Güvenlik Katmanı', x: 110, y: 340, width: 530, height: 720 },
      { regionType: 1, regionTypeName: 'PassportNumber', customRegionName: 'Pasaport Seri Numarası (Sağ Üst Bölge)', x: 1350, y: 120, width: 580, height: 120 },
      { regionType: 2, regionTypeName: 'BirthDate', customRegionName: 'Doğum Tarihi (Data de Nascimento)', x: 700, y: 620, width: 500, height: 80 },
      { regionType: 3, regionTypeName: 'ExpiryDate', customRegionName: 'Son Geçerlilik Tarihi (Data de Validade)', x: 700, y: 960, width: 500, height: 80 },
      { regionType: 4, regionTypeName: 'SewingThread', customRegionName: 'Cilt Dikiş İpliği ve Polikarbonat Menteşe', x: 10, y: 20, width: 80, height: 1400 },
      { regionType: 5, regionTypeName: 'MrzLine', customRegionName: 'ICAO 9303 TD3 2-Satırlı Makine Okunabilir Alan (MRZ Bandı)', x: 60, y: 1150, width: 1960, height: 260 },
      { regionType: 7, regionTypeName: 'Custom', customRegionName: 'Vize Sayfaları Emniyet Filigranı ve UV Reaksiyonu', x: 700, y: 250, width: 700, height: 600 }
    ];
  } else if (doc.docKind === 'passport_1040') {
    // 1040 x 734 Passport Bio Page
    return [
      { regionType: 0, regionTypeName: 'Photo', customRegionName: 'Biyometrik Portre Fotoğrafı Alanı', x: 60, y: 175, width: 260, height: 355 },
      { regionType: 1, regionTypeName: 'PassportNumber', customRegionName: 'Pasaport Seri Numarası (Sağ Üst)', x: 670, y: 60, width: 290, height: 60 },
      { regionType: 2, regionTypeName: 'BirthDate', customRegionName: 'Doğum Tarihi (Data de Nascimento)', x: 350, y: 310, width: 250, height: 40 },
      { regionType: 3, regionTypeName: 'ExpiryDate', customRegionName: 'Son Geçerlilik Tarihi (Validade)', x: 350, y: 480, width: 250, height: 40 },
      { regionType: 4, regionTypeName: 'SewingThread', customRegionName: 'Cilt Dikiş İpliği Hattı', x: 5, y: 10, width: 40, height: 700 },
      { regionType: 5, regionTypeName: 'MrzLine', customRegionName: 'ICAO TD3 2 Satırlı MRZ Bandı', x: 30, y: 575, width: 980, height: 130 },
      { regionType: 7, regionTypeName: 'Custom', customRegionName: 'Güvenlik Filigranı ve Zemin Deseni', x: 350, y: 125, width: 350, height: 300 }
    ];
  } else if (doc.docKind === 'passport_classic') {
    // 596 x 750 Classic Passport / Seaman
    return [
      { regionType: 0, regionTypeName: 'Photo', customRegionName: 'Hamili Fotoğrafı ve Güvenlik Damgası', x: 40, y: 170, width: 200, height: 260 },
      { regionType: 1, regionTypeName: 'PassportNumber', customRegionName: 'Belge Numarası', x: 380, y: 60, width: 190, height: 50 },
      { regionType: 2, regionTypeName: 'BirthDate', customRegionName: 'Doğum Tarihi', x: 260, y: 280, width: 180, height: 40 },
      { regionType: 3, regionTypeName: 'ExpiryDate', customRegionName: 'Geçerlilik Bitiş Tarihi', x: 260, y: 410, width: 180, height: 40 },
      { regionType: 4, regionTypeName: 'SewingThread', customRegionName: 'Cilt Dikiş Hattı', x: 5, y: 10, width: 30, height: 720 },
      { regionType: 5, regionTypeName: 'MrzLine', customRegionName: 'Makine Okunabilir MRZ Alanı', x: 20, y: 610, width: 550, height: 110 },
      { regionType: 7, regionTypeName: 'Custom', customRegionName: 'Emniyet Filigranı Deseni', x: 250, y: 140, width: 250, height: 250 }
    ];
  } else {
    // 1040 x 563 Sheet Document (5760)
    return [
      { regionType: 0, regionTypeName: 'Photo', customRegionName: 'Hamili Fotoğrafı ve Kabartma Damga', x: 70, y: 140, width: 240, height: 300 },
      { regionType: 1, regionTypeName: 'PassportNumber', customRegionName: 'İzin Belgesi Referans Numarası', x: 650, y: 60, width: 320, height: 60 },
      { regionType: 2, regionTypeName: 'BirthDate', customRegionName: 'Hamili Doğum Tarihi', x: 350, y: 220, width: 280, height: 45 },
      { regionType: 3, regionTypeName: 'ExpiryDate', customRegionName: 'İzin Geçerlilik Süresi', x: 350, y: 320, width: 280, height: 45 },
      { regionType: 7, regionTypeName: 'Custom', customRegionName: 'Emniyet Filigranı ve Güvenlik Lifleri', x: 350, y: 110, width: 350, height: 250 }
    ];
  }
}

function processDocument(doc) {
  const docId = doc.id.toString();
  const srcTempDir = path.join(__dirname, 'temp_' + docId);
  const buildRefDir = path.join(__dirname, 'build_' + docId + '_refpkg');
  const uploadsRefDir = path.join(repoDir, 'Sahtecilik', 'Uploads', 'References', docId);

  [buildRefDir, uploadsRefDir].forEach(d => {
    if (!fs.existsSync(d)) fs.mkdirSync(d, { recursive: true });
  });

  const refImagesDir = path.join(buildRefDir, 'images');
  if (!fs.existsSync(refImagesDir)) fs.mkdirSync(refImagesDir, { recursive: true });

  console.log(`======================================================`);
  console.log(`[*] Sahtecilik Referans Paketi oluşturuluyor -> ${docId} : ${doc.country} - ${doc.docType}`);
  console.log(`======================================================`);

  // Orijinal Görselleri Kopyala
  const files = fs.readdirSync(srcTempDir).filter(f => f.endsWith('.jpg') || f.endsWith('.png'));
  for (const f of files) {
    const src = path.join(srcTempDir, f);
    fs.copyFileSync(src, path.join(refImagesDir, f));
    fs.copyFileSync(src, path.join(buildRefDir, f));
    fs.copyFileSync(src, path.join(uploadsRefDir, f));
  }

  // 5 Ana Spektral Görseli (vis, uv, ir, watermark, microprint) kopyala
  for (const [specName, origName] of Object.entries(doc.spectralMap)) {
    const src = path.join(srcTempDir, origName);
    if (fs.existsSync(src)) {
      fs.copyFileSync(src, path.join(buildRefDir, specName));
      fs.copyFileSync(src, path.join(refImagesDir, specName));
      fs.copyFileSync(src, path.join(uploadsRefDir, specName));
    } else {
      console.warn(`  [!] Eksik görsel: ${origName} -> ${specName}`);
    }
  }

  // Ek Spektral Görseller (ReferenceDocumentImages)
  const additionalImagesManifest = [];
  const extraImagesSql = [];
  let sortOrder = 6;

  for (const extra of doc.extraImages) {
    const src = path.join(srcTempDir, extra.file);
    if (fs.existsSync(src)) {
      const extraSpecName = `extra_${sortOrder}_${extra.typeName}.jpg`;
      fs.copyFileSync(src, path.join(buildRefDir, extraSpecName));
      fs.copyFileSync(src, path.join(refImagesDir, extraSpecName));
      fs.copyFileSync(src, path.join(uploadsRefDir, extraSpecName));

      additionalImagesManifest.push({
        channelType: extra.type,
        channelTypeName: extra.typeName,
        title: extra.title,
        archiveFileName: extraSpecName,
        description: extra.desc,
        wavelengthOrAngle: extra.angle,
        sortOrder: sortOrder
      });

      extraImagesSql.push({
        refId: doc.id,
        channelType: extra.type,
        title: extra.title,
        imagePath: `/Uploads/References/${docId}/${extraSpecName}`,
        description: extra.desc,
        wavelengthOrAngle: extra.angle,
        sortOrder: sortOrder
      });

      sortOrder++;
    }
  }

  // Manifest JSON
  const regions = getRegionsForDoc(doc);
  const nowIso = new Date().toISOString();
  const refManifest = {
    exportVersion: "1.0",
    documentId: doc.id,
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
    regions: regions,
    additionalImages: additionalImagesManifest
  };

  fs.writeFileSync(path.join(buildRefDir, 'manifest.json'), JSON.stringify(refManifest, null, 2), 'utf8');
  fs.writeFileSync(path.join(buildRefDir, 'regions.json'), JSON.stringify(regions, null, 2), 'utf8');

  // Arşiv (.refpkg) Oluşturma
  console.log('  [*] .refpkg ZIP arşivi oluşturuluyor...');
  const refPkgPath = path.join(desktopSahtecilikDir, doc.refPkgName);

  const psRefCmd = `powershell -NoProfile -Command "Add-Type -AssemblyName System.IO.Compression.FileSystem; if(Test-Path '${refPkgPath}'){ Remove-Item '${refPkgPath}' -Force }; [System.IO.Compression.ZipFile]::CreateFromDirectory('${buildRefDir}', '${refPkgPath}')"`;
  execSync(psRefCmd, { stdio: 'inherit' });
  console.log('    ✓ .refpkg oluşturuldu: ' + refPkgPath);

  // Kütüphane klasörlerine kopyala
  fs.copyFileSync(refPkgPath, path.join(offlineRefDir, doc.refPkgName));
  fs.copyFileSync(refPkgPath, path.join(repoPackagesDir, doc.refPkgName));

  // SQL Betiği
  const sqlPath = path.join(repoDir, 'Scripts', `insert_${docId}.sql`);
  let sql = `-- =========================================================================================
-- EdisonTD #${docId} - Brezilya ${doc.docType} (${doc.model}) Veritabanı Kayıt Betiği
-- Sistem: Sahtecilik Adli Belge İnceleme Laboratuvarı (Çoklu Spektral Mimari)
-- Oluşturulma Tarihi: ${new Date().toISOString()}
-- =========================================================================================

SET NOCOUNT ON;

-- 1. Referans Belge Kaydını Ekle / Güncelle
IF NOT EXISTS (SELECT 1 FROM ReferenceDocuments WHERE Id = ${doc.id})
BEGIN
    SET IDENTITY_INSERT ReferenceDocuments ON;
    INSERT INTO ReferenceDocuments (
        Id,
        Country,
        DocumentType,
        Description,
        VisibleImagePath,
        UvImagePath,
        IrImagePath,
        WatermarkImagePath,
        MicroPrintImagePath,
        CreatedBy,
        CreatedBySicil,
        CreatedGate,
        SharingScope,
        CreatedAt,
        UpdatedAt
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
        N'Naşit DAYAN',
        N'313258',
        N'ANTALYA GAZİPAŞA HAVA LİMANI',
        N'GateOnly',
        GETDATE(),
        GETDATE()
    );
    SET IDENTITY_INSERT ReferenceDocuments OFF;
    PRINT N'✓ [${doc.id}] Brezilya ${doc.docType} Referans Belgesi Eklendi.';
END
ELSE
BEGIN
    UPDATE ReferenceDocuments
    SET Country = N'${doc.country}',
        DocumentType = N'${doc.docType}',
        Description = N'${doc.description.replace(/'/g, "''")}',
        VisibleImagePath = N'/Uploads/References/${docId}/vis.jpg',
        UvImagePath = N'/Uploads/References/${docId}/uv.jpg',
        IrImagePath = N'/Uploads/References/${docId}/ir.jpg',
        WatermarkImagePath = N'/Uploads/References/${docId}/watermark.jpg',
        MicroPrintImagePath = N'/Uploads/References/${docId}/microprint.jpg',
        UpdatedAt = GETDATE()
    WHERE Id = ${doc.id};
    PRINT N'✓ [${doc.id}] Brezilya ${doc.docType} Referans Belgesi Güncellendi.';
END;

-- 2. Güvenlik Bölgelerini (DocumentRegions) Ekle
DELETE FROM DocumentRegions WHERE ReferenceDocumentId = ${doc.id};

INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES
`;

  const regionSqlValues = regions.map(r => {
    const customName = r.customRegionName ? `N'${r.customRegionName.replace(/'/g, "''")}'` : 'NULL';
    return `    (${doc.id}, ${r.regionType}, ${customName}, ${r.x}, ${r.y}, ${r.width}, ${r.height})`;
  });

  sql += regionSqlValues.join(',\n') + ';\n';
  sql += `PRINT N'✓ [${doc.id}] ${regions.length} Adet Adli Güvenlik Bölgesi Kaydedildi.';\n\n`;

  // 3. Çoklu Spektral Görselleri (ReferenceDocumentImages) Ekle
  sql += `-- 3. Çoklu Spektral ve Ek Görselleri (ReferenceDocumentImages) Ekle
IF EXISTS (SELECT 1 FROM sys.tables WHERE name = 'ReferenceDocumentImages')
BEGIN
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = ${doc.id};

    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt)
    VALUES
        (${doc.id}, 0, N'Görünür Beyaz Işık (VIS)', N'/Uploads/References/${docId}/vis.jpg', N'Standart beyaz ışık altında genel biyoveri sayfası', NULL, 1, GETDATE()),
        (${doc.id}, 1, N'Uzun Dalga UV (365 nm)', N'/Uploads/References/${docId}/uv.jpg', N'365 nm UV altında floresan emisyon ve lif reaksiyonları', N'365 nm', 2, GETDATE()),
        (${doc.id}, 4, N'Kızılötesi (IR / 850 nm)', N'/Uploads/References/${docId}/ir.jpg', N'Kızılötesi emici/geçirgen mürekkep kontrolü', N'850 nm', 3, GETDATE()),
        (${doc.id}, 5, N'Filigran / İletilen Işık', N'/Uploads/References/${docId}/watermark.jpg', N'Kağıt hamuruna gömülü güvenlik filigranı', N'İletilen Işık', 4, GETDATE()),
        (${doc.id}, 6, N'Mikrobaskı Detayı', N'/Uploads/References/${docId}/microprint.jpg', N'Yüksek optik büyütmeyle mikrometin ve portre detayları', NULL, 5, GETDATE())`;

  if (extraImagesSql.length > 0) {
    for (const extra of extraImagesSql) {
      const descVal = extra.description ? `N'${extra.description.replace(/'/g, "''")}'` : 'NULL';
      const angleVal = extra.wavelengthOrAngle ? `N'${extra.wavelengthOrAngle.replace(/'/g, "''")}'` : 'NULL';
      sql += `,\n        (${doc.id}, ${extra.channelType}, N'${extra.title.replace(/'/g, "''")}', N'${extra.imagePath}', ${descVal}, ${angleVal}, ${extra.sortOrder}, GETDATE())`;
    }
  }

  sql += `;\n    PRINT N'✓ [${doc.id}] ${5 + extraImagesSql.length} Adet Spektral Görsel ReferenceDocumentImages Tablosuna Kaydedildi.';\nEND;\n`;

  fs.writeFileSync(sqlPath, sql, 'utf8');
  console.log('    ✓ SQL betiği oluşturuldu: ' + sqlPath + '\n');
}

// Tüm belgeleri işle
for (const doc of brazilDocuments) {
  processDocument(doc);
}

// Tüm SQL'leri birleştir
const combinedSql = brazilDocuments.map(d => fs.readFileSync(path.join(repoDir, 'Scripts', `insert_${d.id}.sql`), 'utf8')).join('\n\n-- ==========================================\n\n');
const combinedSqlPath = path.join(repoDir, 'Scripts', 'insert_all_brazil_9.sql');
fs.writeFileSync(combinedSqlPath, combinedSql, 'utf8');
console.log('✓ Birleşik SQL betiği oluşturuldu: ' + combinedSqlPath);

console.log('\n=== BREZİLYA 9 ADET REFERANS BELGE PAKETLEME İŞLEMİ BAŞARIYLA TAMAMLANDI ===');
