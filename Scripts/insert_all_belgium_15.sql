-- =========================================================================================
-- EdisonTD #9328 - Belçika Ulusal Biyometrik Pasaport (66 Sayfa) (026 - Model 2022 (66 Sayfa)) Veritabanı Kayıt Betiği
-- Veritabanı: PasaportDB (veya CEZA)
-- Oluşturulma Tarihi: 2026-11-09T22:28:48.219Z
-- =========================================================================================

SET NOCOUNT ON;

-- 1. Referans Belge Kaydını Ekle / Güncelle
IF NOT EXISTS (SELECT 1 FROM ReferenceDocuments WHERE Id = 9328)
BEGIN
    SET IDENTITY_INSERT ReferenceDocuments ON;
    INSERT INTO ReferenceDocuments (
        Id, Country, DocumentType, Description,
        VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath,
        CreatedAt, CreatedBy, CreatedBySicil, CreatedGate, SharingScope
    )
    VALUES (
        9328,
        N'Belçika',
        N'Ulusal Biyometrik Pasaport (66 Sayfa)',
        N'Belçika Ulusal Biyometrik Pasaportu (Model 2022 - 66 Sayfa) [EdisonTD: 504.NAP.026.S.0 - No: 9328]. Bordo sentetik kapak, 66 sayfalık sık seyahat edenler için kitapçık, menteşeli polikarbonat biyoveri sayfası, OVD difraktif eleman, çizgi roman motifli güvenlik desenleri, sayfa 3-66 filigran ve UV floresan korumalı adli referans belge kaydı.',
        N'/Uploads/References/9328/vis.jpg',
        N'/Uploads/References/9328/uv.jpg',
        N'/Uploads/References/9328/ir.jpg',
        N'/Uploads/References/9328/watermark.jpg',
        N'/Uploads/References/9328/microprint.jpg',
        GETDATE(),
        N'Naşit DAYAN',
        N'313258',
        N'ANTALYA GAZİPAŞA HAVA LİMANI',
        N'GateOnly'
    );
    SET IDENTITY_INSERT ReferenceDocuments OFF;
    PRINT N'ReferenceDocuments: 9328 nolu Belçika belgesi başarıyla eklendi.';
END
ELSE
BEGIN
    UPDATE ReferenceDocuments SET
        Country = N'Belçika',
        DocumentType = N'Ulusal Biyometrik Pasaport (66 Sayfa)',
        Description = N'Belçika Ulusal Biyometrik Pasaportu (Model 2022 - 66 Sayfa) [EdisonTD: 504.NAP.026.S.0 - No: 9328]. Bordo sentetik kapak, 66 sayfalık sık seyahat edenler için kitapçık, menteşeli polikarbonat biyoveri sayfası, OVD difraktif eleman, çizgi roman motifli güvenlik desenleri, sayfa 3-66 filigran ve UV floresan korumalı adli referans belge kaydı.',
        VisibleImagePath = N'/Uploads/References/9328/vis.jpg',
        UvImagePath = N'/Uploads/References/9328/uv.jpg',
        IrImagePath = N'/Uploads/References/9328/ir.jpg',
        WatermarkImagePath = N'/Uploads/References/9328/watermark.jpg',
        MicroPrintImagePath = N'/Uploads/References/9328/microprint.jpg',
        SharingScope = N'GateOnly'
    WHERE Id = 9328;
    PRINT N'ReferenceDocuments: 9328 nolu Belçika belgesi güncellendi.';
END

-- 2. Adli İnceleme Bölgelerini (DocumentRegions) Yenile
DELETE FROM DocumentRegions WHERE ReferenceDocumentId = 9328;

INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9328, 0, N'Biyometrik Portre ve OVD Güvenlik Elemanı', 120, 350, 520, 710);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9328, 1, N'Pasaport Numarası (Sağ Üst Bölge)', 1350, 120, 580, 120);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9328, 2, N'Doğum Tarihi (Date of Birth)', 700, 620, 500, 80);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9328, 3, N'Son Geçerlilik Tarihi (Date of Expiry)', 700, 960, 500, 80);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9328, 4, N'Cilt Dikiş İpliği ve Polikarbonat Menteşe (Hinge)', 10, 20, 80, 1400);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9328, 5, N'ICAO 9303 TD3 2-Satırlı Makine Okunabilir Alan (MRZ Bandı)', 60, 1150, 1960, 260);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9328, 7, N'Vize Sayfaları Emniyet Filigranı', 700, 250, 700, 600);

PRINT N'DocumentRegions: 9328 için 7 adet adli güvenlik bölgesi tanımlandı.';
PRINT N'Tamamlandı.';


-- ==========================================

-- =========================================================================================
-- EdisonTD #9310 - Belçika Ulusal Biyometrik Pasaport (34 Sayfa) (025 - Model 2022 (34 Sayfa)) Veritabanı Kayıt Betiği
-- Veritabanı: PasaportDB (veya CEZA)
-- Oluşturulma Tarihi: 2026-11-09T22:28:51.184Z
-- =========================================================================================

SET NOCOUNT ON;

-- 1. Referans Belge Kaydını Ekle / Güncelle
IF NOT EXISTS (SELECT 1 FROM ReferenceDocuments WHERE Id = 9310)
BEGIN
    SET IDENTITY_INSERT ReferenceDocuments ON;
    INSERT INTO ReferenceDocuments (
        Id, Country, DocumentType, Description,
        VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath,
        CreatedAt, CreatedBy, CreatedBySicil, CreatedGate, SharingScope
    )
    VALUES (
        9310,
        N'Belçika',
        N'Ulusal Biyometrik Pasaport (34 Sayfa)',
        N'Belçika Standart Ulusal Biyometrik Pasaportu (Model 2022 - 34 Sayfa) [EdisonTD: 504.NAP.025.S.0 - No: 9310]. Koyu kırmızı sentetik kapak, 34 sayfa, menteşeli polikarbonat biyoveri sayfası, OVD optik eleman, çizgi roman kültürel motifleri, vize filigranı ve çok renkli UV floresan korumalı adli referans belge kaydı.',
        N'/Uploads/References/9310/vis.jpg',
        N'/Uploads/References/9310/uv.jpg',
        N'/Uploads/References/9310/ir.jpg',
        N'/Uploads/References/9310/watermark.jpg',
        N'/Uploads/References/9310/microprint.jpg',
        GETDATE(),
        N'Naşit DAYAN',
        N'313258',
        N'ANTALYA GAZİPAŞA HAVA LİMANI',
        N'GateOnly'
    );
    SET IDENTITY_INSERT ReferenceDocuments OFF;
    PRINT N'ReferenceDocuments: 9310 nolu Belçika belgesi başarıyla eklendi.';
