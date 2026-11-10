const fs = require('fs');
const path = require('path');
const { execSync } = require('child_process');

console.log('=== Bosna-Hersek 6 Adet Referans Belge Paketi Üretici Başlatıldı ===\n');

const repoDir = path.resolve(__dirname, '..');
const desktopSahtecilikDir = 'C:\\Users\\fb\\Desktop\\SAHTECİLİK PAKETLER';
const offlineRefDir = path.join(repoDir, 'Sahtecilik', 'App_Data', 'OfflineReferenceImages');
const repoPackagesDir = path.join(repoDir, 'Scripts', 'packages');

[desktopSahtecilikDir, offlineRefDir, repoPackagesDir].forEach(d => {
  if (!fs.existsSync(d)) fs.mkdirSync(d, { recursive: true });
});

const bosniaDocuments = [
  // 1. 7915 - Ulusal Pasaport (Model 2014)
  {
    id: 7915,
    country: 'Bosna-Hersek',
    docType: 'Pasaport',
    docCode: '563.NAP.010.S.0',
    model: 'Model 2014 (010)',
    refPkgName: 'CEZAM_RefPkg_Bosna_Hersek_Ulusal_Pasaport_7915.refpkg',
    description: 'Bosna-Hersek Ulusal Biyometrik Pasaportu (Model 2014 - e-Passport) [EdisonTD: 563.NAP.010.S.0 - No: 7915]. Koyu lacivert sentetik kapak, 34 sayfa, polikarbonat biyoveri sayfası, ICAO TD3 MRZ bandı, emniyet filigranı, mikroçip ve 365 nm UV altında floresan emisyon korumalı adli referans belge kaydı.',
    spectralMap: {
      'vis.jpg': '3e2c0d51-db33-4672-bcc5-c7c631b15800-7915-image.jpg',
      'uv.jpg': 'f1d55e22-1293-44aa-9c29-bcf9f24510c3-7915-image.jpg',
      'ir.jpg': 'e62ce72c-b672-4479-bab3-8e3b76b5a8e0-7915-image.jpg',
      'watermark.jpg': '24830b57-066c-41b9-8f62-b83bca4d01e8-7915-image.jpg',
      'microprint.jpg': '9beec0c7-4c5a-43d3-98be-4edbd50c82c5-7915-image.jpg'
    },
    docKind: 'passport_2100'
  },

  // 2. 5437 - Biyometrik Kimlik Kartı (ICAO Model)
  {
    id: 5437,
    country: 'Bosna-Hersek',
    docType: 'Kimlik Kartı',
    docCode: '563.IDC.001.S.0',
    model: 'Model 001 (ICAO Model)',
    refPkgName: 'CEZAM_RefPkg_Bosna_Hersek_Kimlik_Karti_5437.refpkg',
    description: 'Bosna-Hersek Biyometrik Kimlik Kartı (ICAO Model Identity Card) [EdisonTD: 563.IDC.001.S.0 - No: 5437]. ID-1 polikarbonat format, gömülü temaslı çip, ön yüzde biyometrik lazer portre, arka yüzde 3 satırlı TD1 MRZ alanı, optik değişken güvenlik unsurları ve UV floresan reaksiyonlu adli referans kimlik kartı kaydı.',
    spectralMap: {
      'vis.jpg': 'ba690c86-5909-48e9-8322-7e018f660a27-5437-image.jpg',
      'uv.jpg': 'cc6a8213-478a-48c1-b78d-ef2014720b82-5437-image.jpg',
      'ir.jpg': '887b5483-9361-4bb7-a871-40a225add453-5437-image.jpg',
      'watermark.jpg': '877cb8c3-3734-4378-929a-ff575030bfb9-5437-image.jpg',
      'microprint.jpg': '0f5d477f-9ece-4a8f-927b-27089db8ba39-5437-image.jpg'
    },
    docKind: 'card_id1'
  },

  // 3. 6396 - Diplomatik Pasaport (Model 005)
  {
    id: 6396,
    country: 'Bosna-Hersek',
    docType: 'Diplomatik Pasaport',
    docCode: '563.DIP.005.S.0',
    model: 'Model 005 (Electronic Passport)',
    refPkgName: 'CEZAM_RefPkg_Bosna_Hersek_Diplomatik_Pasaport_6396.refpkg',
    description: 'Bosna-Hersek Diplomatik Pasaportu (Electronic Diplomatic Passport Model 005) [EdisonTD: 563.DIP.005.S.0 - No: 6396]. Koyu lacivert kapak üzeri altın yaldız diplomatik mühür, dikişli polikarbonat biyoveri sayfası, TD3 MRZ bandı, diplomatik vize filigranı ve çok renkli UV floresan korumalı adli referans belge kaydı.',
    spectralMap: {
      'vis.jpg': 'e8060e6e-8672-4da1-b6a9-277d856494eb-6396-image.jpg',
      'uv.jpg': 'dbfb0e89-12f5-4f9d-bb99-16b7f4e37510-6396-image.jpg',
      'ir.jpg': '57ef90b0-bd4e-4946-9864-57e9465643a3-6396-image.jpg',
      'watermark.jpg': '3227f6ff-b7e2-4c90-90ce-046b5f168471-6396-image.jpg',
      'microprint.jpg': '19d203c8-d143-4a71-980e-6da2ef7fe009-6396-image.jpg'
    },
    docKind: 'passport_1040'
  },

  // 4. 7453 - Yabancılar Seyahat Belgesi (Model 001)
  {
    id: 7453,
    country: 'Bosna-Hersek',
    docType: 'Yabancılar Seyahat Belgesi',
    docCode: '563.ALP.001.S.0',
    model: 'Model 001 (E-Travel Document)',
    refPkgName: 'CEZAM_RefPkg_Bosna_Hersek_Yabancilar_Seyahat_Belgesi_7453.refpkg',
    description: 'Bosna-Hersek Yabancılar Seyahat Belgesi (Alien Travel Document - Model 001) [EdisonTD: 563.ALP.001.S.0 - No: 7453]. Vatansızlar ve mülteciler için elektronik seyahat belgesi, laminasyonlu biyoveri sayfası, emniyet filigranı, özel dikiş ipliği ve UV emisyon korumalı adli referans seyahat belgesi kaydı.',
    spectralMap: {
      'vis.jpg': '4fddba8d-0935-48d2-928c-8ee27f9328eb-7453-image.jpg',
      'uv.jpg': '26685ec9-fb5a-4de6-88d4-b4ee85f1a950-7453-image.jpg',
      'ir.jpg': '5e75ad35-1d3b-4a56-90f7-839622ca7d4d-7453-image.jpg',
      'watermark.jpg': 'e269d432-bae0-47ad-b4be-619b08fe212f-7453-image.jpg',
      'microprint.jpg': '1d17c385-0f6d-4f91-9396-20d5463ce4a2-7453-image.jpg'
    },
    docKind: 'passport_1040'
  },

  // 5. 10259 - Vize Etiketi (Model 001 A Serisi)
  {
    id: 10259,
    country: 'Bosna-Hersek',
    docType: 'Vize',
    docCode: '563.VSA.001.S.0',
    model: 'Model 001 (A Series)',
    refPkgName: 'CEZAM_RefPkg_Bosna_Hersek_Vize_Etiketi_10259.refpkg',
    description: 'Bosna-Hersek Giriş Vizesi Etiketi (Visa Sticker - Model 001 A Series) [EdisonTD: 563.VSA.001.S.0 - No: 10259]. Kendinden yapışkanlı vize etiketi, kinegram optik elemanı, 2 satırlı MRZ bandı, gizli emniyet lifleri ve 365 nm UV ışık altında özel sarı-yeşil reaksiyonlu adli referans vize kaydı.',
    spectralMap: {
      'vis.jpg': '9482416e-0e7a-427c-8a48-ff1409ff262d-10259-image.jpg',
      'uv.jpg': 'e761e6a3-956a-4d21-b5b9-412152467e3b-10259-image.jpg',
      'ir.jpg': '6e73a863-3473-4f32-9a0d-af6c5a0436f9-10259-image.jpg',
      'watermark.jpg': '2abdae37-792e-4160-802f-317ab10f556e-10259-image.jpg',
      'microprint.jpg': '9b44ce03-4a08-4698-8b50-6f0e781ae30e-10259-image.jpg'
    },
    docKind: 'visa_2094'
  },

  // 6. 7892 - Yabancılar Seyahat Belgesi (Model 002)
  {
    id: 7892,
    country: 'Bosna-Hersek',
    docType: 'Seyahat Belgesi',
    docCode: '563.TRD.002.S.0',
    model: 'Model 002 (Aliens Travel Doc)',
    refPkgName: 'CEZAM_RefPkg_Bosna_Hersek_Seyahat_Belgesi_7892.refpkg',
    description: 'Bosna-Hersek Yabancılar Seyahat Belgesi (Travel Document for Aliens Model 002) [EdisonTD: 563.TRD.002.S.0 - No: 7892]. Yabancı uyruklular için tanzim edilen seyahat belgesi, laminasyonlu biyoveri sayfası, TD3 MRZ bandı, güvenlik zemin deseni ve UV floresan reaksiyonlu adli referans belge kaydı.',
    spectralMap: {
      'vis.jpg': 'c549b22e-ebcc-4f98-9eb9-56729bfce935-7892-image.jpg',
      'uv.jpg': '6df6d53e-899c-4db5-a46f-38287eaecfc2-7892-image.jpg',
      'ir.jpg': 'f495038e-e09a-450b-a7a1-b190855d2ba7-7892-image.jpg',
      'watermark.jpg': '6bf8b3db-d9c3-4cce-8943-28beb3990e93-7892-image.jpg',
      'microprint.jpg': '22dbf223-57e8-4cb5-9b13-3199666f6e6b-7892-image.jpg'
    },
    docKind: 'travel_1040'
  }
];

