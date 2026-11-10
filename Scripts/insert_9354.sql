-- =========================================================================================
-- EdisonTD #9354 - Belçika Kimlik Kartı (Almanca) (025 - Model 2021 (Almanca)) Veritabanı Kayıt Betiği
-- Veritabanı: PasaportDB (veya CEZA)
-- Oluşturulma Tarihi: 2026-11-09T22:28:54.010Z
-- =========================================================================================

SET NOCOUNT ON;

-- 1. Referans Belge Kaydını Ekle / Güncelle
IF NOT EXISTS (SELECT 1 FROM ReferenceDocuments WHERE Id = 9354)
BEGIN
    SET IDENTITY_INSERT ReferenceDocuments ON;
    INSERT INTO ReferenceDocuments (
        Id, Country, DocumentType, Description,
        VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath,
        CreatedAt, CreatedBy, CreatedBySicil, CreatedGate, SharingScope
    )
    VALUES (
        9354,
        N'Belçika',
        N'Kimlik Kartı (Almanca)',
        N'Belçika Biyometrik Kimlik Kartı (Model 2021 - Birinci Dil Almanca) [EdisonTD: 504.IDC.025.S.0 - No: 9354]. ID-1 polikarbonat gövde, temassız/temaslı biyometrik çip, dokunsal kabartma desenleri, entegre renkli portre, arka yüz 3-satırlı ICAO TD1 MRZ ve Yeşil/Sarı UV floresan korumalı adli referans kart kaydı.',
        N'/Uploads/References/9354/vis.jpg',
        N'/Uploads/References/9354/uv.jpg',
        N'/Uploads/References/9354/ir.jpg',
        N'/Uploads/References/9354/watermark.jpg',
        N'/Uploads/References/9354/microprint.jpg',
        GETDATE(),
        N'Naşit DAYAN',
        N'313258',
        N'ANTALYA GAZİPAŞA HAVA LİMANI',
        N'GateOnly'
    );
    SET IDENTITY_INSERT ReferenceDocuments OFF;
    PRINT N'ReferenceDocuments: 9354 nolu Belçika belgesi başarıyla eklendi.';
END
ELSE
BEGIN
    UPDATE ReferenceDocuments SET
        Country = N'Belçika',
        DocumentType = N'Kimlik Kartı (Almanca)',
        Description = N'Belçika Biyometrik Kimlik Kartı (Model 2021 - Birinci Dil Almanca) [EdisonTD: 504.IDC.025.S.0 - No: 9354]. ID-1 polikarbonat gövde, temassız/temaslı biyometrik çip, dokunsal kabartma desenleri, entegre renkli portre, arka yüz 3-satırlı ICAO TD1 MRZ ve Yeşil/Sarı UV floresan korumalı adli referans kart kaydı.',
        VisibleImagePath = N'/Uploads/References/9354/vis.jpg',
        UvImagePath = N'/Uploads/References/9354/uv.jpg',
        IrImagePath = N'/Uploads/References/9354/ir.jpg',
        WatermarkImagePath = N'/Uploads/References/9354/watermark.jpg',
        MicroPrintImagePath = N'/Uploads/References/9354/microprint.jpg',
        SharingScope = N'GateOnly'
    WHERE Id = 9354;
    PRINT N'ReferenceDocuments: 9354 nolu Belçika belgesi güncellendi.';
END

-- 2. Adli İnceleme Bölgelerini (DocumentRegions) Yenile
DELETE FROM DocumentRegions WHERE ReferenceDocumentId = 9354;

INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9354, 0, N'Biyometrik Renkli Portre ve OVD Güvenlik Elemanı', 100, 250, 550, 750);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9354, 1, N'Kimlik Kartı / Belge Numarası', 1300, 150, 650, 150);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9354, 2, N'Doğum Tarihi (Date of Birth)', 750, 550, 500, 90);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9354, 3, N'Son Geçerlilik Tarihi (Date of Expiry)', 750, 880, 500, 90);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9354, 5, N'ICAO 9303 TD1 3-Satırlı MRZ Alanı (Arka Yüz)', 80, 1000, 1940, 280);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9354, 7, N'Biyometrik Çip ve Optik Değişken Eleman (OVD)', 1350, 450, 600, 450);

PRINT N'DocumentRegions: 9354 için 6 adet adli güvenlik bölgesi tanımlandı.';
PRINT N'Tamamlandı.';
