-- =========================================================================================
-- EdisonTD #5700 - Belarus Vize Etiketi (001 - Visa Label) Veritabanı Kayıt Betiği
-- Veritabanı: PasaportDB (veya CEZA)
-- Oluşturulma Tarihi: 2026-11-09T22:02:01.430Z
-- =========================================================================================

SET NOCOUNT ON;

-- 1. Referans Belge Kaydını Ekle / Güncelle
IF NOT EXISTS (SELECT 1 FROM ReferenceDocuments WHERE Id = 5700)
BEGIN
    SET IDENTITY_INSERT ReferenceDocuments ON;
    INSERT INTO ReferenceDocuments (
        Id, Country, DocumentType, Description,
        VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath,
        CreatedAt, CreatedBy, CreatedBySicil, CreatedGate, SharingScope
    )
    VALUES (
        5700,
        N'Belarus',
        N'Vize Etiketi',
        N'Belarus Vize Etiketi (Visa Label - Model 001) [EdisonTD: 541.VSA.001.S.0 - No: 5700]. Pürüzsüz esnek güvenlik kağıdı, çok renkli zemin desenleri (Mavi/Yeşil/Turuncu), 3-renkli (Mavi, Kırmızı, Sarı) UV güvenlik lifleri, Turuncu UV floresan vize numarası, Sarı UV görünmez mürekkep ve ICAO MRZ bandı içeren adli referans vize kaydı.',
        N'/Uploads/References/5700/vis.jpg',
        N'/Uploads/References/5700/uv.jpg',
        N'/Uploads/References/5700/ir.jpg',
        N'/Uploads/References/5700/watermark.jpg',
        N'/Uploads/References/5700/microprint.jpg',
        GETDATE(),
        N'Naşit DAYAN',
        N'313258',
        N'ANTALYA GAZİPAŞA HAVA LİMANI',
        N'GateOnly'
    );
    SET IDENTITY_INSERT ReferenceDocuments OFF;
    PRINT N'ReferenceDocuments: 5700 nolu Belarus belgesi başarıyla eklendi.';
END
ELSE
BEGIN
    UPDATE ReferenceDocuments SET
        Country = N'Belarus',
        DocumentType = N'Vize Etiketi',
        Description = N'Belarus Vize Etiketi (Visa Label - Model 001) [EdisonTD: 541.VSA.001.S.0 - No: 5700]. Pürüzsüz esnek güvenlik kağıdı, çok renkli zemin desenleri (Mavi/Yeşil/Turuncu), 3-renkli (Mavi, Kırmızı, Sarı) UV güvenlik lifleri, Turuncu UV floresan vize numarası, Sarı UV görünmez mürekkep ve ICAO MRZ bandı içeren adli referans vize kaydı.',
        VisibleImagePath = N'/Uploads/References/5700/vis.jpg',
        UvImagePath = N'/Uploads/References/5700/uv.jpg',
        IrImagePath = N'/Uploads/References/5700/ir.jpg',
        WatermarkImagePath = N'/Uploads/References/5700/watermark.jpg',
        MicroPrintImagePath = N'/Uploads/References/5700/microprint.jpg',
        SharingScope = N'GateOnly'
    WHERE Id = 5700;
    PRINT N'ReferenceDocuments: 5700 nolu Belarus belgesi güncellendi.';
END

-- 2. Adli İnceleme Bölgelerini (DocumentRegions) Yenile
DELETE FROM DocumentRegions WHERE ReferenceDocumentId = 5700;

INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (5700, 1, N'Vize Numarası (Sağ Üst Bölge ve Turuncu UV Floresan)', 550, 80, 350, 70);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (5700, 2, N'Hamili Bilgileri Alanı (Ad, Soyad, Pasaport No)', 120, 240, 450, 60);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (5700, 3, N'Vize Geçerlilik Bitiş Tarihi (Until / Do)', 450, 150, 280, 60);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (5700, 5, N'ICAO 9303 Formatlı Makine Okunabilir Vize MRZ Bandı', 40, 600, 870, 130);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (5700, 7, N'Çok Renkli UV Emniyet Lifleri (Mavi, Kırmızı, Sarı)', 100, 100, 750, 450);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (5700, 7, N'Sarı UV Görünmez Floresan Güvenlik Mürekkebi', 150, 150, 600, 350);

PRINT N'DocumentRegions: 5700 için 6 adet adli güvenlik bölgesi tanımlandı.';
PRINT N'Tamamlandı.';
