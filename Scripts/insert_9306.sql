-- =========================================================================================
-- EdisonTD #9306 - Avusturya Ulusal Kimlik Kartı (Model 2021) Veritabanı Kayıt Betiği
-- Veritabanı: PasaportDB (veya CEZA)
-- Oluşturulma Tarihi: 2026-11-09T20:41:42.973Z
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
        N'Avusturya Ulusal Kimlik Kartı (Model 2021 - ID-1 Format) [EdisonTD Ref: 503.IDC.009.S.0 - No: 9306] - 01.08.2021/01.08.2031 (10 Yıl). Çok katmanlı polikarbonat gövde, optik şeffaf pencere, lazer kazıma gri tonlamalı portre, OVD elemanı, ICAO TD1 3-satırlı MRZ bandı ve çok renkli UV floresan korumalı adli altın standart referans belge kaydı.',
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
        Description = N'Avusturya Ulusal Kimlik Kartı (Model 2021 - ID-1 Format) [EdisonTD Ref: 503.IDC.009.S.0 - No: 9306] - 01.08.2021/01.08.2031 (10 Yıl). Çok katmanlı polikarbonat gövde, optik şeffaf pencere, lazer kazıma gri tonlamalı portre, OVD elemanı, ICAO TD1 3-satırlı MRZ bandı ve çok renkli UV floresan korumalı adli altın standart referans belge kaydı.',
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

INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9306, 0, N'Biyometrik Hamili Fotoğrafı (Lazer Kazıma Gri Tonlamalı Baskı)', 100, 290, 480, 650);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9306, 1, N'Belge Numarası (Document Number / Lazer Perforasyon)', 1350, 100, 650, 130);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9306, 2, N'Doğum Tarihi Alanı (Geburtsdatum / Date of Birth)', 620, 560, 460, 90);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9306, 3, N'Son Geçerlilik Tarihi (Gültig bis / Expiry Date - 10 Yıl)', 620, 840, 480, 90);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9306, 5, N'ICAO 9303 TD1 3-Satırlı Makine Okunabilir Alan (MRZ Bandı)', 60, 920, 1980, 360);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9306, 7, N'Şeffaf Güvenlik Penceresi (Clear Transparent Window)', 1540, 430, 460, 480);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9306, 7, N'Difraktif OVD Elemanı ve Hayalet Görüntü (Ghost Image)', 420, 320, 350, 420);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9306, 7, N'Hamili İmzası Alanı (Lazer Kazıma İmza)', 620, 1020, 650, 180);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9306, 7, N'Dokunsal Rölyef Kabartma (Tactile Laser Embossed Relief)', 120, 960, 460, 260);

PRINT N'DocumentRegions: 9 adet adli güvenlik bölgesi başarıyla kaydedildi.';
