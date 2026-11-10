-- =========================================================================================
-- EdisonTD #9271 - Belarus Ulusal Biyometrik Pasaport (004 - Model 2021) Veritabanı Kayıt Betiği
-- Veritabanı: PasaportDB (veya CEZA)
-- Oluşturulma Tarihi: 2026-11-09T22:01:50.330Z
-- =========================================================================================

SET NOCOUNT ON;

-- 1. Referans Belge Kaydını Ekle / Güncelle
IF NOT EXISTS (SELECT 1 FROM ReferenceDocuments WHERE Id = 9271)
BEGIN
    SET IDENTITY_INSERT ReferenceDocuments ON;
    INSERT INTO ReferenceDocuments (
        Id, Country, DocumentType, Description,
        VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath,
        CreatedAt, CreatedBy, CreatedBySicil, CreatedGate, SharingScope
    )
    VALUES (
        9271,
        N'Belarus',
        N'Ulusal Biyometrik Pasaport',
        N'Belarus Ulusal Biyometrik Pasaportu (Model 2021 - 32 Sayfa) [EdisonTD: 541.NAP.004.S.0 - No: 9271]. Koyu mavi sentetik kapak, menteşeli biyoveri sayfası, üç renkli dikiş ipliği (Yeşil, Kırmızı, Beyaz), entegre renkli portre, optik değişken laminat (OVD), vize sayfalarında emniyet filigranı ve Yeşil/Kırmızı UV floresan korumalı adli referans belge kaydı.',
        N'/Uploads/References/9271/vis.jpg',
        N'/Uploads/References/9271/uv.jpg',
        N'/Uploads/References/9271/ir.jpg',
        N'/Uploads/References/9271/watermark.jpg',
        N'/Uploads/References/9271/microprint.jpg',
        GETDATE(),
        N'Naşit DAYAN',
        N'313258',
        N'ANTALYA GAZİPAŞA HAVA LİMANI',
        N'GateOnly'
    );
    SET IDENTITY_INSERT ReferenceDocuments OFF;
    PRINT N'ReferenceDocuments: 9271 nolu Belarus belgesi başarıyla eklendi.';
END
ELSE
BEGIN
    UPDATE ReferenceDocuments SET
        Country = N'Belarus',
        DocumentType = N'Ulusal Biyometrik Pasaport',
        Description = N'Belarus Ulusal Biyometrik Pasaportu (Model 2021 - 32 Sayfa) [EdisonTD: 541.NAP.004.S.0 - No: 9271]. Koyu mavi sentetik kapak, menteşeli biyoveri sayfası, üç renkli dikiş ipliği (Yeşil, Kırmızı, Beyaz), entegre renkli portre, optik değişken laminat (OVD), vize sayfalarında emniyet filigranı ve Yeşil/Kırmızı UV floresan korumalı adli referans belge kaydı.',
        VisibleImagePath = N'/Uploads/References/9271/vis.jpg',
        UvImagePath = N'/Uploads/References/9271/uv.jpg',
        IrImagePath = N'/Uploads/References/9271/ir.jpg',
        WatermarkImagePath = N'/Uploads/References/9271/watermark.jpg',
        MicroPrintImagePath = N'/Uploads/References/9271/microprint.jpg',
        SharingScope = N'GateOnly'
    WHERE Id = 9271;
    PRINT N'ReferenceDocuments: 9271 nolu Belarus belgesi güncellendi.';
END

-- 2. Adli İnceleme Bölgelerini (DocumentRegions) Yenile
DELETE FROM DocumentRegions WHERE ReferenceDocumentId = 9271;

INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9271, 0, N'Entegre Renkli Biyometrik Portre ve OVD Laminat', 120, 350, 520, 710);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9271, 1, N'Pasaport Numarası (Sağ Üst Bölge)', 1350, 120, 580, 120);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9271, 2, N'Doğum Tarihi (Date of Birth)', 700, 620, 500, 80);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9271, 3, N'Son Geçerlilik Tarihi (Date of Expiry - 10 Yıl)', 700, 960, 500, 80);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9271, 4, N'Üç Renkli Cilt Dikiş İpliği (Yeşil, Kırmızı, Beyaz) ve Menteşe', 10, 20, 80, 1400);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9271, 5, N'ICAO 9303 TD3 2-Satırlı Makine Okunabilir Alan (MRZ Bandı)', 60, 1150, 1960, 260);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9271, 7, N'Optik Değişken Laminat (OVD Diffractive Laminate)', 500, 350, 500, 450);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9271, 7, N'Vize Sayfaları Emniyet Filigranı (Sayfa 1-32)', 700, 250, 700, 600);

PRINT N'DocumentRegions: 9271 için 8 adet adli güvenlik bölgesi tanımlandı.';
PRINT N'Tamamlandı.';
