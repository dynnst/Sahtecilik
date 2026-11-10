-- =========================================================================================
-- EdisonTD #9637 - Avusturya Biyometrik Pasaportu (Model 2023) Veritabanı Kayıt Betiği
-- Veritabanı: PasaportDB (veya CEZA)
-- Oluşturulma Tarihi: 2026-11-09 23:29:59
-- =========================================================================================

SET NOCOUNT ON;

-- 1. Referans Belge Kaydını Ekle / Güncelle
IF NOT EXISTS (SELECT 1 FROM ReferenceDocuments WHERE Id = 9637)
BEGIN
    SET IDENTITY_INSERT ReferenceDocuments ON;
    INSERT INTO ReferenceDocuments (
        Id, Country, DocumentType, Description,
        VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath,
        CreatedAt, CreatedBy, CreatedBySicil, CreatedGate, SharingScope
    )
    VALUES (
        9637,
        N'Avusturya',
        N'Ulusal Biyometrik Pasaport',
        N'Avusturya Ulusal Biyometrik Pasaportu (Model 2023 - 34 Sayfa) [EdisonTD Ref: 503.NAP.013.S.0 - No: 9637] - 01.12.2023. Polikarbonat kimlik kartı, menteşeli dikiş yapısı (Mavi, Pembe, Beyaz iplik), O.V.I. optik değişken mürekkep, konumlandırılmış filigran, UV floresan reaksiyonları ve ICAO 9303 TD3 2-satırlı MRZ bandı içeren adli altın standart referans belge kaydı.',
        N'/Uploads/References/9637/vis.jpg',
        N'/Uploads/References/9637/uv.jpg',
        N'/Uploads/References/9637/ir.jpg',
        N'/Uploads/References/9637/watermark.jpg',
        N'/Uploads/References/9637/microprint.jpg',
        GETDATE(),
        N'Naşit DAYAN',
        N'313258',
        N'ANTALYA GAZİPAŞA HAVA LİMANI',
        N'GateOnly'
    );
    SET IDENTITY_INSERT ReferenceDocuments OFF;
    PRINT N'ReferenceDocuments: 9637 nolu Avusturya Pasaportu başarıyla eklendi.';
END
ELSE
BEGIN
    UPDATE ReferenceDocuments SET
        Country = N'Avusturya',
        DocumentType = N'Ulusal Biyometrik Pasaport',
        Description = N'Avusturya Ulusal Biyometrik Pasaportu (Model 2023 - 34 Sayfa) [EdisonTD Ref: 503.NAP.013.S.0 - No: 9637] - 01.12.2023. Polikarbonat kimlik kartı, menteşeli dikiş yapısı (Mavi, Pembe, Beyaz iplik), O.V.I. optik değişken mürekkep, konumlandırılmış filigran, UV floresan reaksiyonları ve ICAO 9303 TD3 2-satırlı MRZ bandı içeren adli altın standart referans belge kaydı.',
        VisibleImagePath = N'/Uploads/References/9637/vis.jpg',
        UvImagePath = N'/Uploads/References/9637/uv.jpg',
        IrImagePath = N'/Uploads/References/9637/ir.jpg',
        WatermarkImagePath = N'/Uploads/References/9637/watermark.jpg',
        MicroPrintImagePath = N'/Uploads/References/9637/microprint.jpg',
        SharingScope = N'GateOnly'
    WHERE Id = 9637;
    PRINT N'ReferenceDocuments: 9637 nolu Avusturya Pasaportu güncellendi.';
END

-- 2. Adli İnceleme Bölgelerini (DocumentRegions) Yenile
DELETE FROM DocumentRegions WHERE ReferenceDocumentId = 9637;

INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9637, 0, N'Biyometrik Hamili Fotoğrafı (Lazer Kazıma ve Gri Tonlamalı Dijital Baskı)', 140, 330, 520, 710);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9637, 1, N'Pasaport Numarası (Sağ Üst ve Lazer Perforasyon)', 1380, 110, 560, 120);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9637, 2, N'Doğum Tarihi Alanı (Date of Birth)', 710, 630, 500, 80);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9637, 3, N'Son Geçerlilik Tarihi (Date of Expiry)', 710, 960, 500, 80);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9637, 4, N'3 Renkli Cilt Dikiş İpliği (Mavi, Pembe, Beyaz) ve Polikarbonat Menteşe', 10, 20, 80, 1430);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9637, 5, N'ICAO 9303 TD3 2-Satırlı Makine Okunabilir Alan (MRZ Bandı)', 70, 1160, 1960, 270);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9637, 7, N'Optik Değişken Mürekkep (O.V.I. - Değişken Renk Efekti)', 1480, 560, 460, 340);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9637, 7, N'Difraktif Optik Değişken Güvenlik Cihazı (DOVID / Kinegram)', 480, 340, 460, 440);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9637, 7, N'Konumlandırılmış Çok Tonlu Filigran (Watermark) ve Güvenlik Altyapısı', 720, 240, 700, 600);

PRINT N'DocumentRegions: 9 adet adli güvenlik bölgesi başarıyla kaydedildi.';
