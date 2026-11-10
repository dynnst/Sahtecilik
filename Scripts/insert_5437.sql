-- =========================================================================================
-- EdisonTD #5437 - Bosna-Hersek Kimlik Kartı (Model 001 (ICAO Model)) Veritabanı Kayıt Betiği
-- Sistem: Sahtecilik Adli Belge İnceleme Laboratuvarı
-- Oluşturulma Tarihi: 2026-11-10T10:18:18.369Z
-- =========================================================================================

SET NOCOUNT ON;

-- 1. Referans Belge Kaydını Ekle / Güncelle
IF NOT EXISTS (SELECT 1 FROM ReferenceDocuments WHERE Id = 5437)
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
        5437,
        N'Bosna-Hersek',
        N'Kimlik Kartı',
        N'Bosna-Hersek Biyometrik Kimlik Kartı (ICAO Model Identity Card) [EdisonTD: 563.IDC.001.S.0 - No: 5437]. ID-1 polikarbonat format, gömülü temaslı çip, ön yüzde biyometrik lazer portre, arka yüzde 3 satırlı TD1 MRZ alanı, optik değişken güvenlik unsurları ve UV floresan reaksiyonlu adli referans kimlik kartı kaydı.',
        N'/Uploads/References/5437/vis.jpg',
        N'/Uploads/References/5437/uv.jpg',
        N'/Uploads/References/5437/ir.jpg',
        N'/Uploads/References/5437/watermark.jpg',
        N'/Uploads/References/5437/microprint.jpg',
        N'Naşit DAYAN',
        N'313258',
        N'ANTALYA GAZİPAŞA HAVA LİMANI',
        N'GateOnly',
        GETDATE(),
        GETDATE()
    );
    SET IDENTITY_INSERT ReferenceDocuments OFF;
    PRINT N'✓ [5437] Bosna-Hersek Kimlik Kartı Referans Belgesi Eklendi.';
END
ELSE
BEGIN
    UPDATE ReferenceDocuments
    SET Country = N'Bosna-Hersek',
        DocumentType = N'Kimlik Kartı',
        Description = N'Bosna-Hersek Biyometrik Kimlik Kartı (ICAO Model Identity Card) [EdisonTD: 563.IDC.001.S.0 - No: 5437]. ID-1 polikarbonat format, gömülü temaslı çip, ön yüzde biyometrik lazer portre, arka yüzde 3 satırlı TD1 MRZ alanı, optik değişken güvenlik unsurları ve UV floresan reaksiyonlu adli referans kimlik kartı kaydı.',
        VisibleImagePath = N'/Uploads/References/5437/vis.jpg',
        UvImagePath = N'/Uploads/References/5437/uv.jpg',
        IrImagePath = N'/Uploads/References/5437/ir.jpg',
        WatermarkImagePath = N'/Uploads/References/5437/watermark.jpg',
        MicroPrintImagePath = N'/Uploads/References/5437/microprint.jpg',
        UpdatedAt = GETDATE()
    WHERE Id = 5437;
    PRINT N'✓ [5437] Bosna-Hersek Kimlik Kartı Referans Belgesi Güncellendi.';
END;

-- 2. Güvenlik Bölgelerini (DocumentRegions) Ekle
DELETE FROM DocumentRegions WHERE ReferenceDocumentId = 5437;

INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES
    (5437, 0, N'Biyometrik Renkli Portre Fotoğrafı', 50, 120, 280, 380),
    (5437, 1, N'Kimlik Kartı Seri Numarası', 650, 70, 330, 75),
    (5437, 2, N'Doğum Tarihi (Date of Birth)', 370, 270, 250, 45),
    (5437, 3, N'Son Geçerlilik Tarihi (Expiry Date)', 370, 435, 250, 45),
    (5437, 5, N'ICAO 9303 TD1 3-Satırlı MRZ Bandı (Arka Yüz)', 40, 490, 970, 140),
    (5437, 7, N'Elektronik Temaslı Çip ve Hologram Alanı', 675, 225, 300, 225);
PRINT N'✓ [5437] 6 Adet Adli Güvenlik Bölgesi Kaydedildi.';