END
ELSE
BEGIN
    UPDATE ReferenceDocuments SET
        Country = N'Belçika',
        DocumentType = N'Ulusal Biyometrik Pasaport (34 Sayfa)',
        Description = N'Belçika Standart Ulusal Biyometrik Pasaportu (Model 2022 - 34 Sayfa) [EdisonTD: 504.NAP.025.S.0 - No: 9310]. Koyu kırmızı sentetik kapak, 34 sayfa, menteşeli polikarbonat biyoveri sayfası, OVD optik eleman, çizgi roman kültürel motifleri, vize filigranı ve çok renkli UV floresan korumalı adli referans belge kaydı.',
        VisibleImagePath = N'/Uploads/References/9310/vis.jpg',
        UvImagePath = N'/Uploads/References/9310/uv.jpg',
        IrImagePath = N'/Uploads/References/9310/ir.jpg',
        WatermarkImagePath = N'/Uploads/References/9310/watermark.jpg',
        MicroPrintImagePath = N'/Uploads/References/9310/microprint.jpg',
        SharingScope = N'GateOnly'
    WHERE Id = 9310;
    PRINT N'ReferenceDocuments: 9310 nolu Belçika belgesi güncellendi.';
END

-- 2. Adli İnceleme Bölgelerini (DocumentRegions) Yenile
DELETE FROM DocumentRegions WHERE ReferenceDocumentId = 9310;

INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9310, 0, N'Biyometrik Portre ve OVD Güvenlik Elemanı', 120, 350, 520, 710);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9310, 1, N'Pasaport Numarası (Sağ Üst Bölge)', 1350, 120, 580, 120);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9310, 2, N'Doğum Tarihi (Date of Birth)', 700, 620, 500, 80);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9310, 3, N'Son Geçerlilik Tarihi (Date of Expiry)', 700, 960, 500, 80);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9310, 4, N'Cilt Dikiş İpliği ve Polikarbonat Menteşe (Hinge)', 10, 20, 80, 1400);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9310, 5, N'ICAO 9303 TD3 2-Satırlı Makine Okunabilir Alan (MRZ Bandı)', 60, 1150, 1960, 260);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9310, 7, N'Vize Sayfaları Emniyet Filigranı', 700, 250, 700, 600);

PRINT N'DocumentRegions: 9310 için 7 adet adli güvenlik bölgesi tanımlandı.';
PRINT N'Tamamlandı.';


-- ==========================================

-- =========================================================================================
-- EdisonTD #9354 - Belçika Kimlik Kartı (Almanca) (025 - Model 2021 (Almanca)) Veritabanı Kayıt Betiği
-- Veritabanı: PasaportDB (veya CEZA)
-- Oluşturulma Tarihi: 2026-11-09T22:28:54.010Z
-- =========================================================================================

SET NOCOUNT ON;

-- 1. Referans Belge Kaydını Ekle / Güncelle
IF NOT EXISTS (SELECT 1 FROM ReferenceDocuments WHERE Id = 9354)
BEGIN
    SET IDENTITY_INSERT ReferenceDocuments ON;
    INSERT INTO ReferenceDocuments (
        Id, Country, DocumentType, Description,
        VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath,
        CreatedAt, CreatedBy, CreatedBySicil, CreatedGate, SharingScope
    )
    VALUES (
        9354,
        N'Belçika',
        N'Kimlik Kartı (Almanca)',
        N'Belçika Biyometrik Kimlik Kartı (Model 2021 - Birinci Dil Almanca) [EdisonTD: 504.IDC.025.S.0 - No: 9354]. ID-1 polikarbonat gövde, temassız/temaslı biyometrik çip, dokunsal kabartma desenleri, entegre renkli portre, arka yüz 3-satırlı ICAO TD1 MRZ ve Yeşil/Sarı UV floresan korumalı adli referans kart kaydı.',
        N'/Uploads/References/9354/vis.jpg',
        N'/Uploads/References/9354/uv.jpg',
        N'/Uploads/References/9354/ir.jpg',
        N'/Uploads/References/9354/watermark.jpg',
        N'/Uploads/References/9354/microprint.jpg',
        GETDATE(),
        N'Naşit DAYAN',
        N'313258',
        N'ANTALYA GAZİPAŞA HAVA LİMANI',
        N'GateOnly'
    );
    SET IDENTITY_INSERT ReferenceDocuments OFF;
    PRINT N'ReferenceDocuments: 9354 nolu Belçika belgesi başarıyla eklendi.';
END
ELSE
BEGIN
    UPDATE ReferenceDocuments SET
        Country = N'Belçika',
        DocumentType = N'Kimlik Kartı (Almanca)',
        Description = N'Belçika Biyometrik Kimlik Kartı (Model 2021 - Birinci Dil Almanca) [EdisonTD: 504.IDC.025.S.0 - No: 9354]. ID-1 polikarbonat gövde, temassız/temaslı biyometrik çip, dokunsal kabartma desenleri, entegre renkli portre, arka yüz 3-satırlı ICAO TD1 MRZ ve Yeşil/Sarı UV floresan korumalı adli referans kart kaydı.',
        VisibleImagePath = N'/Uploads/References/9354/vis.jpg',
        UvImagePath = N'/Uploads/References/9354/uv.jpg',
        IrImagePath = N'/Uploads/References/9354/ir.jpg',
        WatermarkImagePath = N'/Uploads/References/9354/watermark.jpg',
        MicroPrintImagePath = N'/Uploads/References/9354/microprint.jpg',
        SharingScope = N'GateOnly'
    WHERE Id = 9354;
    PRINT N'ReferenceDocuments: 9354 nolu Belçika belgesi güncellendi.';
