-- =========================================================================================
-- EdisonTD #10259 - Bosna-Hersek Vize (Model 001 (A Series)) Veritabanı Kayıt Betiği
-- Sistem: Sahtecilik Adli Belge İnceleme Laboratuvarı
-- Oluşturulma Tarihi: 2026-11-10T10:18:23.423Z
-- =========================================================================================

SET NOCOUNT ON;

-- 1. Referans Belge Kaydını Ekle / Güncelle
IF NOT EXISTS (SELECT 1 FROM ReferenceDocuments WHERE Id = 10259)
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
        10259,
        N'Bosna-Hersek',
        N'Vize',
        N'Bosna-Hersek Giriş Vizesi Etiketi (Visa Sticker - Model 001 A Series) [EdisonTD: 563.VSA.001.S.0 - No: 10259]. Kendinden yapışkanlı vize etiketi, kinegram optik elemanı, 2 satırlı MRZ bandı, gizli emniyet lifleri ve 365 nm UV ışık altında özel sarı-yeşil reaksiyonlu adli referans vize kaydı.',
        N'/Uploads/References/10259/vis.jpg',
        N'/Uploads/References/10259/uv.jpg',
        N'/Uploads/References/10259/ir.jpg',
        N'/Uploads/References/10259/watermark.jpg',
        N'/Uploads/References/10259/microprint.jpg',
        N'Naşit DAYAN',
        N'313258',
        N'ANTALYA GAZİPAŞA HAVA LİMANI',
        N'GateOnly',
        GETDATE(),
        GETDATE()
    );
    SET IDENTITY_INSERT ReferenceDocuments OFF;
    PRINT N'✓ [10259] Bosna-Hersek Vize Referans Belgesi Eklendi.';
END
ELSE
BEGIN
    UPDATE ReferenceDocuments
    SET Country = N'Bosna-Hersek',
        DocumentType = N'Vize',
        Description = N'Bosna-Hersek Giriş Vizesi Etiketi (Visa Sticker - Model 001 A Series) [EdisonTD: 563.VSA.001.S.0 - No: 10259]. Kendinden yapışkanlı vize etiketi, kinegram optik elemanı, 2 satırlı MRZ bandı, gizli emniyet lifleri ve 365 nm UV ışık altında özel sarı-yeşil reaksiyonlu adli referans vize kaydı.',
        VisibleImagePath = N'/Uploads/References/10259/vis.jpg',
        UvImagePath = N'/Uploads/References/10259/uv.jpg',
        IrImagePath = N'/Uploads/References/10259/ir.jpg',
        WatermarkImagePath = N'/Uploads/References/10259/watermark.jpg',
        MicroPrintImagePath = N'/Uploads/References/10259/microprint.jpg',
        UpdatedAt = GETDATE()
    WHERE Id = 10259;
    PRINT N'✓ [10259] Bosna-Hersek Vize Referans Belgesi Güncellendi.';
END;

-- 2. Güvenlik Bölgelerini (DocumentRegions) Ekle
DELETE FROM DocumentRegions WHERE ReferenceDocumentId = 10259;

INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES
    (10259, 1, N'Vize Seri Numarası (Sağ Üst Köşe)', 1350, 120, 600, 120),
    (10259, 2, N'Hamili Bilgileri Alanı (Ad, Soyad, Uyruk)', 250, 480, 900, 120),
    (10259, 3, N'Vize Geçerlilik Bitiş Tarihi (Until)', 900, 300, 550, 120),
    (10259, 5, N'ICAO Standartlarında 2 Satırlı Vize MRZ Alanı', 80, 1200, 1940, 260),
    (10259, 7, N'Optik Değişken Kinegram Güvenlik Cihazı', 1450, 350, 550, 750),
    (10259, 7, N'Floresan Güvenlik Lifleri (Mavi/Kırmızı/Yeşil)', 200, 200, 1500, 900);
PRINT N'✓ [10259] 6 Adet Adli Güvenlik Bölgesi Kaydedildi.';
