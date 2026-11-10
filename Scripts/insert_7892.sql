-- =========================================================================================
-- EdisonTD #7892 - Bosna-Hersek Seyahat Belgesi (Model 002 (Aliens Travel Doc)) Veritabanı Kayıt Betiği
-- Sistem: Sahtecilik Adli Belge İnceleme Laboratuvarı
-- Oluşturulma Tarihi: 2026-11-10T10:18:24.953Z
-- =========================================================================================

SET NOCOUNT ON;

-- 1. Referans Belge Kaydını Ekle / Güncelle
IF NOT EXISTS (SELECT 1 FROM ReferenceDocuments WHERE Id = 7892)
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
        7892,
        N'Bosna-Hersek',
        N'Seyahat Belgesi',
        N'Bosna-Hersek Yabancılar Seyahat Belgesi (Travel Document for Aliens Model 002) [EdisonTD: 563.TRD.002.S.0 - No: 7892]. Yabancı uyruklular için tanzim edilen seyahat belgesi, laminasyonlu biyoveri sayfası, TD3 MRZ bandı, güvenlik zemin deseni ve UV floresan reaksiyonlu adli referans belge kaydı.',
        N'/Uploads/References/7892/vis.jpg',
        N'/Uploads/References/7892/uv.jpg',
        N'/Uploads/References/7892/ir.jpg',
        N'/Uploads/References/7892/watermark.jpg',
        N'/Uploads/References/7892/microprint.jpg',
        N'Naşit DAYAN',
        N'313258',
        N'ANTALYA GAZİPAŞA HAVA LİMANI',
        N'GateOnly',
        GETDATE(),
        GETDATE()
    );
    SET IDENTITY_INSERT ReferenceDocuments OFF;
    PRINT N'✓ [7892] Bosna-Hersek Seyahat Belgesi Referans Belgesi Eklendi.';
END
ELSE
BEGIN
    UPDATE ReferenceDocuments
    SET Country = N'Bosna-Hersek',
        DocumentType = N'Seyahat Belgesi',
        Description = N'Bosna-Hersek Yabancılar Seyahat Belgesi (Travel Document for Aliens Model 002) [EdisonTD: 563.TRD.002.S.0 - No: 7892]. Yabancı uyruklular için tanzim edilen seyahat belgesi, laminasyonlu biyoveri sayfası, TD3 MRZ bandı, güvenlik zemin deseni ve UV floresan reaksiyonlu adli referans belge kaydı.',
        VisibleImagePath = N'/Uploads/References/7892/vis.jpg',
        UvImagePath = N'/Uploads/References/7892/uv.jpg',
        IrImagePath = N'/Uploads/References/7892/ir.jpg',
        WatermarkImagePath = N'/Uploads/References/7892/watermark.jpg',
        MicroPrintImagePath = N'/Uploads/References/7892/microprint.jpg',
        UpdatedAt = GETDATE()
    WHERE Id = 7892;
    PRINT N'✓ [7892] Bosna-Hersek Seyahat Belgesi Referans Belgesi Güncellendi.';
END;

-- 2. Güvenlik Bölgelerini (DocumentRegions) Ekle
DELETE FROM DocumentRegions WHERE ReferenceDocumentId = 7892;

INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES
    (7892, 0, N'Biyometrik Portre Fotoğrafı', 50, 90, 250, 230),
    (7892, 1, N'Belge Numarası', 670, 35, 290, 40),
    (7892, 2, N'Doğum Tarihi (Date of Birth)', 330, 170, 250, 30),
    (7892, 3, N'Son Geçerlilik Tarihi (Expiry)', 330, 255, 250, 30),
    (7892, 5, N'ICAO Standartlarında MRZ Alanı', 25, 320, 990, 75),
    (7892, 7, N'Zemin Baskı ve UV Güvenlik Deseni', 330, 70, 350, 180);
PRINT N'✓ [7892] 6 Adet Adli Güvenlik Bölgesi Kaydedildi.';