END

-- 2. Adli İnceleme Bölgelerini (DocumentRegions) Yenile
DELETE FROM DocumentRegions WHERE ReferenceDocumentId = 9354;

INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9354, 0, N'Biyometrik Renkli Portre ve OVD Güvenlik Elemanı', 100, 250, 550, 750);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9354, 1, N'Kimlik Kartı / Belge Numarası', 1300, 150, 650, 150);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9354, 2, N'Doğum Tarihi (Date of Birth)', 750, 550, 500, 90);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9354, 3, N'Son Geçerlilik Tarihi (Date of Expiry)', 750, 880, 500, 90);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9354, 5, N'ICAO 9303 TD1 3-Satırlı MRZ Alanı (Arka Yüz)', 80, 1000, 1940, 280);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9354, 7, N'Biyometrik Çip ve Optik Değişken Eleman (OVD)', 1350, 450, 600, 450);

PRINT N'DocumentRegions: 9354 için 6 adet adli güvenlik bölgesi tanımlandı.';
PRINT N'Tamamlandı.';


-- ==========================================

-- =========================================================================================
-- EdisonTD #9343 - Belçika Kimlik Kartı (Fransızca) (024 - Model 2021 (Fransızca)) Veritabanı Kayıt Betiği
-- Veritabanı: PasaportDB (veya CEZA)
-- Oluşturulma Tarihi: 2026-11-09T22:28:57.039Z
-- =========================================================================================

SET NOCOUNT ON;

-- 1. Referans Belge Kaydını Ekle / Güncelle
IF NOT EXISTS (SELECT 1 FROM ReferenceDocuments WHERE Id = 9343)
BEGIN
    SET IDENTITY_INSERT ReferenceDocuments ON;
    INSERT INTO ReferenceDocuments (
        Id, Country, DocumentType, Description,
        VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath,
        CreatedAt, CreatedBy, CreatedBySicil, CreatedGate, SharingScope
    )
    VALUES (
        9343,
        N'Belçika',
        N'Kimlik Kartı (Fransızca)',
        N'Belçika Biyometrik Kimlik Kartı (Model 2021 - Birinci Dil Fransızca) [EdisonTD: 504.IDC.024.S.0 - No: 9343]. ID-1 polikarbonat gövde, Carte d''Identité ibaresi, akıllı çip, OVD difraktif eleman, dokunsal kabartma, 3-satırlı TD1 MRZ ve Yeşil/Sarı UV floresan korumalı adli referans kart kaydı.',
        N'/Uploads/References/9343/vis.jpg',
        N'/Uploads/References/9343/uv.jpg',
        N'/Uploads/References/9343/ir.jpg',
        N'/Uploads/References/9343/watermark.jpg',
        N'/Uploads/References/9343/microprint.jpg',
        GETDATE(),
        N'Naşit DAYAN',
        N'313258',
        N'ANTALYA GAZİPAŞA HAVA LİMANI',
        N'GateOnly'
    );
    SET IDENTITY_INSERT ReferenceDocuments OFF;
    PRINT N'ReferenceDocuments: 9343 nolu Belçika belgesi başarıyla eklendi.';
END
ELSE
BEGIN
    UPDATE ReferenceDocuments SET
        Country = N'Belçika',
        DocumentType = N'Kimlik Kartı (Fransızca)',
        Description = N'Belçika Biyometrik Kimlik Kartı (Model 2021 - Birinci Dil Fransızca) [EdisonTD: 504.IDC.024.S.0 - No: 9343]. ID-1 polikarbonat gövde, Carte d''Identité ibaresi, akıllı çip, OVD difraktif eleman, dokunsal kabartma, 3-satırlı TD1 MRZ ve Yeşil/Sarı UV floresan korumalı adli referans kart kaydı.',
        VisibleImagePath = N'/Uploads/References/9343/vis.jpg',
        UvImagePath = N'/Uploads/References/9343/uv.jpg',
        IrImagePath = N'/Uploads/References/9343/ir.jpg',
        WatermarkImagePath = N'/Uploads/References/9343/watermark.jpg',
        MicroPrintImagePath = N'/Uploads/References/9343/microprint.jpg',
        SharingScope = N'GateOnly'
    WHERE Id = 9343;
    PRINT N'ReferenceDocuments: 9343 nolu Belçika belgesi güncellendi.';
END

-- 2. Adli İnceleme Bölgelerini (DocumentRegions) Yenile
DELETE FROM DocumentRegions WHERE ReferenceDocumentId = 9343;

INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9343, 0, N'Biyometrik Renkli Portre ve OVD Güvenlik Elemanı', 100, 250, 550, 750);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9343, 1, N'Kimlik Kartı / Belge Numarası', 1300, 150, 650, 150);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9343, 2, N'Doğum Tarihi (Date of Birth)', 750, 550, 500, 90);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9343, 3, N'Son Geçerlilik Tarihi (Date of Expiry)', 750, 880, 500, 90);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9343, 5, N'ICAO 9303 TD1 3-Satırlı MRZ Alanı (Arka Yüz)', 80, 1000, 1940, 280);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9343, 7, N'Biyometrik Çip ve Optik Değişken Eleman (OVD)', 1350, 450, 600, 450);

PRINT N'DocumentRegions: 9343 için 6 adet adli güvenlik bölgesi tanımlandı.';
PRINT N'Tamamlandı.';


-- ==========================================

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


-- ==========================================

-- =========================================================================================
-- EdisonTD #9335 - Belçika Diplomatik Pasaport (009 - Model 2022) Veritabanı Kayıt Betiği
-- Veritabanı: PasaportDB (veya CEZA)
-- Oluşturulma Tarihi: 2026-11-09T22:29:02.739Z
-- =========================================================================================

SET NOCOUNT ON;

