-- =========================================================================================
-- EdisonTD #9284 - Belarus Yabancılar Seyahat Belgesi (003 - Model 2021) Veritabanı Kayıt Betiği
-- Veritabanı: PasaportDB (veya CEZA)
-- Oluşturulma Tarihi: 2026-11-09T22:01:59.000Z
-- =========================================================================================

SET NOCOUNT ON;

-- 1. Referans Belge Kaydını Ekle / Güncelle
IF NOT EXISTS (SELECT 1 FROM ReferenceDocuments WHERE Id = 9284)
BEGIN
    SET IDENTITY_INSERT ReferenceDocuments ON;
    INSERT INTO ReferenceDocuments (
        Id, Country, DocumentType, Description,
        VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath,
        CreatedAt, CreatedBy, CreatedBySicil, CreatedGate, SharingScope
    )
    VALUES (
        9284,
        N'Belarus',
        N'Yabancılar Seyahat Belgesi',
        N'Belarus Yabancılar Seyahat Belgesi (Alien Travel Document - Model 2021) [EdisonTD: 541.ALP.003.S.0 - No: 9284]. Koyu yeşil sentetik kapak, 32 sayfalık kitapçık, üç renkli dikiş ipliği (Yeşil, Kırmızı, Beyaz), menteşeli biyoveri sayfası, OVD elemanı, kağıt filigranı ve Yeşil/Kırmızı UV floresan korumalı adli referans belge kaydı.',
        N'/Uploads/References/9284/vis.jpg',
        N'/Uploads/References/9284/uv.jpg',
        N'/Uploads/References/9284/ir.jpg',
        N'/Uploads/References/9284/watermark.jpg',
        N'/Uploads/References/9284/microprint.jpg',
        GETDATE(),
        N'Naşit DAYAN',
        N'313258',
        N'ANTALYA GAZİPAŞA HAVA LİMANI',
        N'GateOnly'
    );
    SET IDENTITY_INSERT ReferenceDocuments OFF;
    PRINT N'ReferenceDocuments: 9284 nolu Belarus belgesi başarıyla eklendi.';
END
ELSE
BEGIN
    UPDATE ReferenceDocuments SET
        Country = N'Belarus',
        DocumentType = N'Yabancılar Seyahat Belgesi',
        Description = N'Belarus Yabancılar Seyahat Belgesi (Alien Travel Document - Model 2021) [EdisonTD: 541.ALP.003.S.0 - No: 9284]. Koyu yeşil sentetik kapak, 32 sayfalık kitapçık, üç renkli dikiş ipliği (Yeşil, Kırmızı, Beyaz), menteşeli biyoveri sayfası, OVD elemanı, kağıt filigranı ve Yeşil/Kırmızı UV floresan korumalı adli referans belge kaydı.',
        VisibleImagePath = N'/Uploads/References/9284/vis.jpg',
        UvImagePath = N'/Uploads/References/9284/uv.jpg',
        IrImagePath = N'/Uploads/References/9284/ir.jpg',
        WatermarkImagePath = N'/Uploads/References/9284/watermark.jpg',
        MicroPrintImagePath = N'/Uploads/References/9284/microprint.jpg',
        SharingScope = N'GateOnly'
    WHERE Id = 9284;
    PRINT N'ReferenceDocuments: 9284 nolu Belarus belgesi güncellendi.';
END

-- 2. Adli İnceleme Bölgelerini (DocumentRegions) Yenile
DELETE FROM DocumentRegions WHERE ReferenceDocumentId = 9284;

INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9284, 0, N'Biyometrik Renkli Portre ve OVD Güvenlik Elemanı', 120, 350, 520, 710);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9284, 1, N'Belge Numarası (Sağ Üst Bölge)', 1350, 120, 580, 120);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9284, 2, N'Doğum Tarihi (Date of Birth)', 700, 620, 500, 80);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9284, 3, N'Son Geçerlilik Tarihi (Date of Expiry)', 700, 960, 500, 80);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9284, 4, N'Üç Renkli Dikiş İpliği (Yeşil, Kırmızı, Beyaz) ve Menteşe', 10, 20, 80, 1400);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9284, 5, N'ICAO 9303 TD3 2-Satırlı MRZ Bandı', 60, 1150, 1960, 260);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9284, 7, N'Sayfa 1-32 Emniyet Filigranı', 700, 250, 700, 600);

PRINT N'DocumentRegions: 9284 için 7 adet adli güvenlik bölgesi tanımlandı.';
PRINT N'Tamamlandı.';
