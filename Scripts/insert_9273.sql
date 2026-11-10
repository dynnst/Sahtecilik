-- =========================================================================================
-- EdisonTD #9273 - Belarus Diplomatik Pasaport (004 - Model 2021) Veritabanı Kayıt Betiği
-- Veritabanı: PasaportDB (veya CEZA)
-- Oluşturulma Tarihi: 2026-11-09T22:01:56.134Z
-- =========================================================================================

SET NOCOUNT ON;

-- 1. Referans Belge Kaydını Ekle / Güncelle
IF NOT EXISTS (SELECT 1 FROM ReferenceDocuments WHERE Id = 9273)
BEGIN
    SET IDENTITY_INSERT ReferenceDocuments ON;
    INSERT INTO ReferenceDocuments (
        Id, Country, DocumentType, Description,
        VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath,
        CreatedAt, CreatedBy, CreatedBySicil, CreatedGate, SharingScope
    )
    VALUES (
        9273,
        N'Belarus',
        N'Diplomatik Pasaport',
        N'Belarus Diplomatik Biyometrik Pasaportu (Model 2021 - 32 Sayfa) [EdisonTD: 541.DIP.004.S.0 - No: 9273]. Koyu yeşil sentetik kapak, altın varak baskı, 5 yıl geçerlilik süresi, üç renkli dikiş ipliği (Yeşil, Kırmızı, Beyaz), menteşeli biyoveri sayfası, OVD korumalı renkli portre, vize filigranı ve Yeşil/Kırmızı UV floresan korumalı adli referans belge kaydı.',
        N'/Uploads/References/9273/vis.jpg',
        N'/Uploads/References/9273/uv.jpg',
        N'/Uploads/References/9273/ir.jpg',
        N'/Uploads/References/9273/watermark.jpg',
        N'/Uploads/References/9273/microprint.jpg',
        GETDATE(),
        N'Naşit DAYAN',
        N'313258',
        N'ANTALYA GAZİPAŞA HAVA LİMANI',
        N'GateOnly'
    );
    SET IDENTITY_INSERT ReferenceDocuments OFF;
    PRINT N'ReferenceDocuments: 9273 nolu Belarus belgesi başarıyla eklendi.';
END
ELSE
BEGIN
    UPDATE ReferenceDocuments SET
        Country = N'Belarus',
        DocumentType = N'Diplomatik Pasaport',
        Description = N'Belarus Diplomatik Biyometrik Pasaportu (Model 2021 - 32 Sayfa) [EdisonTD: 541.DIP.004.S.0 - No: 9273]. Koyu yeşil sentetik kapak, altın varak baskı, 5 yıl geçerlilik süresi, üç renkli dikiş ipliği (Yeşil, Kırmızı, Beyaz), menteşeli biyoveri sayfası, OVD korumalı renkli portre, vize filigranı ve Yeşil/Kırmızı UV floresan korumalı adli referans belge kaydı.',
        VisibleImagePath = N'/Uploads/References/9273/vis.jpg',
        UvImagePath = N'/Uploads/References/9273/uv.jpg',
        IrImagePath = N'/Uploads/References/9273/ir.jpg',
        WatermarkImagePath = N'/Uploads/References/9273/watermark.jpg',
        MicroPrintImagePath = N'/Uploads/References/9273/microprint.jpg',
        SharingScope = N'GateOnly'
    WHERE Id = 9273;
    PRINT N'ReferenceDocuments: 9273 nolu Belarus belgesi güncellendi.';
END

-- 2. Adli İnceleme Bölgelerini (DocumentRegions) Yenile
DELETE FROM DocumentRegions WHERE ReferenceDocumentId = 9273;

INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9273, 0, N'Biyometrik Renkli Portre ve OVD Güvenlik Cihazı', 120, 350, 520, 710);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9273, 1, N'Diplomatik Pasaport Numarası (Sağ Üst)', 1350, 120, 580, 120);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9273, 2, N'Doğum Tarihi Alanı (Date of Birth)', 700, 620, 500, 80);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9273, 3, N'Son Geçerlilik Tarihi (5 Yıl Geçerlilik)', 700, 960, 500, 80);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9273, 4, N'Üç Renkli Cilt Dikiş İpliği (Yeşil, Kırmızı, Beyaz) ve Menteşe', 10, 20, 80, 1400);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9273, 5, N'ICAO 9303 TD3 2-Satırlı Makine Okunabilir Alan (MRZ Bandı)', 60, 1150, 1960, 260);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9273, 7, N'Vize Sayfaları Emniyet Filigranı (Sayfa 1-32)', 700, 250, 700, 600);

PRINT N'DocumentRegions: 9273 için 7 adet adli güvenlik bölgesi tanımlandı.';
PRINT N'Tamamlandı.';