-- 1. Referans Belge Kaydını Ekle / Güncelle
IF NOT EXISTS (SELECT 1 FROM ReferenceDocuments WHERE Id = 9335)
BEGIN
    SET IDENTITY_INSERT ReferenceDocuments ON;
    INSERT INTO ReferenceDocuments (
        Id, Country, DocumentType, Description,
        VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath,
        CreatedAt, CreatedBy, CreatedBySicil, CreatedGate, SharingScope
    )
    VALUES (
        9335,
        N'Belçika',
        N'Diplomatik Pasaport',
        N'Belçika Diplomatik Biyometrik Pasaportu (Model 2022) [EdisonTD: 504.DIP.009.S.0 - No: 9335]. Koyu mavi sentetik kapak, altın varak diplomatik baskı, menteşeli polikarbonat biyoveri sayfası, OVD optik eleman, çizgi roman kültürel motifleri, vize emniyet filigranı ve UV floresan korumalı adli referans belge kaydı.',
        N'/Uploads/References/9335/vis.jpg',
        N'/Uploads/References/9335/uv.jpg',
        N'/Uploads/References/9335/ir.jpg',
        N'/Uploads/References/9335/watermark.jpg',
        N'/Uploads/References/9335/microprint.jpg',
        GETDATE(),
        N'Naşit DAYAN',
        N'313258',
        N'ANTALYA GAZİPAŞA HAVA LİMANI',
        N'GateOnly'
    );
    SET IDENTITY_INSERT ReferenceDocuments OFF;
    PRINT N'ReferenceDocuments: 9335 nolu Belçika belgesi başarıyla eklendi.';
END
ELSE
BEGIN
    UPDATE ReferenceDocuments SET
        Country = N'Belçika',
        DocumentType = N'Diplomatik Pasaport',
        Description = N'Belçika Diplomatik Biyometrik Pasaportu (Model 2022) [EdisonTD: 504.DIP.009.S.0 - No: 9335]. Koyu mavi sentetik kapak, altın varak diplomatik baskı, menteşeli polikarbonat biyoveri sayfası, OVD optik eleman, çizgi roman kültürel motifleri, vize emniyet filigranı ve UV floresan korumalı adli referans belge kaydı.',
        VisibleImagePath = N'/Uploads/References/9335/vis.jpg',
        UvImagePath = N'/Uploads/References/9335/uv.jpg',
        IrImagePath = N'/Uploads/References/9335/ir.jpg',
        WatermarkImagePath = N'/Uploads/References/9335/watermark.jpg',
        MicroPrintImagePath = N'/Uploads/References/9335/microprint.jpg',
        SharingScope = N'GateOnly'
    WHERE Id = 9335;
    PRINT N'ReferenceDocuments: 9335 nolu Belçika belgesi güncellendi.';
END

-- 2. Adli İnceleme Bölgelerini (DocumentRegions) Yenile
DELETE FROM DocumentRegions WHERE ReferenceDocumentId = 9335;

INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9335, 0, N'Biyometrik Portre ve OVD Güvenlik Elemanı', 120, 350, 520, 710);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9335, 1, N'Pasaport Numarası (Sağ Üst Bölge)', 1350, 120, 580, 120);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9335, 2, N'Doğum Tarihi (Date of Birth)', 700, 620, 500, 80);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9335, 3, N'Son Geçerlilik Tarihi (Date of Expiry)', 700, 960, 500, 80);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9335, 4, N'Cilt Dikiş İpliği ve Polikarbonat Menteşe (Hinge)', 10, 20, 80, 1400);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9335, 5, N'ICAO 9303 TD3 2-Satırlı Makine Okunabilir Alan (MRZ Bandı)', 60, 1150, 1960, 260);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9335, 7, N'Vize Sayfaları Emniyet Filigranı', 700, 250, 700, 600);

PRINT N'DocumentRegions: 9335 için 7 adet adli güvenlik bölgesi tanımlandı.';
PRINT N'Tamamlandı.';


-- ==========================================

-- =========================================================================================
-- EdisonTD #9347 - Belçika Mülteci Seyahat Belgesi (008 - Model 2022) Veritabanı Kayıt Betiği
-- Veritabanı: PasaportDB (veya CEZA)
-- Oluşturulma Tarihi: 2026-11-09T22:29:05.659Z
-- =========================================================================================

SET NOCOUNT ON;

-- 1. Referans Belge Kaydını Ekle / Güncelle
IF NOT EXISTS (SELECT 1 FROM ReferenceDocuments WHERE Id = 9347)
BEGIN
    SET IDENTITY_INSERT ReferenceDocuments ON;
    INSERT INTO ReferenceDocuments (
        Id, Country, DocumentType, Description,
        VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath,
        CreatedAt, CreatedBy, CreatedBySicil, CreatedGate, SharingScope
    )
    VALUES (
        9347,
        N'Belçika',
        N'Mülteci Seyahat Belgesi',
        N'Belçika Mülteci Seyahat Belgesi (Cenevre Sözleşmesi - Model 2022) [EdisonTD: 504.RFP.008.S.0 - No: 9347]. Mavi sentetik kapak, sol üst köşede Cenevre Sözleşmesi çift diyagonal şerit, menteşeli polikarbonat biyoveri sayfası, OVD elemanı, vize filigranı ve UV floresan korumalı adli referans belge kaydı.',
        N'/Uploads/References/9347/vis.jpg',
        N'/Uploads/References/9347/uv.jpg',
        N'/Uploads/References/9347/ir.jpg',
        N'/Uploads/References/9347/watermark.jpg',
        N'/Uploads/References/9347/microprint.jpg',
        GETDATE(),
        N'Naşit DAYAN',
        N'313258',
        N'ANTALYA GAZİPAŞA HAVA LİMANI',
        N'GateOnly'
    );
    SET IDENTITY_INSERT ReferenceDocuments OFF;
    PRINT N'ReferenceDocuments: 9347 nolu Belçika belgesi başarıyla eklendi.';
