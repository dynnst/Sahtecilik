-- =========================================================================================
-- EdisonTD #7488 - Azerbaycan Diplomatik Biyometrik Pasaportu (Model 004) Veritabanı Kayıt Betiği
-- Veritabanı: PasaportDB (veya CEZA)
-- Oluşturulma Tarihi: 2026-11-09T22:02:06.314Z
-- =========================================================================================

SET NOCOUNT ON;

-- 1. Referans Belge Kaydını Ekle / Güncelle
IF NOT EXISTS (SELECT 1 FROM ReferenceDocuments WHERE Id = 7488)
BEGIN
    SET IDENTITY_INSERT ReferenceDocuments ON;
    INSERT INTO ReferenceDocuments (
        Id, Country, DocumentType, Description,
        VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath,
        CreatedAt, CreatedBy, CreatedBySicil, CreatedGate, SharingScope
    )
    VALUES (
        7488,
        N'Azerbaycan',
        N'Diplomatik Pasaport',
        N'Azerbaycan Diplomatik Biyometrik Pasaportu (Model 004 - 50 Sayfa) [EdisonTD: 558.DIP.004.S.0 - No: 7488]. Koyu kırmızı sentetik kapak, altın varak baskı, menteşeli polikarbonat veri sayfası, tek renk beyaz dikiş ipliği, lazer kazıma portre, kabartma (tactile relief), vize sayfalarında çift tonlu filigran (sayfa 3-50), sayfa 50 barkod ve çok renkli UV floresan korumalı adli referans belge kaydı.',
        N'/Uploads/References/7488/vis.jpg',
        N'/Uploads/References/7488/uv.jpg',
        N'/Uploads/References/7488/ir.jpg',
        N'/Uploads/References/7488/watermark.jpg',
        N'/Uploads/References/7488/microprint.jpg',
        GETDATE(),
        N'Naşit DAYAN',
        N'313258',
        N'ANTALYA GAZİPAŞA HAVA LİMANI',
        N'GateOnly'
    );
    SET IDENTITY_INSERT ReferenceDocuments OFF;
    PRINT N'ReferenceDocuments: 7488 nolu Azerbaycan Diplomatik Pasaportu başarıyla eklendi.';
END
ELSE
BEGIN
    UPDATE ReferenceDocuments SET
        Country = N'Azerbaycan',
        DocumentType = N'Diplomatik Pasaport',
        Description = N'Azerbaycan Diplomatik Biyometrik Pasaportu (Model 004 - 50 Sayfa) [EdisonTD: 558.DIP.004.S.0 - No: 7488]. Koyu kırmızı sentetik kapak, altın varak baskı, menteşeli polikarbonat veri sayfası, tek renk beyaz dikiş ipliği, lazer kazıma portre, kabartma (tactile relief), vize sayfalarında çift tonlu filigran (sayfa 3-50), sayfa 50 barkod ve çok renkli UV floresan korumalı adli referans belge kaydı.',
        VisibleImagePath = N'/Uploads/References/7488/vis.jpg',
        UvImagePath = N'/Uploads/References/7488/uv.jpg',
        IrImagePath = N'/Uploads/References/7488/ir.jpg',
        WatermarkImagePath = N'/Uploads/References/7488/watermark.jpg',
        MicroPrintImagePath = N'/Uploads/References/7488/microprint.jpg',
        SharingScope = N'GateOnly'
    WHERE Id = 7488;
    PRINT N'ReferenceDocuments: 7488 nolu Azerbaycan Diplomatik Pasaportu güncellendi.';
END

-- 2. Adli İnceleme Bölgelerini (DocumentRegions) Yenile
DELETE FROM DocumentRegions WHERE ReferenceDocumentId = 7488;

INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (7488, 0, N'Biyometrik Hamili Fotoğrafı (Lazer Kazıma Siyah-Beyaz Baskı)', 130, 360, 520, 710);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (7488, 1, N'Pasaport Numarası (Sağ Üst Bölge)', 1360, 130, 570, 120);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (7488, 2, N'Doğum Tarihi Alanı (Date of Birth)', 710, 640, 500, 80);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (7488, 3, N'Son Geçerlilik Tarihi (Date of Expiry)', 710, 980, 500, 80);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (7488, 4, N'Tek Renkli Beyaz Cilt Dikiş İpliği ve Polikarbonat Menteşe (Hinge)', 10, 20, 80, 1450);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (7488, 5, N'ICAO 9303 TD3 2-Satırlı Makine Okunabilir Alan (MRZ Bandı)', 70, 1180, 1940, 270);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (7488, 7, N'Lazer Kazıma Dokunsal Kabartma (Tactile Relief) ve Sürekli Çizgi Deseni', 130, 360, 520, 710);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (7488, 7, N'Çift Tonlu Vize Sayfaları Emniyet Filigranı (Sayfa 3-50)', 700, 250, 700, 600);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (7488, 7, N'Sayfa 50 Güvenlik Barkodu (Barcode)', 1300, 950, 600, 180);

PRINT N'DocumentRegions: 7488 için 9 adet adli güvenlik bölgesi tanımlandı.';
PRINT N'Tamamlandı.';
