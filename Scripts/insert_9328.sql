-- =========================================================================================
-- EdisonTD #9328 - Belçika Ulusal Biyometrik Pasaport (66 Sayfa) (026 - Model 2022 (66 Sayfa)) Veritabanı Kayıt Betiği
-- Veritabanı: PasaportDB (veya CEZA)
-- Oluşturulma Tarihi: 2026-11-09T22:28:48.219Z
-- =========================================================================================

SET NOCOUNT ON;

-- 1. Referans Belge Kaydını Ekle / Güncelle
IF NOT EXISTS (SELECT 1 FROM ReferenceDocuments WHERE Id = 9328)
BEGIN
    SET IDENTITY_INSERT ReferenceDocuments ON;
    INSERT INTO ReferenceDocuments (
        Id, Country, DocumentType, Description,
        VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath,
        CreatedAt, CreatedBy, CreatedBySicil, CreatedGate, SharingScope
    )
    VALUES (
        9328,
        N'Belçika',
        N'Ulusal Biyometrik Pasaport (66 Sayfa)',
        N'Belçika Ulusal Biyometrik Pasaportu (Model 2022 - 66 Sayfa) [EdisonTD: 504.NAP.026.S.0 - No: 9328]. Bordo sentetik kapak, 66 sayfalık sık seyahat edenler için kitapçık, menteşeli polikarbonat biyoveri sayfası, OVD difraktif eleman, çizgi roman motifli güvenlik desenleri, sayfa 3-66 filigran ve UV floresan korumalı adli referans belge kaydı.',
        N'/Uploads/References/9328/vis.jpg',
        N'/Uploads/References/9328/uv.jpg',
        N'/Uploads/References/9328/ir.jpg',
        N'/Uploads/References/9328/watermark.jpg',
        N'/Uploads/References/9328/microprint.jpg',
        GETDATE(),
        N'Naşit DAYAN',
        N'313258',
        N'ANTALYA GAZİPAŞA HAVA LİMANI',
        N'GateOnly'
    );
    SET IDENTITY_INSERT ReferenceDocuments OFF;
    PRINT N'ReferenceDocuments: 9328 nolu Belçika belgesi başarıyla eklendi.';
END
ELSE
BEGIN
    UPDATE ReferenceDocuments SET
        Country = N'Belçika',
        DocumentType = N'Ulusal Biyometrik Pasaport (66 Sayfa)',
        Description = N'Belçika Ulusal Biyometrik Pasaportu (Model 2022 - 66 Sayfa) [EdisonTD: 504.NAP.026.S.0 - No: 9328]. Bordo sentetik kapak, 66 sayfalık sık seyahat edenler için kitapçık, menteşeli polikarbonat biyoveri sayfası, OVD difraktif eleman, çizgi roman motifli güvenlik desenleri, sayfa 3-66 filigran ve UV floresan korumalı adli referans belge kaydı.',
        VisibleImagePath = N'/Uploads/References/9328/vis.jpg',
        UvImagePath = N'/Uploads/References/9328/uv.jpg',
        IrImagePath = N'/Uploads/References/9328/ir.jpg',
        WatermarkImagePath = N'/Uploads/References/9328/watermark.jpg',
        MicroPrintImagePath = N'/Uploads/References/9328/microprint.jpg',
        SharingScope = N'GateOnly'
    WHERE Id = 9328;
    PRINT N'ReferenceDocuments: 9328 nolu Belçika belgesi güncellendi.';
END

-- 2. Adli İnceleme Bölgelerini (DocumentRegions) Yenile
DELETE FROM DocumentRegions WHERE ReferenceDocumentId = 9328;

INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9328, 0, N'Biyometrik Portre ve OVD Güvenlik Elemanı', 120, 350, 520, 710);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9328, 1, N'Pasaport Numarası (Sağ Üst Bölge)', 1350, 120, 580, 120);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9328, 2, N'Doğum Tarihi (Date of Birth)', 700, 620, 500, 80);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9328, 3, N'Son Geçerlilik Tarihi (Date of Expiry)', 700, 960, 500, 80);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9328, 4, N'Cilt Dikiş İpliği ve Polikarbonat Menteşe (Hinge)', 10, 20, 80, 1400);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9328, 5, N'ICAO 9303 TD3 2-Satırlı Makine Okunabilir Alan (MRZ Bandı)', 60, 1150, 1960, 260);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9328, 7, N'Vize Sayfaları Emniyet Filigranı', 700, 250, 700, 600);

PRINT N'DocumentRegions: 9328 için 7 adet adli güvenlik bölgesi tanımlandı.';
PRINT N'Tamamlandı.';