END
ELSE
BEGIN
    UPDATE ReferenceDocuments SET
        Country = N'Belçika',
        DocumentType = N'Mülteci Seyahat Belgesi',
        Description = N'Belçika Mülteci Seyahat Belgesi (Cenevre Sözleşmesi - Model 2022) [EdisonTD: 504.RFP.008.S.0 - No: 9347]. Mavi sentetik kapak, sol üst köşede Cenevre Sözleşmesi çift diyagonal şerit, menteşeli polikarbonat biyoveri sayfası, OVD elemanı, vize filigranı ve UV floresan korumalı adli referans belge kaydı.',
        VisibleImagePath = N'/Uploads/References/9347/vis.jpg',
        UvImagePath = N'/Uploads/References/9347/uv.jpg',
        IrImagePath = N'/Uploads/References/9347/ir.jpg',
        WatermarkImagePath = N'/Uploads/References/9347/watermark.jpg',
        MicroPrintImagePath = N'/Uploads/References/9347/microprint.jpg',
        SharingScope = N'GateOnly'
    WHERE Id = 9347;
    PRINT N'ReferenceDocuments: 9347 nolu Belçika belgesi güncellendi.';
END

-- 2. Adli İnceleme Bölgelerini (DocumentRegions) Yenile
DELETE FROM DocumentRegions WHERE ReferenceDocumentId = 9347;

INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9347, 0, N'Biyometrik Portre ve OVD Güvenlik Elemanı', 120, 350, 520, 710);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9347, 1, N'Pasaport Numarası (Sağ Üst Bölge)', 1350, 120, 580, 120);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9347, 2, N'Doğum Tarihi (Date of Birth)', 700, 620, 500, 80);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9347, 3, N'Son Geçerlilik Tarihi (Date of Expiry)', 700, 960, 500, 80);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9347, 4, N'Cilt Dikiş İpliği ve Polikarbonat Menteşe (Hinge)', 10, 20, 80, 1400);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9347, 5, N'ICAO 9303 TD3 2-Satırlı Makine Okunabilir Alan (MRZ Bandı)', 60, 1150, 1960, 260);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9347, 7, N'Vize Sayfaları Emniyet Filigranı', 700, 250, 700, 600);

PRINT N'DocumentRegions: 9347 için 7 adet adli güvenlik bölgesi tanımlandı.';
PRINT N'Tamamlandı.';


-- ==========================================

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


-- ==========================================

-- =========================================================================================
-- EdisonTD #9352 - Belçika Geçici / Acil Pasaport (007 - Model 2022) Veritabanı Kayıt Betiği
-- Veritabanı: PasaportDB (veya CEZA)
-- Oluşturulma Tarihi: 2026-11-09T22:29:11.320Z
-- =========================================================================================

SET NOCOUNT ON;

-- 1. Referans Belge Kaydını Ekle / Güncelle
IF NOT EXISTS (SELECT 1 FROM ReferenceDocuments WHERE Id = 9352)
BEGIN
    SET IDENTITY_INSERT ReferenceDocuments ON;
    INSERT INTO ReferenceDocuments (
        Id, Country, DocumentType, Description,
        VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath,
        CreatedAt, CreatedBy, CreatedBySicil, CreatedGate, SharingScope
    )
    VALUES (
        9352,
        N'Belçika',
        N'Geçici / Acil Pasaport',
        N'Belçika Geçici / Acil Pasaportu (Emergency Passport - Model 2022) [EdisonTD: 504.EMP.007.S.0 - No: 9352]. Koyu kırmızı sentetik kapak, Passeport Provisoire ibaresi, yapışkanlı laminat korumalı kağıt biyoveri sayfası, emniyet filigranı ve UV floresan korumalı adli referans acil pasaport kaydı.',
        N'/Uploads/References/9352/vis.jpg',
        N'/Uploads/References/9352/uv.jpg',
        N'/Uploads/References/9352/ir.jpg',
        N'/Uploads/References/9352/watermark.jpg',
        N'/Uploads/References/9352/microprint.jpg',
        GETDATE(),
        N'Naşit DAYAN',
        N'313258',
        N'ANTALYA GAZİPAŞA HAVA LİMANI',
        N'GateOnly'
    );
    SET IDENTITY_INSERT ReferenceDocuments OFF;
    PRINT N'ReferenceDocuments: 9352 nolu Belçika belgesi başarıyla eklendi.';
END
ELSE
BEGIN
    UPDATE ReferenceDocuments SET
        Country = N'Belçika',
        DocumentType = N'Geçici / Acil Pasaport',
        Description = N'Belçika Geçici / Acil Pasaportu (Emergency Passport - Model 2022) [EdisonTD: 504.EMP.007.S.0 - No: 9352]. Koyu kırmızı sentetik kapak, Passeport Provisoire ibaresi, yapışkanlı laminat korumalı kağıt biyoveri sayfası, emniyet filigranı ve UV floresan korumalı adli referans acil pasaport kaydı.',
        VisibleImagePath = N'/Uploads/References/9352/vis.jpg',
        UvImagePath = N'/Uploads/References/9352/uv.jpg',
        IrImagePath = N'/Uploads/References/9352/ir.jpg',
        WatermarkImagePath = N'/Uploads/References/9352/watermark.jpg',
        MicroPrintImagePath = N'/Uploads/References/9352/microprint.jpg',
        SharingScope = N'GateOnly'
    WHERE Id = 9352;
    PRINT N'ReferenceDocuments: 9352 nolu Belçika belgesi güncellendi.';
END

-- 2. Adli İnceleme Bölgelerini (DocumentRegions) Yenile
DELETE FROM DocumentRegions WHERE ReferenceDocumentId = 9352;

INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9352, 0, N'Biyometrik Portre ve OVD Güvenlik Elemanı', 120, 350, 520, 710);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9352, 1, N'Pasaport Numarası (Sağ Üst Bölge)', 1350, 120, 580, 120);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9352, 2, N'Doğum Tarihi (Date of Birth)', 700, 620, 500, 80);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9352, 3, N'Son Geçerlilik Tarihi (Date of Expiry)', 700, 960, 500, 80);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9352, 4, N'Cilt Dikiş İpliği ve Polikarbonat Menteşe (Hinge)', 10, 20, 80, 1400);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9352, 5, N'ICAO 9303 TD3 2-Satırlı Makine Okunabilir Alan (MRZ Bandı)', 60, 1150, 1960, 260);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (9352, 7, N'Vize Sayfaları Emniyet Filigranı', 700, 250, 700, 600);

