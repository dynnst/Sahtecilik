-- =========================================================================================
-- EdisonTD #9347 - Belçika Mülteci Seyahat Belgesi (008 - Model 2022) Veritabanı Kayıt Betiği
-- Veritabanı: PasaportDB (veya CEZA)
-- Oluşturulma Tarihi: 2026-11-09T22:29:05.659Z
-- =========================================================================================

SET NOCOUNT ON;

-- 1. Referans Belge Kaydını Ekle / Güncelle
IF NOT EXISTS (SELECT 1 FROM ReferenceDocuments WHERE Id = 9347)
BEGIN
    SET IDENTITY_INSERT ReferenceDocuments ON;
    INSERT INTO ReferenceDocuments (
        Id, Country, DocumentType, Description,
        VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath,
        CreatedAt, CreatedBy, CreatedBySicil, CreatedGate, SharingScope
    )
    VALUES (
        9347,
        N'Belçika',
        N'Mülteci Seyahat Belgesi',
        N'Belçika Mülteci Seyahat Belgesi (Cenevre Sözleşmesi - Model 2022) [EdisonTD: 504.RFP.008.S.0 - No: 9347]. Mavi sentetik kapak, sol üst köşede Cenevre Sözleşmesi çift diyagonal şerit, menteşeli polikarbonat biyoveri sayfası, OVD elemanı, vize filigranı ve UV floresan korumalı adli referans belge kaydı.',
        N'/Uploads/References/9347/vis.jpg',
        N'/Uploads/References/9347/uv.jpg',
        N'/Uploads/References/9347/ir.jpg',
        N'/Uploads/References/9347/watermark.jpg',
        N'/Uploads/References/9347/microprint.jpg',
        GETDATE(),
        N'Naşit DAYAN',
        N'313258',
        N'ANTALYA GAZİPAŞA HAVA LİMANI',
        N'GateOnly'
    );
    SET IDENTITY_INSERT ReferenceDocuments OFF;
    PRINT N'ReferenceDocuments: 9347 nolu Belçika belgesi başarıyla eklendi.';
END
ELSE
BEGIN
    UPDATE ReferenceDocuments SET
        Country = N'Belçika',
        DocumentType = N'Mülteci Seyahat Belgesi',
        Description = N'Belçika Mülteci Seyahat Belgesi (Cenevre Sözleşmesi - Model 2022) [EdisonTD: 504.RFP.008.S.0 - No: 9347]. Mavi sentetik kapak, sol üst köşede Cenevre Sözleşmesi çift diyagonal şerit, menteşeli polikarbonat biyoveri sayfası, OVD elemanı, vize filigranı ve UV floresan korumalı adli referans belge kaydı.',
        VisibleImagePath = N'/Uploads/References/9347/vis.jpg',
        UvImagePath = N'/Uploads/References/9347/uv.jpg',
        IrImagePath = N'/Uploads/References/9347/ir.jpg',
        WatermarkImagePath = N'/Uploads/References/9347/watermark.jpg',
        MicroPrintImagePath = N'/Uploads/References/9347/microprint.jpg',
        SharingScope = N'GateOnly'
    WHERE Id = 9347;
    PRINT N'ReferenceDocuments: 9347 nolu Belçika belgesi güncellendi.';
END

-- 2. Adli İnceleme Bölgelerini (DocumentRegions) Yenile
DELETE FROM DocumentRegions WHERE ReferenceDocumentId = 9347;

INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9347, 0, N'Biyometrik Portre ve OVD Güvenlik Elemanı', 120, 350, 520, 710);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9347, 1, N'Pasaport Numarası (Sağ Üst Bölge)', 1350, 120, 580, 120);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9347, 2, N'Doğum Tarihi (Date of Birth)', 700, 620, 500, 80);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9347, 3, N'Son Geçerlilik Tarihi (Date of Expiry)', 700, 960, 500, 80);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9347, 4, N'Cilt Dikiş İpliği ve Polikarbonat Menteşe (Hinge)', 10, 20, 80, 1400);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9347, 5, N'ICAO 9303 TD3 2-Satırlı Makine Okunabilir Alan (MRZ Bandı)', 60, 1150, 1960, 260);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9347, 7, N'Vize Sayfaları Emniyet Filigranı', 700, 250, 700, 600);

PRINT N'DocumentRegions: 9347 için 7 adet adli güvenlik bölgesi tanımlandı.';
PRINT N'Tamamlandı.';
