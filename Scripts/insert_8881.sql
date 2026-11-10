-- =========================================================================================
-- EdisonTD #8881 - Belçika Avrupa Birliği Vize Etiketi (002 - EU-visa model BNL (Sticker)) Veritabanı Kayıt Betiği
-- Veritabanı: PasaportDB (veya CEZA)
-- Oluşturulma Tarihi: 2026-11-09T22:29:17.582Z
-- =========================================================================================

SET NOCOUNT ON;

-- 1. Referans Belge Kaydını Ekle / Güncelle
IF NOT EXISTS (SELECT 1 FROM ReferenceDocuments WHERE Id = 8881)
BEGIN
    SET IDENTITY_INSERT ReferenceDocuments ON;
    INSERT INTO ReferenceDocuments (
        Id, Country, DocumentType, Description,
        VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath,
        CreatedAt, CreatedBy, CreatedBySicil, CreatedGate, SharingScope
    )
    VALUES (
        8881,
        N'Belçika',
        N'Avrupa Birliği Vize Etiketi',
        N'Belçika Ortak Avrupa Birliği Vize Etiketi (EU-Visa Model BNL) [EdisonTD: 504.VSA.002.S.0 - No: 8881]. Çok renkli güvenlik kağıdı, optik değişken kinegram, mikroyazı ("EU" ve "B"), gizli görüntü (latent image), görünmez UV güvenlik lifleri ve ICAO 9303 vize MRZ bandı içeren adli referans vize kaydı.',
        N'/Uploads/References/8881/vis.jpg',
        N'/Uploads/References/8881/uv.jpg',
        N'/Uploads/References/8881/ir.jpg',
        N'/Uploads/References/8881/watermark.jpg',
        N'/Uploads/References/8881/microprint.jpg',
        GETDATE(),
        N'Naşit DAYAN',
        N'313258',
        N'ANTALYA GAZİPAŞA HAVA LİMANI',
        N'GateOnly'
    );
    SET IDENTITY_INSERT ReferenceDocuments OFF;
    PRINT N'ReferenceDocuments: 8881 nolu Belçika belgesi başarıyla eklendi.';
END
ELSE
BEGIN
    UPDATE ReferenceDocuments SET
        Country = N'Belçika',
        DocumentType = N'Avrupa Birliği Vize Etiketi',
        Description = N'Belçika Ortak Avrupa Birliği Vize Etiketi (EU-Visa Model BNL) [EdisonTD: 504.VSA.002.S.0 - No: 8881]. Çok renkli güvenlik kağıdı, optik değişken kinegram, mikroyazı ("EU" ve "B"), gizli görüntü (latent image), görünmez UV güvenlik lifleri ve ICAO 9303 vize MRZ bandı içeren adli referans vize kaydı.',
        VisibleImagePath = N'/Uploads/References/8881/vis.jpg',
        UvImagePath = N'/Uploads/References/8881/uv.jpg',
        IrImagePath = N'/Uploads/References/8881/ir.jpg',
        WatermarkImagePath = N'/Uploads/References/8881/watermark.jpg',
        MicroPrintImagePath = N'/Uploads/References/8881/microprint.jpg',
        SharingScope = N'GateOnly'
    WHERE Id = 8881;
    PRINT N'ReferenceDocuments: 8881 nolu Belçika belgesi güncellendi.';
END

-- 2. Adli İnceleme Bölgelerini (DocumentRegions) Yenile
DELETE FROM DocumentRegions WHERE ReferenceDocumentId = 8881;

INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (8881, 1, N'Vize Numarası (Sağ Üst Bölge)', 1350, 120, 600, 120);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (8881, 2, N'Hamili Bilgileri Alanı (Ad, Soyad, Pasaport No)', 250, 480, 900, 120);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (8881, 3, N'Vize Geçerlilik Bitiş Tarihi', 900, 300, 550, 120);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (8881, 5, N'ICAO 9303 Formatlı 2 Satırlı Vize MRZ Alanı', 80, 1200, 1940, 260);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (8881, 7, N'Optik Değişken Kinegram Güvenlik Cihazı', 1450, 350, 550, 750);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (8881, 7, N'Floresan Güvenlik Lifleri (Mavi/Kırmızı/Yeşil)', 200, 200, 1500, 900);

PRINT N'DocumentRegions: 8881 için 6 adet adli güvenlik bölgesi tanımlandı.';
PRINT N'Tamamlandı.';
