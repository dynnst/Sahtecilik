-- =========================================================================================
-- EdisonTD #6396 - Bosna-Hersek Diplomatik Pasaport (Model 005 (Electronic Passport)) Veritabanı Kayıt Betiği
-- Sistem: Sahtecilik Adli Belge İnceleme Laboratuvarı
-- Oluşturulma Tarihi: 2026-11-10T10:18:20.056Z
-- =========================================================================================

SET NOCOUNT ON;

-- 1. Referans Belge Kaydını Ekle / Güncelle
IF NOT EXISTS (SELECT 1 FROM ReferenceDocuments WHERE Id = 6396)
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
        6396,
        N'Bosna-Hersek',
        N'Diplomatik Pasaport',
        N'Bosna-Hersek Diplomatik Pasaportu (Electronic Diplomatic Passport Model 005) [EdisonTD: 563.DIP.005.S.0 - No: 6396]. Koyu lacivert kapak üzeri altın yaldız diplomatik mühür, dikişli polikarbonat biyoveri sayfası, TD3 MRZ bandı, diplomatik vize filigranı ve çok renkli UV floresan korumalı adli referans belge kaydı.',
        N'/Uploads/References/6396/vis.jpg',
        N'/Uploads/References/6396/uv.jpg',
        N'/Uploads/References/6396/ir.jpg',
        N'/Uploads/References/6396/watermark.jpg',
        N'/Uploads/References/6396/microprint.jpg',
        N'Naşit DAYAN',
        N'313258',
        N'ANTALYA GAZİPAŞA HAVA LİMANI',
        N'GateOnly',
        GETDATE(),
        GETDATE()
    );
    SET IDENTITY_INSERT ReferenceDocuments OFF;
    PRINT N'✓ [6396] Bosna-Hersek Diplomatik Pasaport Referans Belgesi Eklendi.';
END
ELSE
BEGIN
    UPDATE ReferenceDocuments
    SET Country = N'Bosna-Hersek',
        DocumentType = N'Diplomatik Pasaport',
        Description = N'Bosna-Hersek Diplomatik Pasaportu (Electronic Diplomatic Passport Model 005) [EdisonTD: 563.DIP.005.S.0 - No: 6396]. Koyu lacivert kapak üzeri altın yaldız diplomatik mühür, dikişli polikarbonat biyoveri sayfası, TD3 MRZ bandı, diplomatik vize filigranı ve çok renkli UV floresan korumalı adli referans belge kaydı.',
        VisibleImagePath = N'/Uploads/References/6396/vis.jpg',
        UvImagePath = N'/Uploads/References/6396/uv.jpg',
        IrImagePath = N'/Uploads/References/6396/ir.jpg',
        WatermarkImagePath = N'/Uploads/References/6396/watermark.jpg',
        MicroPrintImagePath = N'/Uploads/References/6396/microprint.jpg',
        UpdatedAt = GETDATE()
    WHERE Id = 6396;
    PRINT N'✓ [6396] Bosna-Hersek Diplomatik Pasaport Referans Belgesi Güncellendi.';
END;

-- 2. Güvenlik Bölgelerini (DocumentRegions) Ekle
DELETE FROM DocumentRegions WHERE ReferenceDocumentId = 6396;

INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES
    (6396, 0, N'Biyometrik Portre Fotoğrafı Alanı', 60, 175, 260, 355),
    (6396, 1, N'Pasaport Seri Numarası (Sağ Üst)', 670, 60, 290, 60),
    (6396, 2, N'Doğum Tarihi (Date of Birth)', 350, 310, 250, 40),
    (6396, 3, N'Son Geçerlilik Tarihi (Date of Expiry)', 350, 480, 250, 40),
    (6396, 4, N'Cilt Dikiş İpliği Hattı', 5, 10, 40, 700),
    (6396, 5, N'ICAO TD3 2 Satırlı MRZ Bandı', 30, 575, 980, 130),
    (6396, 7, N'Güvenlik Filigranı ve Zemin Deseni', 350, 125, 350, 300);
PRINT N'✓ [6396] 7 Adet Adli Güvenlik Bölgesi Kaydedildi.';
