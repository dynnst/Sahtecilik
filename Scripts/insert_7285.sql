-- =========================================================================================
-- EdisonTD #7285 - Belçika Özel Yabancı Kimlik Kartı (003 - Special ID card) Veritabanı Kayıt Betiği
-- Veritabanı: PasaportDB (veya CEZA)
-- Oluşturulma Tarihi: 2026-11-09T22:29:20.415Z
-- =========================================================================================

SET NOCOUNT ON;

-- 1. Referans Belge Kaydını Ekle / Güncelle
IF NOT EXISTS (SELECT 1 FROM ReferenceDocuments WHERE Id = 7285)
BEGIN
    SET IDENTITY_INSERT ReferenceDocuments ON;
    INSERT INTO ReferenceDocuments (
        Id, Country, DocumentType, Description,
        VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath,
        CreatedAt, CreatedBy, CreatedBySicil, CreatedGate, SharingScope
    )
    VALUES (
        7285,
        N'Belçika',
        N'Özel Yabancı Kimlik Kartı',
        N'Belçika Özel Yabancı Kimlik Kartı (Special ID Card - Model 003) [EdisonTD: 504.AIC.003.S.0 - No: 7285]. Sentetik gövde, optik değişken elemanlar, siyah-beyaz entegre portre, arka yüz TD1 MRZ ve Kırmızı ile Beyaz/Mavi çift renkli UV floresan korumalı adli referans yabancı kimlik kartı kaydı.',
        N'/Uploads/References/7285/vis.jpg',
        N'/Uploads/References/7285/uv.jpg',
        N'/Uploads/References/7285/ir.jpg',
        N'/Uploads/References/7285/watermark.jpg',
        N'/Uploads/References/7285/microprint.jpg',
        GETDATE(),
        N'Naşit DAYAN',
        N'313258',
        N'ANTALYA GAZİPAŞA HAVA LİMANI',
        N'GateOnly'
    );
    SET IDENTITY_INSERT ReferenceDocuments OFF;
    PRINT N'ReferenceDocuments: 7285 nolu Belçika belgesi başarıyla eklendi.';
END
ELSE
BEGIN
    UPDATE ReferenceDocuments SET
        Country = N'Belçika',
        DocumentType = N'Özel Yabancı Kimlik Kartı',
        Description = N'Belçika Özel Yabancı Kimlik Kartı (Special ID Card - Model 003) [EdisonTD: 504.AIC.003.S.0 - No: 7285]. Sentetik gövde, optik değişken elemanlar, siyah-beyaz entegre portre, arka yüz TD1 MRZ ve Kırmızı ile Beyaz/Mavi çift renkli UV floresan korumalı adli referans yabancı kimlik kartı kaydı.',
        VisibleImagePath = N'/Uploads/References/7285/vis.jpg',
        UvImagePath = N'/Uploads/References/7285/uv.jpg',
        IrImagePath = N'/Uploads/References/7285/ir.jpg',
        WatermarkImagePath = N'/Uploads/References/7285/watermark.jpg',
        MicroPrintImagePath = N'/Uploads/References/7285/microprint.jpg',
        SharingScope = N'GateOnly'
    WHERE Id = 7285;
    PRINT N'ReferenceDocuments: 7285 nolu Belçika belgesi güncellendi.';
END

-- 2. Adli İnceleme Bölgelerini (DocumentRegions) Yenile
DELETE FROM DocumentRegions WHERE ReferenceDocumentId = 7285;

INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (7285, 0, N'Biyometrik Renkli Portre ve OVD Güvenlik Elemanı', 100, 250, 550, 750);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (7285, 1, N'Kimlik Kartı / Belge Numarası', 1300, 150, 650, 150);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (7285, 2, N'Doğum Tarihi (Date of Birth)', 750, 550, 500, 90);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (7285, 3, N'Son Geçerlilik Tarihi (Date of Expiry)', 750, 880, 500, 90);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (7285, 5, N'ICAO 9303 TD1 3-Satırlı MRZ Alanı (Arka Yüz)', 80, 1000, 1940, 280);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (7285, 7, N'Biyometrik Çip ve Optik Değişken Eleman (OVD)', 1350, 450, 600, 450);

PRINT N'DocumentRegions: 7285 için 6 adet adli güvenlik bölgesi tanımlandı.';
PRINT N'Tamamlandı.';
