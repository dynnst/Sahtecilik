-- =========================================================================================
-- EdisonTD #9280 - Belarus Seyahat Belgesi (002 - Model 2021) Veritabanı Kayıt Betiği
-- Veritabanı: PasaportDB (veya CEZA)
-- Oluşturulma Tarihi: 2026-11-09T22:02:03.777Z
-- =========================================================================================

SET NOCOUNT ON;

-- 1. Referans Belge Kaydını Ekle / Güncelle
IF NOT EXISTS (SELECT 1 FROM ReferenceDocuments WHERE Id = 9280)
BEGIN
    SET IDENTITY_INSERT ReferenceDocuments ON;
    INSERT INTO ReferenceDocuments (
        Id, Country, DocumentType, Description,
        VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath,
        CreatedAt, CreatedBy, CreatedBySicil, CreatedGate, SharingScope
    )
    VALUES (
        9280,
        N'Belarus',
        N'Seyahat Belgesi',
        N'Belarus Seyahat Belgesi (Travel Document - Model 2021) [EdisonTD: 541.TRD.002.S.0 - No: 9280]. Koyu kahverengi sentetik kapak, 32 sayfa, 5 yıl geçerlilik süresi, üç renkli dikiş ipliği (Yeşil, Kırmızı, Beyaz), menteşeli biyoveri sayfası, OVD difraktif eleman, vize filigranı ve Yeşil/Kırmızı UV floresan korumalı adli referans belge kaydı.',
        N'/Uploads/References/9280/vis.jpg',
        N'/Uploads/References/9280/uv.jpg',
        N'/Uploads/References/9280/ir.jpg',
        N'/Uploads/References/9280/watermark.jpg',
        N'/Uploads/References/9280/microprint.jpg',
        GETDATE(),
        N'Naşit DAYAN',
        N'313258',
        N'ANTALYA GAZİPAŞA HAVA LİMANI',
        N'GateOnly'
    );
    SET IDENTITY_INSERT ReferenceDocuments OFF;
    PRINT N'ReferenceDocuments: 9280 nolu Belarus belgesi başarıyla eklendi.';
END
ELSE
BEGIN
    UPDATE ReferenceDocuments SET
        Country = N'Belarus',
        DocumentType = N'Seyahat Belgesi',
        Description = N'Belarus Seyahat Belgesi (Travel Document - Model 2021) [EdisonTD: 541.TRD.002.S.0 - No: 9280]. Koyu kahverengi sentetik kapak, 32 sayfa, 5 yıl geçerlilik süresi, üç renkli dikiş ipliği (Yeşil, Kırmızı, Beyaz), menteşeli biyoveri sayfası, OVD difraktif eleman, vize filigranı ve Yeşil/Kırmızı UV floresan korumalı adli referans belge kaydı.',
        VisibleImagePath = N'/Uploads/References/9280/vis.jpg',
        UvImagePath = N'/Uploads/References/9280/uv.jpg',
        IrImagePath = N'/Uploads/References/9280/ir.jpg',
        WatermarkImagePath = N'/Uploads/References/9280/watermark.jpg',
        MicroPrintImagePath = N'/Uploads/References/9280/microprint.jpg',
        SharingScope = N'GateOnly'
    WHERE Id = 9280;
    PRINT N'ReferenceDocuments: 9280 nolu Belarus belgesi güncellendi.';
END

-- 2. Adli İnceleme Bölgelerini (DocumentRegions) Yenile
DELETE FROM DocumentRegions WHERE ReferenceDocumentId = 9280;

INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9280, 0, N'Biyometrik Renkli Portre ve OVD Güvenlik Elemanı', 120, 350, 520, 710);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9280, 1, N'Seyahat Belgesi Numarası (Sağ Üst)', 1350, 120, 580, 120);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9280, 2, N'Doğum Tarihi Alanı (Date of Birth)', 700, 620, 500, 80);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9280, 3, N'Son Geçerlilik Tarihi (5 Yıl Geçerlilik)', 700, 960, 500, 80);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9280, 4, N'Üç Renkli Dikiş İpliği (Yeşil, Kırmızı, Beyaz) ve Menteşe', 10, 20, 80, 1400);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9280, 5, N'ICAO 9303 TD3 2-Satırlı Makine Okunabilir Alan (MRZ Bandı)', 60, 1150, 1960, 260);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9280, 7, N'Sayfa 1-32 Emniyet Filigranı', 700, 250, 700, 600);

PRINT N'DocumentRegions: 9280 için 7 adet adli güvenlik bölgesi tanımlandı.';
PRINT N'Tamamlandı.';
