-- =========================================================================================
-- EdisonTD #7915 - Bosna-Hersek Pasaport (Model 2014 (010)) Veritabanı Kayıt Betiği
-- Sistem: Sahtecilik Adli Belge İnceleme Laboratuvarı
-- Oluşturulma Tarihi: 2026-11-10T10:18:16.864Z
-- =========================================================================================

SET NOCOUNT ON;

-- 1. Referans Belge Kaydını Ekle / Güncelle
IF NOT EXISTS (SELECT 1 FROM ReferenceDocuments WHERE Id = 7915)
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
        7915,
        N'Bosna-Hersek',
        N'Pasaport',
        N'Bosna-Hersek Ulusal Biyometrik Pasaportu (Model 2014 - e-Passport) [EdisonTD: 563.NAP.010.S.0 - No: 7915]. Koyu lacivert sentetik kapak, 34 sayfa, polikarbonat biyoveri sayfası, ICAO TD3 MRZ bandı, emniyet filigranı, mikroçip ve 365 nm UV altında floresan emisyon korumalı adli referans belge kaydı.',
        N'/Uploads/References/7915/vis.jpg',
        N'/Uploads/References/7915/uv.jpg',
        N'/Uploads/References/7915/ir.jpg',
        N'/Uploads/References/7915/watermark.jpg',
        N'/Uploads/References/7915/microprint.jpg',
        N'Naşit DAYAN',
        N'313258',
        N'ANTALYA GAZİPAŞA HAVA LİMANI',
        N'GateOnly',
        GETDATE(),
        GETDATE()
    );
    SET IDENTITY_INSERT ReferenceDocuments OFF;
    PRINT N'✓ [7915] Bosna-Hersek Pasaport Referans Belgesi Eklendi.';
END
ELSE
BEGIN
    UPDATE ReferenceDocuments
    SET Country = N'Bosna-Hersek',
        DocumentType = N'Pasaport',
        Description = N'Bosna-Hersek Ulusal Biyometrik Pasaportu (Model 2014 - e-Passport) [EdisonTD: 563.NAP.010.S.0 - No: 7915]. Koyu lacivert sentetik kapak, 34 sayfa, polikarbonat biyoveri sayfası, ICAO TD3 MRZ bandı, emniyet filigranı, mikroçip ve 365 nm UV altında floresan emisyon korumalı adli referans belge kaydı.',
        VisibleImagePath = N'/Uploads/References/7915/vis.jpg',
        UvImagePath = N'/Uploads/References/7915/uv.jpg',
        IrImagePath = N'/Uploads/References/7915/ir.jpg',
        WatermarkImagePath = N'/Uploads/References/7915/watermark.jpg',
        MicroPrintImagePath = N'/Uploads/References/7915/microprint.jpg',
        UpdatedAt = GETDATE()
    WHERE Id = 7915;
    PRINT N'✓ [7915] Bosna-Hersek Pasaport Referans Belgesi Güncellendi.';
END;

-- 2. Güvenlik Bölgelerini (DocumentRegions) Ekle
DELETE FROM DocumentRegions WHERE ReferenceDocumentId = 7915;

INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES
    (7915, 0, N'Biyometrik Portre ve OVD Güvenlik Elemanı', 120, 350, 520, 710),
    (7915, 1, N'Pasaport Numarası (Sağ Üst Bölge)', 1350, 120, 580, 120),
    (7915, 2, N'Doğum Tarihi (Date of Birth)', 700, 620, 500, 80),
    (7915, 3, N'Son Geçerlilik Tarihi (Date of Expiry)', 700, 960, 500, 80),
    (7915, 4, N'Cilt Dikiş İpliği ve Güvenlik Dikişi', 10, 20, 80, 1400),
    (7915, 5, N'ICAO 9303 TD3 2-Satırlı Makine Okunabilir Alan (MRZ Bandı)', 60, 1150, 1960, 260),
    (7915, 7, N'Vize Sayfaları Emniyet Filigranı ve UV Reaksiyonu', 700, 250, 700, 600);
PRINT N'✓ [7915] 7 Adet Adli Güvenlik Bölgesi Kaydedildi.';
