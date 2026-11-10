-- =========================================================================================
-- EdisonTD #9310 - Belçika Ulusal Biyometrik Pasaport (34 Sayfa) (025 - Model 2022 (34 Sayfa)) Veritabanı Kayıt Betiği
-- Veritabanı: PasaportDB (veya CEZA)
-- Oluşturulma Tarihi: 2026-11-09T22:28:51.184Z
-- =========================================================================================

SET NOCOUNT ON;

-- 1. Referans Belge Kaydını Ekle / Güncelle
IF NOT EXISTS (SELECT 1 FROM ReferenceDocuments WHERE Id = 9310)
BEGIN
    SET IDENTITY_INSERT ReferenceDocuments ON;
    INSERT INTO ReferenceDocuments (
        Id, Country, DocumentType, Description,
        VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath,
        CreatedAt, CreatedBy, CreatedBySicil, CreatedGate, SharingScope
    )
    VALUES (
        9310,
        N'Belçika',
        N'Ulusal Biyometrik Pasaport (34 Sayfa)',
        N'Belçika Standart Ulusal Biyometrik Pasaportu (Model 2022 - 34 Sayfa) [EdisonTD: 504.NAP.025.S.0 - No: 9310]. Koyu kırmızı sentetik kapak, 34 sayfa, menteşeli polikarbonat biyoveri sayfası, OVD optik eleman, çizgi roman kültürel motifleri, vize filigranı ve çok renkli UV floresan korumalı adli referans belge kaydı.',
        N'/Uploads/References/9310/vis.jpg',
        N'/Uploads/References/9310/uv.jpg',
        N'/Uploads/References/9310/ir.jpg',
        N'/Uploads/References/9310/watermark.jpg',
        N'/Uploads/References/9310/microprint.jpg',
        GETDATE(),
        N'Naşit DAYAN',
        N'313258',
        N'ANTALYA GAZİPAŞA HAVA LİMANI',
        N'GateOnly'
    );
    SET IDENTITY_INSERT ReferenceDocuments OFF;
    PRINT N'ReferenceDocuments: 9310 nolu Belçika belgesi başarıyla eklendi.';
END
ELSE
BEGIN
    UPDATE ReferenceDocuments SET
        Country = N'Belçika',
        DocumentType = N'Ulusal Biyometrik Pasaport (34 Sayfa)',
        Description = N'Belçika Standart Ulusal Biyometrik Pasaportu (Model 2022 - 34 Sayfa) [EdisonTD: 504.NAP.025.S.0 - No: 9310]. Koyu kırmızı sentetik kapak, 34 sayfa, menteşeli polikarbonat biyoveri sayfası, OVD optik eleman, çizgi roman kültürel motifleri, vize filigranı ve çok renkli UV floresan korumalı adli referans belge kaydı.',
        VisibleImagePath = N'/Uploads/References/9310/vis.jpg',
        UvImagePath = N'/Uploads/References/9310/uv.jpg',
        IrImagePath = N'/Uploads/References/9310/ir.jpg',
        WatermarkImagePath = N'/Uploads/References/9310/watermark.jpg',
        MicroPrintImagePath = N'/Uploads/References/9310/microprint.jpg',
        SharingScope = N'GateOnly'
    WHERE Id = 9310;
    PRINT N'ReferenceDocuments: 9310 nolu Belçika belgesi güncellendi.';
END

-- 2. Adli İnceleme Bölgelerini (DocumentRegions) Yenile
DELETE FROM DocumentRegions WHERE ReferenceDocumentId = 9310;

INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9310, 0, N'Biyometrik Portre ve OVD Güvenlik Elemanı', 120, 350, 520, 710);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9310, 1, N'Pasaport Numarası (Sağ Üst Bölge)', 1350, 120, 580, 120);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9310, 2, N'Doğum Tarihi (Date of Birth)', 700, 620, 500, 80);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9310, 3, N'Son Geçerlilik Tarihi (Date of Expiry)', 700, 960, 500, 80);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9310, 4, N'Cilt Dikiş İpliği ve Polikarbonat Menteşe (Hinge)', 10, 20, 80, 1400);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9310, 5, N'ICAO 9303 TD3 2-Satırlı Makine Okunabilir Alan (MRZ Bandı)', 60, 1150, 1960, 260);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9310, 7, N'Vize Sayfaları Emniyet Filigranı', 700, 250, 700, 600);

PRINT N'DocumentRegions: 9310 için 7 adet adli güvenlik bölgesi tanımlandı.';
PRINT N'Tamamlandı.';
