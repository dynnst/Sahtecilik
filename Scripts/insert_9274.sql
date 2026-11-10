-- =========================================================================================
-- EdisonTD #9274 - Belarus Kimlik Kartı (001 - Model 2021) Veritabanı Kayıt Betiği
-- Veritabanı: PasaportDB (veya CEZA)
-- Oluşturulma Tarihi: 2026-11-09T22:01:53.420Z
-- =========================================================================================

SET NOCOUNT ON;

-- 1. Referans Belge Kaydını Ekle / Güncelle
IF NOT EXISTS (SELECT 1 FROM ReferenceDocuments WHERE Id = 9274)
BEGIN
    SET IDENTITY_INSERT ReferenceDocuments ON;
    INSERT INTO ReferenceDocuments (
        Id, Country, DocumentType, Description,
        VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath,
        CreatedAt, CreatedBy, CreatedBySicil, CreatedGate, SharingScope
    )
    VALUES (
        9274,
        N'Belarus',
        N'Kimlik Kartı',
        N'Belarus Ulusal Biyometrik Kimlik Kartı (Model 2021 - ID-1 Format) [EdisonTD: 541.IDC.001.S.0 - No: 9274]. Polikarbonat katmanlı yapı, entegre temaslı/temassız çip, optik değişken güvenlik unsurları (OVD), lazer/renkli entegre portre, arka yüz 3-satırlı ICAO TD1 MRZ ve Yeşil/Kırmızı çift renkli UV floresan korumalı adli referans kart kaydı.',
        N'/Uploads/References/9274/vis.jpg',
        N'/Uploads/References/9274/uv.jpg',
        N'/Uploads/References/9274/ir.jpg',
        N'/Uploads/References/9274/watermark.jpg',
        N'/Uploads/References/9274/microprint.jpg',
        GETDATE(),
        N'Naşit DAYAN',
        N'313258',
        N'ANTALYA GAZİPAŞA HAVA LİMANI',
        N'GateOnly'
    );
    SET IDENTITY_INSERT ReferenceDocuments OFF;
    PRINT N'ReferenceDocuments: 9274 nolu Belarus belgesi başarıyla eklendi.';
END
ELSE
BEGIN
    UPDATE ReferenceDocuments SET
        Country = N'Belarus',
        DocumentType = N'Kimlik Kartı',
        Description = N'Belarus Ulusal Biyometrik Kimlik Kartı (Model 2021 - ID-1 Format) [EdisonTD: 541.IDC.001.S.0 - No: 9274]. Polikarbonat katmanlı yapı, entegre temaslı/temassız çip, optik değişken güvenlik unsurları (OVD), lazer/renkli entegre portre, arka yüz 3-satırlı ICAO TD1 MRZ ve Yeşil/Kırmızı çift renkli UV floresan korumalı adli referans kart kaydı.',
        VisibleImagePath = N'/Uploads/References/9274/vis.jpg',
        UvImagePath = N'/Uploads/References/9274/uv.jpg',
        IrImagePath = N'/Uploads/References/9274/ir.jpg',
        WatermarkImagePath = N'/Uploads/References/9274/watermark.jpg',
        MicroPrintImagePath = N'/Uploads/References/9274/microprint.jpg',
        SharingScope = N'GateOnly'
    WHERE Id = 9274;
    PRINT N'ReferenceDocuments: 9274 nolu Belarus belgesi güncellendi.';
END

-- 2. Adli İnceleme Bölgelerini (DocumentRegions) Yenile
DELETE FROM DocumentRegions WHERE ReferenceDocumentId = 9274;

INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9274, 0, N'Biyometrik Renkli Portre ve OVD Güvenlik Elemanı', 100, 250, 550, 750);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9274, 1, N'Kimlik Kartı Numarası (Belge No)', 1300, 150, 650, 150);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9274, 2, N'Doğum Tarihi (Date of Birth)', 750, 550, 500, 90);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9274, 3, N'Son Geçerlilik Tarihi (10 Yıl)', 750, 880, 500, 90);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9274, 5, N'ICAO 9303 TD1 3-Satırlı MRZ Alanı (Arka Yüz)', 80, 1000, 1940, 280);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9274, 7, N'Optik Değişken Güvenlik Unsuru ve Biyometrik Çip', 1350, 450, 600, 450);

PRINT N'DocumentRegions: 9274 için 6 adet adli güvenlik bölgesi tanımlandı.';
PRINT N'Tamamlandı.';
