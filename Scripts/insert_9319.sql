-- =========================================================================================
-- EdisonTD #9319 - Belçika Sürekli İkamet İzni Kartı (001 - TITRE DE SEJOUR (Fransızca)) Veritabanı Kayıt Betiği
-- Veritabanı: PasaportDB (veya CEZA)
-- Oluşturulma Tarihi: 2026-11-09T22:29:14.392Z
-- =========================================================================================

SET NOCOUNT ON;

-- 1. Referans Belge Kaydını Ekle / Güncelle
IF NOT EXISTS (SELECT 1 FROM ReferenceDocuments WHERE Id = 9319)
BEGIN
    SET IDENTITY_INSERT ReferenceDocuments ON;
    INSERT INTO ReferenceDocuments (
        Id, Country, DocumentType, Description,
        VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath,
        CreatedAt, CreatedBy, CreatedBySicil, CreatedGate, SharingScope
    )
    VALUES (
        9319,
        N'Belçika',
        N'Sürekli İkamet İzni Kartı',
        N'Belçika Sürekli İkamet İzni Kartı (Titre de Séjour - Model 001) [EdisonTD: 504.PRP.001.S.0 - No: 9319]. Polikarbonat ID-1 gövde, AB ortak formatı, entegre biyometrik akıllı çip, OVD difraktif kinegram, lazer gravür portre, arka yüz 3-satırlı TD1 MRZ ve Yeşil/Sarı UV floresan korumalı adli referans ikamet kartı kaydı.',
        N'/Uploads/References/9319/vis.jpg',
        N'/Uploads/References/9319/uv.jpg',
        N'/Uploads/References/9319/ir.jpg',
        N'/Uploads/References/9319/watermark.jpg',
        N'/Uploads/References/9319/microprint.jpg',
        GETDATE(),
        N'Naşit DAYAN',
        N'313258',
        N'ANTALYA GAZİPAŞA HAVA LİMANI',
        N'GateOnly'
    );
    SET IDENTITY_INSERT ReferenceDocuments OFF;
    PRINT N'ReferenceDocuments: 9319 nolu Belçika belgesi başarıyla eklendi.';
END
ELSE
BEGIN
    UPDATE ReferenceDocuments SET
        Country = N'Belçika',
        DocumentType = N'Sürekli İkamet İzni Kartı',
        Description = N'Belçika Sürekli İkamet İzni Kartı (Titre de Séjour - Model 001) [EdisonTD: 504.PRP.001.S.0 - No: 9319]. Polikarbonat ID-1 gövde, AB ortak formatı, entegre biyometrik akıllı çip, OVD difraktif kinegram, lazer gravür portre, arka yüz 3-satırlı TD1 MRZ ve Yeşil/Sarı UV floresan korumalı adli referans ikamet kartı kaydı.',
        VisibleImagePath = N'/Uploads/References/9319/vis.jpg',
        UvImagePath = N'/Uploads/References/9319/uv.jpg',
        IrImagePath = N'/Uploads/References/9319/ir.jpg',
        WatermarkImagePath = N'/Uploads/References/9319/watermark.jpg',
        MicroPrintImagePath = N'/Uploads/References/9319/microprint.jpg',
        SharingScope = N'GateOnly'
    WHERE Id = 9319;
    PRINT N'ReferenceDocuments: 9319 nolu Belçika belgesi güncellendi.';
END

-- 2. Adli İnceleme Bölgelerini (DocumentRegions) Yenile
DELETE FROM DocumentRegions WHERE ReferenceDocumentId = 9319;

INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9319, 0, N'Biyometrik Renkli Portre ve OVD Güvenlik Elemanı', 100, 250, 550, 750);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9319, 1, N'Kimlik Kartı / Belge Numarası', 1300, 150, 650, 150);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9319, 2, N'Doğum Tarihi (Date of Birth)', 750, 550, 500, 90);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9319, 3, N'Son Geçerlilik Tarihi (Date of Expiry)', 750, 880, 500, 90);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9319, 5, N'ICAO 9303 TD1 3-Satırlı MRZ Alanı (Arka Yüz)', 80, 1000, 1940, 280);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9319, 7, N'Biyometrik Çip ve Optik Değişken Eleman (OVD)', 1350, 450, 600, 450);

PRINT N'DocumentRegions: 9319 için 6 adet adli güvenlik bölgesi tanımlandı.';
PRINT N'Tamamlandı.';