function getRegionsForDoc(doc) {
  if (doc.docKind === 'card_id1') {
    // 1040 x 656 ID-1 Card
    return [
      { regionType: 0, regionTypeName: 'Photo', customRegionName: 'Biyometrik Renkli Portre Fotoğrafı', x: 50, y: 120, width: 280, height: 380 },
      { regionType: 1, regionTypeName: 'PassportNumber', customRegionName: 'Kimlik Kartı Seri Numarası', x: 650, y: 70, width: 330, height: 75 },
      { regionType: 2, regionTypeName: 'BirthDate', customRegionName: 'Doğum Tarihi (Date of Birth)', x: 370, y: 270, width: 250, height: 45 },
      { regionType: 3, regionTypeName: 'ExpiryDate', customRegionName: 'Son Geçerlilik Tarihi (Expiry Date)', x: 370, y: 435, width: 250, height: 45 },
      { regionType: 5, regionTypeName: 'MrzLine', customRegionName: 'ICAO 9303 TD1 3-Satırlı MRZ Bandı (Arka Yüz)', x: 40, y: 490, width: 970, height: 140 },
      { regionType: 7, regionTypeName: 'Custom', customRegionName: 'Elektronik Temaslı Çip ve Hologram Alanı', x: 675, y: 225, width: 300, height: 225 }
    ];
  } else if (doc.docKind === 'visa_2094') {
    // 2094 x 1500 Visa Sticker
    return [
      { regionType: 1, regionTypeName: 'PassportNumber', customRegionName: 'Vize Seri Numarası (Sağ Üst Köşe)', x: 1350, y: 120, width: 600, height: 120 },
      { regionType: 2, regionTypeName: 'BirthDate', customRegionName: 'Hamili Bilgileri Alanı (Ad, Soyad, Uyruk)', x: 250, y: 480, width: 900, height: 120 },
      { regionType: 3, regionTypeName: 'ExpiryDate', customRegionName: 'Vize Geçerlilik Bitiş Tarihi (Until)', x: 900, y: 300, width: 550, height: 120 },
      { regionType: 5, regionTypeName: 'MrzLine', customRegionName: 'ICAO Standartlarında 2 Satırlı Vize MRZ Alanı', x: 80, y: 1200, width: 1940, height: 260 },
      { regionType: 7, regionTypeName: 'Custom', customRegionName: 'Optik Değişken Kinegram Güvenlik Cihazı', x: 1450, y: 350, width: 550, height: 750 },
      { regionType: 7, regionTypeName: 'Custom', customRegionName: 'Floresan Güvenlik Lifleri (Mavi/Kırmızı/Yeşil)', x: 200, y: 200, width: 1500, height: 900 }
    ];
  } else if (doc.docKind === 'passport_2100') {
    // 2100 x 1478 Passport Bio Page (7915)
    return [
      { regionType: 0, regionTypeName: 'Photo', customRegionName: 'Biyometrik Portre ve OVD Güvenlik Elemanı', x: 120, y: 350, width: 520, height: 710 },
      { regionType: 1, regionTypeName: 'PassportNumber', customRegionName: 'Pasaport Numarası (Sağ Üst Bölge)', x: 1350, y: 120, width: 580, height: 120 },
      { regionType: 2, regionTypeName: 'BirthDate', customRegionName: 'Doğum Tarihi (Date of Birth)', x: 700, y: 620, width: 500, height: 80 },
      { regionType: 3, regionTypeName: 'ExpiryDate', customRegionName: 'Son Geçerlilik Tarihi (Date of Expiry)', x: 700, y: 960, width: 500, height: 80 },
      { regionType: 4, regionTypeName: 'SewingThread', customRegionName: 'Cilt Dikiş İpliği ve Güvenlik Dikişi', x: 10, y: 20, width: 80, height: 1400 },
      { regionType: 5, regionTypeName: 'MrzLine', customRegionName: 'ICAO 9303 TD3 2-Satırlı Makine Okunabilir Alan (MRZ Bandı)', x: 60, y: 1150, width: 1960, height: 260 },
      { regionType: 7, regionTypeName: 'Custom', customRegionName: 'Vize Sayfaları Emniyet Filigranı ve UV Reaksiyonu', x: 700, y: 250, width: 700, height: 600 }
    ];
  } else if (doc.docKind === 'passport_1040') {
    // 1040 x 741 Passport Bio Page (6396, 7453)
    return [
      { regionType: 0, regionTypeName: 'Photo', customRegionName: 'Biyometrik Portre Fotoğrafı Alanı', x: 60, y: 175, width: 260, height: 355 },
      { regionType: 1, regionTypeName: 'PassportNumber', customRegionName: 'Pasaport Seri Numarası (Sağ Üst)', x: 670, y: 60, width: 290, height: 60 },
      { regionType: 2, regionTypeName: 'BirthDate', customRegionName: 'Doğum Tarihi (Date of Birth)', x: 350, y: 310, width: 250, height: 40 },
      { regionType: 3, regionTypeName: 'ExpiryDate', customRegionName: 'Son Geçerlilik Tarihi (Date of Expiry)', x: 350, y: 480, width: 250, height: 40 },
      { regionType: 4, regionTypeName: 'SewingThread', customRegionName: 'Cilt Dikiş İpliği Hattı', x: 5, y: 10, width: 40, height: 700 },
      { regionType: 5, regionTypeName: 'MrzLine', customRegionName: 'ICAO TD3 2 Satırlı MRZ Bandı', x: 30, y: 575, width: 980, height: 130 },
      { regionType: 7, regionTypeName: 'Custom', customRegionName: 'Güvenlik Filigranı ve Zemin Deseni', x: 350, y: 125, width: 350, height: 300 }
    ];
  } else {
    // 1040 x 410 Travel Doc (7892)
    return [
      { regionType: 0, regionTypeName: 'Photo', customRegionName: 'Biyometrik Portre Fotoğrafı', x: 50, y: 90, width: 250, height: 230 },
      { regionType: 1, regionTypeName: 'PassportNumber', customRegionName: 'Belge Numarası', x: 670, y: 35, width: 290, height: 40 },
      { regionType: 2, regionTypeName: 'BirthDate', customRegionName: 'Doğum Tarihi (Date of Birth)', x: 330, y: 170, width: 250, height: 30 },
      { regionType: 3, regionTypeName: 'ExpiryDate', customRegionName: 'Son Geçerlilik Tarihi (Expiry)', x: 330, y: 255, width: 250, height: 30 },
      { regionType: 5, regionTypeName: 'MrzLine', customRegionName: 'ICAO Standartlarında MRZ Alanı', x: 25, y: 320, width: 990, height: 75 },
      { regionType: 7, regionTypeName: 'Custom', customRegionName: 'Zemin Baskı ve UV Güvenlik Deseni', x: 330, y: 70, width: 350, height: 180 }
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

  // Spektral Görselleri (vis, uv, ir, watermark, microprint) kopyala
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

  // Sahtecilik Referans Belge Paketi (.refpkg) JSON Dosyaları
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
    regions: regions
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
-- EdisonTD #${docId} - Bosna-Hersek ${doc.docType} (${doc.model}) Veritabanı Kayıt Betiği
-- Sistem: Sahtecilik Adli Belge İnceleme Laboratuvarı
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
    PRINT N'✓ [${doc.id}] Bosna-Hersek ${doc.docType} Referans Belgesi Eklendi.';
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
    PRINT N'✓ [${doc.id}] Bosna-Hersek ${doc.docType} Referans Belgesi Güncellendi.';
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
  sql += `PRINT N'✓ [${doc.id}] ${regions.length} Adet Adli Güvenlik Bölgesi Kaydedildi.';\n`;

  fs.writeFileSync(sqlPath, sql, 'utf8');
  console.log('    ✓ SQL betiği oluşturuldu: ' + sqlPath + '\n');
}

// Tüm belgeleri işle
for (const doc of bosniaDocuments) {
  processDocument(doc);
}

// Tüm SQL'leri birleştir
const combinedSql = bosniaDocuments.map(d => fs.readFileSync(path.join(repoDir, 'Scripts', `insert_${d.id}.sql`), 'utf8')).join('\n\n-- ==========================================\n\n');
const combinedSqlPath = path.join(repoDir, 'Scripts', 'insert_all_bosnia_6.sql');
fs.writeFileSync(combinedSqlPath, combinedSql, 'utf8');
console.log('✓ Birleşik SQL betiği oluşturuldu: ' + combinedSqlPath);

console.log('\n=== BOSNA-HERSEK 6 ADET REFERANS BELGE PAKETLEME İŞLEMİ BAŞARIYLA TAMAMLANDI ===');
