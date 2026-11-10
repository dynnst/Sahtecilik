-- =========================================================================================
-- EdisonTD #9903 - Belçika Yabancı İkamet İzni (Model 2022) (051 - Model 2022 (EU art. 8)) Veritabanı Kayıt Betiği
-- Veritabanı: PasaportDB (veya CEZA)
-- Oluşturulma Tarihi: 2026-11-09T22:29:25.332Z
-- =========================================================================================

SET NOCOUNT ON;

-- 1. Referans Belge Kaydını Ekle / Güncelle
IF NOT EXISTS (SELECT 1 FROM ReferenceDocuments WHERE Id = 9903)
BEGIN
    SET IDENTITY_INSERT ReferenceDocuments ON;
    INSERT INTO ReferenceDocuments (
        Id, Country, DocumentType, Description,
        VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath,
        CreatedAt, CreatedBy, CreatedBySicil, CreatedGate, SharingScope
    )
    VALUES (
        9903,
        N'Belçika',
        N'Yabancı İkamet İzni (Model 2022)',
        N'Belçika Yeni Nesil AB İkamet İzni Kartı (Model 2022 - EU art. 8) [EdisonTD: 504.ARP.051.S.0 - No: 9903]. Çok renkli polikarbonat gövde, temaslı/temassız çip, dokunsal kabartma, OVD optik eleman, mikroyazı (turuncu/pembe), arka yüz TD1 MRZ ve Beyaz/Mavi & Sarı UV floresan korumalı adli referans kart kaydı.',
        N'/Uploads/References/9903/vis.jpg',
        N'/Uploads/References/9903/uv.jpg',
        N'/Uploads/References/9903/ir.jpg',
        N'/Uploads/References/9903/watermark.jpg',
        N'/Uploads/References/9903/microprint.jpg',
        GETDATE(),
        N'Naşit DAYAN',
        N'313258',
        N'ANTALYA GAZİPAŞA HAVA LİMANI',
        N'GateOnly'
    );
    SET IDENTITY_INSERT ReferenceDocuments OFF;
    PRINT N'ReferenceDocuments: 9903 nolu Belçika belgesi başarıyla eklendi.';
END
ELSE
BEGIN
    UPDATE ReferenceDocuments SET
        Country = N'Belçika',
        DocumentType = N'Yabancı İkamet İzni (Model 2022)',
        Description = N'Belçika Yeni Nesil AB İkamet İzni Kartı (Model 2022 - EU art. 8) [EdisonTD: 504.ARP.051.S.0 - No: 9903]. Çok renkli polikarbonat gövde, temaslı/temassız çip, dokunsal kabartma, OVD optik eleman, mikroyazı (turuncu/pembe), arka yüz TD1 MRZ ve Beyaz/Mavi & Sarı UV floresan korumalı adli referans kart kaydı.',
        VisibleImagePath = N'/Uploads/References/9903/vis.jpg',
        UvImagePath = N'/Uploads/References/9903/uv.jpg',
        IrImagePath = N'/Uploads/References/9903/ir.jpg',
        WatermarkImagePath = N'/Uploads/References/9903/watermark.jpg',
        MicroPrintImagePath = N'/Uploads/References/9903/microprint.jpg',
        SharingScope = N'GateOnly'
    WHERE Id = 9903;
    PRINT N'ReferenceDocuments: 9903 nolu Belçika belgesi güncellendi.';
END

-- 2. Adli İnceleme Bölgelerini (DocumentRegions) Yenile
DELETE FROM DocumentRegions WHERE ReferenceDocumentId = 9903;

INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9903, 0, N'Biyometrik Renkli Portre ve OVD Güvenlik Elemanı', 100, 250, 550, 750);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9903, 1, N'Kimlik Kartı / Belge Numarası', 1300, 150, 650, 150);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9903, 2, N'Doğum Tarihi (Date of Birth)', 750, 550, 500, 90);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9903, 3, N'Son Geçerlilik Tarihi (Date of Expiry)', 750, 880, 500, 90);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9903, 5, N'ICAO 9303 TD1 3-Satırlı MRZ Alanı (Arka Yüz)', 80, 1000, 1940, 280);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9903, 7, N'Biyometrik Çip ve Optik Değişken Eleman (OVD)', 1350, 450, 600, 450);

PRINT N'DocumentRegions: 9903 için 6 adet adli güvenlik bölgesi tanımlandı.';
PRINT N'Tamamlandı.';
