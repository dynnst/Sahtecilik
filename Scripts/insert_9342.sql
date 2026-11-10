-- =========================================================================================
-- EdisonTD #9342 - Belçika Kimlik Kartı (Hollandaca) (023 - Model 2021 (Hollandaca/Flamanca)) Veritabanı Kayıt Betiği
-- Veritabanı: PasaportDB (veya CEZA)
-- Oluşturulma Tarihi: 2026-11-09T22:28:59.908Z
-- =========================================================================================

SET NOCOUNT ON;

-- 1. Referans Belge Kaydını Ekle / Güncelle
IF NOT EXISTS (SELECT 1 FROM ReferenceDocuments WHERE Id = 9342)
BEGIN
    SET IDENTITY_INSERT ReferenceDocuments ON;
    INSERT INTO ReferenceDocuments (
        Id, Country, DocumentType, Description,
        VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath,
        CreatedAt, CreatedBy, CreatedBySicil, CreatedGate, SharingScope
    )
    VALUES (
        9342,
        N'Belçika',
        N'Kimlik Kartı (Hollandaca)',
        N'Belçika Biyometrik Kimlik Kartı (Model 2021 - Birinci Dil Hollandaca/Flamanca) [EdisonTD: 504.IDC.023.S.0 - No: 9342]. ID-1 polikarbonat gövde, Identiteitskaart ibaresi, akıllı çip, OVD difraktif eleman, dokunsal kabartma, 3-satırlı TD1 MRZ ve Yeşil/Sarı UV floresan korumalı adli referans kart kaydı.',
        N'/Uploads/References/9342/vis.jpg',
        N'/Uploads/References/9342/uv.jpg',
        N'/Uploads/References/9342/ir.jpg',
        N'/Uploads/References/9342/watermark.jpg',
        N'/Uploads/References/9342/microprint.jpg',
        GETDATE(),
        N'Naşit DAYAN',
        N'313258',
        N'ANTALYA GAZİPAŞA HAVA LİMANI',
        N'GateOnly'
    );
    SET IDENTITY_INSERT ReferenceDocuments OFF;
    PRINT N'ReferenceDocuments: 9342 nolu Belçika belgesi başarıyla eklendi.';
END
ELSE
BEGIN
    UPDATE ReferenceDocuments SET
        Country = N'Belçika',
        DocumentType = N'Kimlik Kartı (Hollandaca)',
        Description = N'Belçika Biyometrik Kimlik Kartı (Model 2021 - Birinci Dil Hollandaca/Flamanca) [EdisonTD: 504.IDC.023.S.0 - No: 9342]. ID-1 polikarbonat gövde, Identiteitskaart ibaresi, akıllı çip, OVD difraktif eleman, dokunsal kabartma, 3-satırlı TD1 MRZ ve Yeşil/Sarı UV floresan korumalı adli referans kart kaydı.',
        VisibleImagePath = N'/Uploads/References/9342/vis.jpg',
        UvImagePath = N'/Uploads/References/9342/uv.jpg',
        IrImagePath = N'/Uploads/References/9342/ir.jpg',
        WatermarkImagePath = N'/Uploads/References/9342/watermark.jpg',
        MicroPrintImagePath = N'/Uploads/References/9342/microprint.jpg',
        SharingScope = N'GateOnly'
    WHERE Id = 9342;
    PRINT N'ReferenceDocuments: 9342 nolu Belçika belgesi güncellendi.';
END

-- 2. Adli İnceleme Bölgelerini (DocumentRegions) Yenile
DELETE FROM DocumentRegions WHERE ReferenceDocumentId = 9342;

INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9342, 0, N'Biyometrik Renkli Portre ve OVD Güvenlik Elemanı', 100, 250, 550, 750);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9342, 1, N'Kimlik Kartı / Belge Numarası', 1300, 150, 650, 150);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9342, 2, N'Doğum Tarihi (Date of Birth)', 750, 550, 500, 90);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9342, 3, N'Son Geçerlilik Tarihi (Date of Expiry)', 750, 880, 500, 90);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9342, 5, N'ICAO 9303 TD1 3-Satırlı MRZ Alanı (Arka Yüz)', 80, 1000, 1940, 280);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9342, 7, N'Biyometrik Çip ve Optik Değişken Eleman (OVD)', 1350, 450, 600, 450);

PRINT N'DocumentRegions: 9342 için 6 adet adli güvenlik bölgesi tanımlandı.';
PRINT N'Tamamlandı.';