PRINT N'DocumentRegions: 9352 için 7 adet adli güvenlik bölgesi tanımlandı.';
PRINT N'Tamamlandı.';


-- ==========================================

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


-- ==========================================

-- =========================================================================================
-- EdisonTD #8881 - Belçika Avrupa Birliği Vize Etiketi (002 - EU-visa model BNL (Sticker)) Veritabanı Kayıt Betiği
-- Veritabanı: PasaportDB (veya CEZA)
-- Oluşturulma Tarihi: 2026-11-09T22:29:17.582Z
-- =========================================================================================

SET NOCOUNT ON;

-- 1. Referans Belge Kaydını Ekle / Güncelle
IF NOT EXISTS (SELECT 1 FROM ReferenceDocuments WHERE Id = 8881)
BEGIN
    SET IDENTITY_INSERT ReferenceDocuments ON;
    INSERT INTO ReferenceDocuments (
        Id, Country, DocumentType, Description,
        VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath,
        CreatedAt, CreatedBy, CreatedBySicil, CreatedGate, SharingScope
    )
    VALUES (
        8881,
        N'Belçika',
        N'Avrupa Birliği Vize Etiketi',
        N'Belçika Ortak Avrupa Birliği Vize Etiketi (EU-Visa Model BNL) [EdisonTD: 504.VSA.002.S.0 - No: 8881]. Çok renkli güvenlik kağıdı, optik değişken kinegram, mikroyazı ("EU" ve "B"), gizli görüntü (latent image), görünmez UV güvenlik lifleri ve ICAO 9303 vize MRZ bandı içeren adli referans vize kaydı.',
        N'/Uploads/References/8881/vis.jpg',
        N'/Uploads/References/8881/uv.jpg',
        N'/Uploads/References/8881/ir.jpg',
        N'/Uploads/References/8881/watermark.jpg',
        N'/Uploads/References/8881/microprint.jpg',
        GETDATE(),
        N'Naşit DAYAN',
        N'313258',
        N'ANTALYA GAZİPAŞA HAVA LİMANI',
        N'GateOnly'
    );
    SET IDENTITY_INSERT ReferenceDocuments OFF;
    PRINT N'ReferenceDocuments: 8881 nolu Belçika belgesi başarıyla eklendi.';
END
ELSE
BEGIN
    UPDATE ReferenceDocuments SET
        Country = N'Belçika',
        DocumentType = N'Avrupa Birliği Vize Etiketi',
        Description = N'Belçika Ortak Avrupa Birliği Vize Etiketi (EU-Visa Model BNL) [EdisonTD: 504.VSA.002.S.0 - No: 8881]. Çok renkli güvenlik kağıdı, optik değişken kinegram, mikroyazı ("EU" ve "B"), gizli görüntü (latent image), görünmez UV güvenlik lifleri ve ICAO 9303 vize MRZ bandı içeren adli referans vize kaydı.',
        VisibleImagePath = N'/Uploads/References/8881/vis.jpg',
        UvImagePath = N'/Uploads/References/8881/uv.jpg',
        IrImagePath = N'/Uploads/References/8881/ir.jpg',
        WatermarkImagePath = N'/Uploads/References/8881/watermark.jpg',
        MicroPrintImagePath = N'/Uploads/References/8881/microprint.jpg',
        SharingScope = N'GateOnly'
    WHERE Id = 8881;
    PRINT N'ReferenceDocuments: 8881 nolu Belçika belgesi güncellendi.';
END

-- 2. Adli İnceleme Bölgelerini (DocumentRegions) Yenile
DELETE FROM DocumentRegions WHERE ReferenceDocumentId = 8881;

INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (8881, 1, N'Vize Numarası (Sağ Üst Bölge)', 1350, 120, 600, 120);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (8881, 2, N'Hamili Bilgileri Alanı (Ad, Soyad, Pasaport No)', 250, 480, 900, 120);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (8881, 3, N'Vize Geçerlilik Bitiş Tarihi', 900, 300, 550, 120);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (8881, 5, N'ICAO 9303 Formatlı 2 Satırlı Vize MRZ Alanı', 80, 1200, 1940, 260);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (8881, 7, N'Optik Değişken Kinegram Güvenlik Cihazı', 1450, 350, 550, 750);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (8881, 7, N'Floresan Güvenlik Lifleri (Mavi/Kırmızı/Yeşil)', 200, 200, 1500, 900);

PRINT N'DocumentRegions: 8881 için 6 adet adli güvenlik bölgesi tanımlandı.';
PRINT N'Tamamlandı.';


-- ==========================================

-- =========================================================================================
-- EdisonTD #7285 - Belçika Özel Yabancı Kimlik Kartı (003 - Special ID card) Veritabanı Kayıt Betiği
-- Veritabanı: PasaportDB (veya CEZA)
-- Oluşturulma Tarihi: 2026-11-09T22:29:20.415Z
-- =========================================================================================

SET NOCOUNT ON;

