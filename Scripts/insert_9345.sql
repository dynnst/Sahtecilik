-- =========================================================================================
-- EdisonTD #9345 - Belçika Yabancılar Seyahat Belgesi (014 - Model 2022) Veritabanı Kayıt Betiği
-- Veritabanı: PasaportDB (veya CEZA)
-- Oluşturulma Tarihi: 2026-11-09T22:29:08.447Z
-- =========================================================================================

SET NOCOUNT ON;

-- 1. Referans Belge Kaydını Ekle / Güncelle
IF NOT EXISTS (SELECT 1 FROM ReferenceDocuments WHERE Id = 9345)
BEGIN
    SET IDENTITY_INSERT ReferenceDocuments ON;
    INSERT INTO ReferenceDocuments (
        Id, Country, DocumentType, Description,
        VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath,
        CreatedAt, CreatedBy, CreatedBySicil, CreatedGate, SharingScope
    )
    VALUES (
        9345,
        N'Belçika',
        N'Yabancılar Seyahat Belgesi',
        N'Belçika Yabancılar Seyahat Belgesi (Alien Travel Document - Model 2022) [EdisonTD: 504.ALP.014.S.0 - No: 9345]. Koyu gri sentetik kapak, vatansız ve yabancılar için seyahat belgesi, menteşeli polikarbonat biyoveri sayfası, OVD elemanı, vize filigranı ve çok renkli UV floresan korumalı adli referans belge kaydı.',
        N'/Uploads/References/9345/vis.jpg',
        N'/Uploads/References/9345/uv.jpg',
        N'/Uploads/References/9345/ir.jpg',
        N'/Uploads/References/9345/watermark.jpg',
        N'/Uploads/References/9345/microprint.jpg',
        GETDATE(),
        N'Naşit DAYAN',
        N'313258',
        N'ANTALYA GAZİPAŞA HAVA LİMANI',
        N'GateOnly'
    );
    SET IDENTITY_INSERT ReferenceDocuments OFF;
    PRINT N'ReferenceDocuments: 9345 nolu Belçika belgesi başarıyla eklendi.';
END
ELSE
BEGIN
    UPDATE ReferenceDocuments SET
        Country = N'Belçika',
        DocumentType = N'Yabancılar Seyahat Belgesi',
        Description = N'Belçika Yabancılar Seyahat Belgesi (Alien Travel Document - Model 2022) [EdisonTD: 504.ALP.014.S.0 - No: 9345]. Koyu gri sentetik kapak, vatansız ve yabancılar için seyahat belgesi, menteşeli polikarbonat biyoveri sayfası, OVD elemanı, vize filigranı ve çok renkli UV floresan korumalı adli referans belge kaydı.',
        VisibleImagePath = N'/Uploads/References/9345/vis.jpg',
        UvImagePath = N'/Uploads/References/9345/uv.jpg',
        IrImagePath = N'/Uploads/References/9345/ir.jpg',
        WatermarkImagePath = N'/Uploads/References/9345/watermark.jpg',
        MicroPrintImagePath = N'/Uploads/References/9345/microprint.jpg',
        SharingScope = N'GateOnly'
    WHERE Id = 9345;
    PRINT N'ReferenceDocuments: 9345 nolu Belçika belgesi güncellendi.';
END

-- 2. Adli İnceleme Bölgelerini (DocumentRegions) Yenile
DELETE FROM DocumentRegions WHERE ReferenceDocumentId = 9345;

INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9345, 0, N'Biyometrik Portre ve OVD Güvenlik Elemanı', 120, 350, 520, 710);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9345, 1, N'Pasaport Numarası (Sağ Üst Bölge)', 1350, 120, 580, 120);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9345, 2, N'Doğum Tarihi (Date of Birth)', 700, 620, 500, 80);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9345, 3, N'Son Geçerlilik Tarihi (Date of Expiry)', 700, 960, 500, 80);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9345, 4, N'Cilt Dikiş İpliği ve Polikarbonat Menteşe (Hinge)', 10, 20, 80, 1400);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9345, 5, N'ICAO 9303 TD3 2-Satırlı Makine Okunabilir Alan (MRZ Bandı)', 60, 1150, 1960, 260);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9345, 7, N'Vize Sayfaları Emniyet Filigranı', 700, 250, 700, 600);

PRINT N'DocumentRegions: 9345 için 7 adet adli güvenlik bölgesi tanımlandı.';
PRINT N'Tamamlandı.';
