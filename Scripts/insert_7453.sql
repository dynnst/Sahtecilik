-- =========================================================================================
-- EdisonTD #7453 - Bosna-Hersek Yabancılar Seyahat Belgesi (Model 001 (E-Travel Document)) Veritabanı Kayıt Betiği
-- Sistem: Sahtecilik Adli Belge İnceleme Laboratuvarı
-- Oluşturulma Tarihi: 2026-11-10T10:18:21.736Z
-- =========================================================================================

SET NOCOUNT ON;

-- 1. Referans Belge Kaydını Ekle / Güncelle
IF NOT EXISTS (SELECT 1 FROM ReferenceDocuments WHERE Id = 7453)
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
        7453,
        N'Bosna-Hersek',
        N'Yabancılar Seyahat Belgesi',
        N'Bosna-Hersek Yabancılar Seyahat Belgesi (Alien Travel Document - Model 001) [EdisonTD: 563.ALP.001.S.0 - No: 7453]. Vatansızlar ve mülteciler için elektronik seyahat belgesi, laminasyonlu biyoveri sayfası, emniyet filigranı, özel dikiş ipliği ve UV emisyon korumalı adli referans seyahat belgesi kaydı.',
        N'/Uploads/References/7453/vis.jpg',
        N'/Uploads/References/7453/uv.jpg',
        N'/Uploads/References/7453/ir.jpg',
        N'/Uploads/References/7453/watermark.jpg',
        N'/Uploads/References/7453/microprint.jpg',
        N'Naşit DAYAN',
        N'313258',
        N'ANTALYA GAZİPAŞA HAVA LİMANI',
        N'GateOnly',
        GETDATE(),
        GETDATE()
    );
    SET IDENTITY_INSERT ReferenceDocuments OFF;
    PRINT N'✓ [7453] Bosna-Hersek Yabancılar Seyahat Belgesi Referans Belgesi Eklendi.';
END
ELSE
BEGIN
    UPDATE ReferenceDocuments
    SET Country = N'Bosna-Hersek',
        DocumentType = N'Yabancılar Seyahat Belgesi',
        Description = N'Bosna-Hersek Yabancılar Seyahat Belgesi (Alien Travel Document - Model 001) [EdisonTD: 563.ALP.001.S.0 - No: 7453]. Vatansızlar ve mülteciler için elektronik seyahat belgesi, laminasyonlu biyoveri sayfası, emniyet filigranı, özel dikiş ipliği ve UV emisyon korumalı adli referans seyahat belgesi kaydı.',
        VisibleImagePath = N'/Uploads/References/7453/vis.jpg',
        UvImagePath = N'/Uploads/References/7453/uv.jpg',
        IrImagePath = N'/Uploads/References/7453/ir.jpg',
        WatermarkImagePath = N'/Uploads/References/7453/watermark.jpg',
        MicroPrintImagePath = N'/Uploads/References/7453/microprint.jpg',
        UpdatedAt = GETDATE()
    WHERE Id = 7453;
    PRINT N'✓ [7453] Bosna-Hersek Yabancılar Seyahat Belgesi Referans Belgesi Güncellendi.';
END;

-- 2. Güvenlik Bölgelerini (DocumentRegions) Ekle
DELETE FROM DocumentRegions WHERE ReferenceDocumentId = 7453;

INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES
    (7453, 0, N'Biyometrik Portre Fotoğrafı Alanı', 60, 175, 260, 355),
    (7453, 1, N'Pasaport Seri Numarası (Sağ Üst)', 670, 60, 290, 60),
    (7453, 2, N'Doğum Tarihi (Date of Birth)', 350, 310, 250, 40),
    (7453, 3, N'Son Geçerlilik Tarihi (Date of Expiry)', 350, 480, 250, 40),
    (7453, 4, N'Cilt Dikiş İpliği Hattı', 5, 10, 40, 700),
    (7453, 5, N'ICAO TD3 2 Satırlı MRZ Bandı', 30, 575, 980, 130),
    (7453, 7, N'Güvenlik Filigranı ve Zemin Deseni', 350, 125, 350, 300);
PRINT N'✓ [7453] 7 Adet Adli Güvenlik Bölgesi Kaydedildi.';