-- 1. Referans Belge Kaydını Ekle / Güncelle
IF NOT EXISTS (SELECT 1 FROM ReferenceDocuments WHERE Id = 7285)
BEGIN
    SET IDENTITY_INSERT ReferenceDocuments ON;
    INSERT INTO ReferenceDocuments (
        Id, Country, DocumentType, Description,
        VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath,
        CreatedAt, CreatedBy, CreatedBySicil, CreatedGate, SharingScope
    )
    VALUES (
        7285,
        N'Belçika',
        N'Özel Yabancı Kimlik Kartı',
        N'Belçika Özel Yabancı Kimlik Kartı (Special ID Card - Model 003) [EdisonTD: 504.AIC.003.S.0 - No: 7285]. Sentetik gövde, optik değişken elemanlar, siyah-beyaz entegre portre, arka yüz TD1 MRZ ve Kırmızı ile Beyaz/Mavi çift renkli UV floresan korumalı adli referans yabancı kimlik kartı kaydı.',
        N'/Uploads/References/7285/vis.jpg',
        N'/Uploads/References/7285/uv.jpg',
        N'/Uploads/References/7285/ir.jpg',
        N'/Uploads/References/7285/watermark.jpg',
        N'/Uploads/References/7285/microprint.jpg',
        GETDATE(),
        N'Naşit DAYAN',
        N'313258',
        N'ANTALYA GAZİPAŞA HAVA LİMANI',
        N'GateOnly'
    );
    SET IDENTITY_INSERT ReferenceDocuments OFF;
    PRINT N'ReferenceDocuments: 7285 nolu Belçika belgesi başarıyla eklendi.';
END
ELSE
BEGIN
    UPDATE ReferenceDocuments SET
        Country = N'Belçika',
        DocumentType = N'Özel Yabancı Kimlik Kartı',
        Description = N'Belçika Özel Yabancı Kimlik Kartı (Special ID Card - Model 003) [EdisonTD: 504.AIC.003.S.0 - No: 7285]. Sentetik gövde, optik değişken elemanlar, siyah-beyaz entegre portre, arka yüz TD1 MRZ ve Kırmızı ile Beyaz/Mavi çift renkli UV floresan korumalı adli referans yabancı kimlik kartı kaydı.',
        VisibleImagePath = N'/Uploads/References/7285/vis.jpg',
        UvImagePath = N'/Uploads/References/7285/uv.jpg',
        IrImagePath = N'/Uploads/References/7285/ir.jpg',
        WatermarkImagePath = N'/Uploads/References/7285/watermark.jpg',
        MicroPrintImagePath = N'/Uploads/References/7285/microprint.jpg',
        SharingScope = N'GateOnly'
    WHERE Id = 7285;
    PRINT N'ReferenceDocuments: 7285 nolu Belçika belgesi güncellendi.';
END

-- 2. Adli İnceleme Bölgelerini (DocumentRegions) Yenile
DELETE FROM DocumentRegions WHERE ReferenceDocumentId = 7285;

INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (7285, 0, N'Biyometrik Renkli Portre ve OVD Güvenlik Elemanı', 100, 250, 550, 750);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (7285, 1, N'Kimlik Kartı / Belge Numarası', 1300, 150, 650, 150);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (7285, 2, N'Doğum Tarihi (Date of Birth)', 750, 550, 500, 90);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (7285, 3, N'Son Geçerlilik Tarihi (Date of Expiry)', 750, 880, 500, 90);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (7285, 5, N'ICAO 9303 TD1 3-Satırlı MRZ Alanı (Arka Yüz)', 80, 1000, 1940, 280);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (7285, 7, N'Biyometrik Çip ve Optik Değişken Eleman (OVD)', 1350, 450, 600, 450);

PRINT N'DocumentRegions: 7285 için 6 adet adli güvenlik bölgesi tanımlandı.';
PRINT N'Tamamlandı.';


-- ==========================================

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


-- ==========================================

-- =========================================================================================
-- EdisonTD #8915 - Belçika Seyahat Belgesi (Model 2019) (006 - Model 2019 (Fransızca, Gri Kapak)) Veritabanı Kayıt Betiği
-- Veritabanı: PasaportDB (veya CEZA)
-- Oluşturulma Tarihi: 2026-11-09T22:29:28.176Z
-- =========================================================================================

SET NOCOUNT ON;

-- 1. Referans Belge Kaydını Ekle / Güncelle
IF NOT EXISTS (SELECT 1 FROM ReferenceDocuments WHERE Id = 8915)
BEGIN
    SET IDENTITY_INSERT ReferenceDocuments ON;
    INSERT INTO ReferenceDocuments (
        Id, Country, DocumentType, Description,
        VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath,
        CreatedAt, CreatedBy, CreatedBySicil, CreatedGate, SharingScope
    )
    VALUES (
        8915,
        N'Belçika',
        N'Seyahat Belgesi (Model 2019)',
        N'Belçika Seyahat Belgesi (Model 2019 - Fransızca, Gri Kapak, 32 Sayfa) [EdisonTD: 504.TRD.006.S.0 - No: 8915]. Koyu gri sentetik kapak, 32 sayfalık seyahat kitapçığı, menteşeli polikarbonat biyoveri sayfası, OVD elemanı, vize filigranı, floresan güvenlik lifleri ve UV korumalı adli referans belge kaydı.',
        N'/Uploads/References/8915/vis.jpg',
        N'/Uploads/References/8915/uv.jpg',
        N'/Uploads/References/8915/ir.jpg',
        N'/Uploads/References/8915/watermark.jpg',
        N'/Uploads/References/8915/microprint.jpg',
        GETDATE(),
        N'Naşit DAYAN',
        N'313258',
        N'ANTALYA GAZİPAŞA HAVA LİMANI',
        N'GateOnly'
    );
    SET IDENTITY_INSERT ReferenceDocuments OFF;
    PRINT N'ReferenceDocuments: 8915 nolu Belçika belgesi başarıyla eklendi.';
END
ELSE
BEGIN
    UPDATE ReferenceDocuments SET
        Country = N'Belçika',
        DocumentType = N'Seyahat Belgesi (Model 2019)',
        Description = N'Belçika Seyahat Belgesi (Model 2019 - Fransızca, Gri Kapak, 32 Sayfa) [EdisonTD: 504.TRD.006.S.0 - No: 8915]. Koyu gri sentetik kapak, 32 sayfalık seyahat kitapçığı, menteşeli polikarbonat biyoveri sayfası, OVD elemanı, vize filigranı, floresan güvenlik lifleri ve UV korumalı adli referans belge kaydı.',
        VisibleImagePath = N'/Uploads/References/8915/vis.jpg',
        UvImagePath = N'/Uploads/References/8915/uv.jpg',
        IrImagePath = N'/Uploads/References/8915/ir.jpg',
        WatermarkImagePath = N'/Uploads/References/8915/watermark.jpg',
        MicroPrintImagePath = N'/Uploads/References/8915/microprint.jpg',
        SharingScope = N'GateOnly'
    WHERE Id = 8915;
    PRINT N'ReferenceDocuments: 8915 nolu Belçika belgesi güncellendi.';
END

-- 2. Adli İnceleme Bölgelerini (DocumentRegions) Yenile
DELETE FROM DocumentRegions WHERE ReferenceDocumentId = 8915;

INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (8915, 0, N'Biyometrik Portre ve OVD Güvenlik Elemanı', 120, 350, 520, 710);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (8915, 1, N'Pasaport Numarası (Sağ Üst Bölge)', 1350, 120, 580, 120);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (8915, 2, N'Doğum Tarihi (Date of Birth)', 700, 620, 500, 80);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (8915, 3, N'Son Geçerlilik Tarihi (Date of Expiry)', 700, 960, 500, 80);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (8915, 4, N'Cilt Dikiş İpliği ve Polikarbonat Menteşe (Hinge)', 10, 20, 80, 1400);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (8915, 5, N'ICAO 9303 TD3 2-Satırlı Makine Okunabilir Alan (MRZ Bandı)', 60, 1150, 1960, 260);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (8915, 7, N'Vize Sayfaları Emniyet Filigranı', 700, 250, 700, 600);

PRINT N'DocumentRegions: 8915 için 7 adet adli güvenlik bölgesi tanımlandı.';
PRINT N'Tamamlandı.';


-- ==========================================

-- =========================================================================================
-- EdisonTD #8399 - Belçika Seyahat Belgesi (Model 2017) (003 - Model 2017 (Fransızca, Gri Kapak)) Veritabanı Kayıt Betiği
-- Veritabanı: PasaportDB (veya CEZA)
-- Oluşturulma Tarihi: 2026-11-09T22:29:31.223Z
-- =========================================================================================

SET NOCOUNT ON;

-- 1. Referans Belge Kaydını Ekle / Güncelle
IF NOT EXISTS (SELECT 1 FROM ReferenceDocuments WHERE Id = 8399)
BEGIN
    SET IDENTITY_INSERT ReferenceDocuments ON;
    INSERT INTO ReferenceDocuments (
        Id, Country, DocumentType, Description,
        VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath,
        CreatedAt, CreatedBy, CreatedBySicil, CreatedGate, SharingScope
    )
    VALUES (
        8399,
        N'Belçika',
        N'Seyahat Belgesi (Model 2017)',
        N'Belçika Seyahat Belgesi (Model 2017 - Fransızca, Gri Kapak, 32 Sayfa) [EdisonTD: 504.TRD.003.S.0 - No: 8399]. Koyu gri sentetik kapak, 32 sayfa, menteşeli polikarbonat biyoveri sayfası, sayfa 1-32 kağıt filigranı, UV floresan güvenlik lifleri ve ICAO TD3 MRZ bandı içeren adli referans belge kaydı.',
        N'/Uploads/References/8399/vis.jpg',
        N'/Uploads/References/8399/uv.jpg',
        N'/Uploads/References/8399/ir.jpg',
        N'/Uploads/References/8399/watermark.jpg',
        N'/Uploads/References/8399/microprint.jpg',
        GETDATE(),
        N'Naşit DAYAN',
        N'313258',
        N'ANTALYA GAZİPAŞA HAVA LİMANI',
        N'GateOnly'
    );
    SET IDENTITY_INSERT ReferenceDocuments OFF;
    PRINT N'ReferenceDocuments: 8399 nolu Belçika belgesi başarıyla eklendi.';
END
ELSE
BEGIN
    UPDATE ReferenceDocuments SET
        Country = N'Belçika',
        DocumentType = N'Seyahat Belgesi (Model 2017)',
        Description = N'Belçika Seyahat Belgesi (Model 2017 - Fransızca, Gri Kapak, 32 Sayfa) [EdisonTD: 504.TRD.003.S.0 - No: 8399]. Koyu gri sentetik kapak, 32 sayfa, menteşeli polikarbonat biyoveri sayfası, sayfa 1-32 kağıt filigranı, UV floresan güvenlik lifleri ve ICAO TD3 MRZ bandı içeren adli referans belge kaydı.',
        VisibleImagePath = N'/Uploads/References/8399/vis.jpg',
        UvImagePath = N'/Uploads/References/8399/uv.jpg',
        IrImagePath = N'/Uploads/References/8399/ir.jpg',
        WatermarkImagePath = N'/Uploads/References/8399/watermark.jpg',
        MicroPrintImagePath = N'/Uploads/References/8399/microprint.jpg',
        SharingScope = N'GateOnly'
    WHERE Id = 8399;
    PRINT N'ReferenceDocuments: 8399 nolu Belçika belgesi güncellendi.';
END

-- 2. Adli İnceleme Bölgelerini (DocumentRegions) Yenile
DELETE FROM DocumentRegions WHERE ReferenceDocumentId = 8399;

INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (8399, 0, N'Biyometrik Portre ve OVD Güvenlik Elemanı', 120, 350, 520, 710);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (8399, 1, N'Pasaport Numarası (Sağ Üst Bölge)', 1350, 120, 580, 120);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (8399, 2, N'Doğum Tarihi (Date of Birth)', 700, 620, 500, 80);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (8399, 3, N'Son Geçerlilik Tarihi (Date of Expiry)', 700, 960, 500, 80);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (8399, 4, N'Cilt Dikiş İpliği ve Polikarbonat Menteşe (Hinge)', 10, 20, 80, 1400);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (8399, 5, N'ICAO 9303 TD3 2-Satırlı Makine Okunabilir Alan (MRZ Bandı)', 60, 1150, 1960, 260);
INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES (8399, 7, N'Vize Sayfaları Emniyet Filigranı', 700, 250, 700, 600);

PRINT N'DocumentRegions: 8399 için 7 adet adli güvenlik bölgesi tanımlandı.';
PRINT N'Tamamlandı.';
