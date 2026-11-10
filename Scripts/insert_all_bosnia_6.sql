-- =========================================================================================
-- EdisonTD #7915 - Bosna-Hersek Pasaport (Model 2014 (010)) Veritabanı Kayıt Betiği
-- Sistem: Sahtecilik Adli Belge İnceleme Laboratuvarı
-- Oluşturulma Tarihi: 2026-11-10T10:18:16.864Z
-- =========================================================================================

SET NOCOUNT ON;

-- 1. Referans Belge Kaydını Ekle / Güncelle
IF NOT EXISTS (SELECT 1 FROM ReferenceDocuments WHERE Id = 7915)
BEGIN
    SET IDENTITY_INSERT ReferenceDocuments ON;
    INSERT INTO ReferenceDocuments (
        Id,
        Country,
        DocumentType,
        Description,
        VisibleImagePath,
        UvImagePath,
        IrImagePath,
        WatermarkImagePath,
        MicroPrintImagePath,
        CreatedBy,
        CreatedBySicil,
        CreatedGate,
        SharingScope,
        CreatedAt,
        UpdatedAt
    )
    VALUES (
        7915,
        N'Bosna-Hersek',
        N'Pasaport',
        N'Bosna-Hersek Ulusal Biyometrik Pasaportu (Model 2014 - e-Passport) [EdisonTD: 563.NAP.010.S.0 - No: 7915]. Koyu lacivert sentetik kapak, 34 sayfa, polikarbonat biyoveri sayfası, ICAO TD3 MRZ bandı, emniyet filigranı, mikroçip ve 365 nm UV altında floresan emisyon korumalı adli referans belge kaydı.',
        N'/Uploads/References/7915/vis.jpg',
        N'/Uploads/References/7915/uv.jpg',
        N'/Uploads/References/7915/ir.jpg',
        N'/Uploads/References/7915/watermark.jpg',
        N'/Uploads/References/7915/microprint.jpg',
        N'Naşit DAYAN',
        N'313258',
        N'ANTALYA GAZİPAŞA HAVA LİMANI',
        N'GateOnly',
        GETDATE(),
        GETDATE()
    );
    SET IDENTITY_INSERT ReferenceDocuments OFF;
    PRINT N'✓ [7915] Bosna-Hersek Pasaport Referans Belgesi Eklendi.';
END
ELSE
BEGIN
    UPDATE ReferenceDocuments
    SET Country = N'Bosna-Hersek',
        DocumentType = N'Pasaport',
        Description = N'Bosna-Hersek Ulusal Biyometrik Pasaportu (Model 2014 - e-Passport) [EdisonTD: 563.NAP.010.S.0 - No: 7915]. Koyu lacivert sentetik kapak, 34 sayfa, polikarbonat biyoveri sayfası, ICAO TD3 MRZ bandı, emniyet filigranı, mikroçip ve 365 nm UV altında floresan emisyon korumalı adli referans belge kaydı.',
        VisibleImagePath = N'/Uploads/References/7915/vis.jpg',
        UvImagePath = N'/Uploads/References/7915/uv.jpg',
        IrImagePath = N'/Uploads/References/7915/ir.jpg',
        WatermarkImagePath = N'/Uploads/References/7915/watermark.jpg',
        MicroPrintImagePath = N'/Uploads/References/7915/microprint.jpg',
        UpdatedAt = GETDATE()
    WHERE Id = 7915;
    PRINT N'✓ [7915] Bosna-Hersek Pasaport Referans Belgesi Güncellendi.';
END;

-- 2. Güvenlik Bölgelerini (DocumentRegions) Ekle
DELETE FROM DocumentRegions WHERE ReferenceDocumentId = 7915;

INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES
    (7915, 0, N'Biyometrik Portre ve OVD Güvenlik Elemanı', 120, 350, 520, 710),
    (7915, 1, N'Pasaport Numarası (Sağ Üst Bölge)', 1350, 120, 580, 120),
    (7915, 2, N'Doğum Tarihi (Date of Birth)', 700, 620, 500, 80),
    (7915, 3, N'Son Geçerlilik Tarihi (Date of Expiry)', 700, 960, 500, 80),
    (7915, 4, N'Cilt Dikiş İpliği ve Güvenlik Dikişi', 10, 20, 80, 1400),
    (7915, 5, N'ICAO 9303 TD3 2-Satırlı Makine Okunabilir Alan (MRZ Bandı)', 60, 1150, 1960, 260),
    (7915, 7, N'Vize Sayfaları Emniyet Filigranı ve UV Reaksiyonu', 700, 250, 700, 600);
PRINT N'✓ [7915] 7 Adet Adli Güvenlik Bölgesi Kaydedildi.';


-- ==========================================

-- =========================================================================================
-- EdisonTD #5437 - Bosna-Hersek Kimlik Kartı (Model 001 (ICAO Model)) Veritabanı Kayıt Betiği
-- Sistem: Sahtecilik Adli Belge İnceleme Laboratuvarı
-- Oluşturulma Tarihi: 2026-11-10T10:18:18.369Z
-- =========================================================================================

SET NOCOUNT ON;

-- 1. Referans Belge Kaydını Ekle / Güncelle
IF NOT EXISTS (SELECT 1 FROM ReferenceDocuments WHERE Id = 5437)
BEGIN
    SET IDENTITY_INSERT ReferenceDocuments ON;
    INSERT INTO ReferenceDocuments (
        Id,
        Country,
        DocumentType,
        Description,
        VisibleImagePath,
        UvImagePath,
        IrImagePath,
        WatermarkImagePath,
        MicroPrintImagePath,
        CreatedBy,
        CreatedBySicil,
        CreatedGate,
        SharingScope,
        CreatedAt,
        UpdatedAt
    )
    VALUES (
        5437,
        N'Bosna-Hersek',
        N'Kimlik Kartı',
        N'Bosna-Hersek Biyometrik Kimlik Kartı (ICAO Model Identity Card) [EdisonTD: 563.IDC.001.S.0 - No: 5437]. ID-1 polikarbonat format, gömülü temaslı çip, ön yüzde biyometrik lazer portre, arka yüzde 3 satırlı TD1 MRZ alanı, optik değişken güvenlik unsurları ve UV floresan reaksiyonlu adli referans kimlik kartı kaydı.',
        N'/Uploads/References/5437/vis.jpg',
        N'/Uploads/References/5437/uv.jpg',
        N'/Uploads/References/5437/ir.jpg',
        N'/Uploads/References/5437/watermark.jpg',
        N'/Uploads/References/5437/microprint.jpg',
        N'Naşit DAYAN',
        N'313258',
        N'ANTALYA GAZİPAŞA HAVA LİMANI',
        N'GateOnly',
        GETDATE(),
        GETDATE()
    );
    SET IDENTITY_INSERT ReferenceDocuments OFF;
    PRINT N'✓ [5437] Bosna-Hersek Kimlik Kartı Referans Belgesi Eklendi.';
END
ELSE
BEGIN
    UPDATE ReferenceDocuments
    SET Country = N'Bosna-Hersek',
        DocumentType = N'Kimlik Kartı',
        Description = N'Bosna-Hersek Biyometrik Kimlik Kartı (ICAO Model Identity Card) [EdisonTD: 563.IDC.001.S.0 - No: 5437]. ID-1 polikarbonat format, gömülü temaslı çip, ön yüzde biyometrik lazer portre, arka yüzde 3 satırlı TD1 MRZ alanı, optik değişken güvenlik unsurları ve UV floresan reaksiyonlu adli referans kimlik kartı kaydı.',
        VisibleImagePath = N'/Uploads/References/5437/vis.jpg',
        UvImagePath = N'/Uploads/References/5437/uv.jpg',
        IrImagePath = N'/Uploads/References/5437/ir.jpg',
        WatermarkImagePath = N'/Uploads/References/5437/watermark.jpg',
        MicroPrintImagePath = N'/Uploads/References/5437/microprint.jpg',
        UpdatedAt = GETDATE()
    WHERE Id = 5437;
    PRINT N'✓ [5437] Bosna-Hersek Kimlik Kartı Referans Belgesi Güncellendi.';
END;

-- 2. Güvenlik Bölgelerini (DocumentRegions) Ekle
DELETE FROM DocumentRegions WHERE ReferenceDocumentId = 5437;

INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES
    (5437, 0, N'Biyometrik Renkli Portre Fotoğrafı', 50, 120, 280, 380),
    (5437, 1, N'Kimlik Kartı Seri Numarası', 650, 70, 330, 75),
    (5437, 2, N'Doğum Tarihi (Date of Birth)', 370, 270, 250, 45),
    (5437, 3, N'Son Geçerlilik Tarihi (Expiry Date)', 370, 435, 250, 45),
    (5437, 5, N'ICAO 9303 TD1 3-Satırlı MRZ Bandı (Arka Yüz)', 40, 490, 970, 140),
    (5437, 7, N'Elektronik Temaslı Çip ve Hologram Alanı', 675, 225, 300, 225);
PRINT N'✓ [5437] 6 Adet Adli Güvenlik Bölgesi Kaydedildi.';


-- ==========================================

-- =========================================================================================
-- EdisonTD #6396 - Bosna-Hersek Diplomatik Pasaport (Model 005 (Electronic Passport)) Veritabanı Kayıt Betiği
-- Sistem: Sahtecilik Adli Belge İnceleme Laboratuvarı
-- Oluşturulma Tarihi: 2026-11-10T10:18:20.056Z
-- =========================================================================================

SET NOCOUNT ON;

-- 1. Referans Belge Kaydını Ekle / Güncelle
IF NOT EXISTS (SELECT 1 FROM ReferenceDocuments WHERE Id = 6396)
BEGIN
    SET IDENTITY_INSERT ReferenceDocuments ON;
    INSERT INTO ReferenceDocuments (
        Id,
        Country,
        DocumentType,
        Description,
        VisibleImagePath,
        UvImagePath,
        IrImagePath,
        WatermarkImagePath,
        MicroPrintImagePath,
        CreatedBy,
        CreatedBySicil,
        CreatedGate,
        SharingScope,
        CreatedAt,
        UpdatedAt
    )
    VALUES (
        6396,
        N'Bosna-Hersek',
        N'Diplomatik Pasaport',
        N'Bosna-Hersek Diplomatik Pasaportu (Electronic Diplomatic Passport Model 005) [EdisonTD: 563.DIP.005.S.0 - No: 6396]. Koyu lacivert kapak üzeri altın yaldız diplomatik mühür, dikişli polikarbonat biyoveri sayfası, TD3 MRZ bandı, diplomatik vize filigranı ve çok renkli UV floresan korumalı adli referans belge kaydı.',
        N'/Uploads/References/6396/vis.jpg',
        N'/Uploads/References/6396/uv.jpg',
        N'/Uploads/References/6396/ir.jpg',
        N'/Uploads/References/6396/watermark.jpg',
        N'/Uploads/References/6396/microprint.jpg',
        N'Naşit DAYAN',
        N'313258',
        N'ANTALYA GAZİPAŞA HAVA LİMANI',
        N'GateOnly',
        GETDATE(),
        GETDATE()
    );
    SET IDENTITY_INSERT ReferenceDocuments OFF;
    PRINT N'✓ [6396] Bosna-Hersek Diplomatik Pasaport Referans Belgesi Eklendi.';
END
ELSE
BEGIN
    UPDATE ReferenceDocuments
    SET Country = N'Bosna-Hersek',
        DocumentType = N'Diplomatik Pasaport',
        Description = N'Bosna-Hersek Diplomatik Pasaportu (Electronic Diplomatic Passport Model 005) [EdisonTD: 563.DIP.005.S.0 - No: 6396]. Koyu lacivert kapak üzeri altın yaldız diplomatik mühür, dikişli polikarbonat biyoveri sayfası, TD3 MRZ bandı, diplomatik vize filigranı ve çok renkli UV floresan korumalı adli referans belge kaydı.',
        VisibleImagePath = N'/Uploads/References/6396/vis.jpg',
        UvImagePath = N'/Uploads/References/6396/uv.jpg',
        IrImagePath = N'/Uploads/References/6396/ir.jpg',
        WatermarkImagePath = N'/Uploads/References/6396/watermark.jpg',
        MicroPrintImagePath = N'/Uploads/References/6396/microprint.jpg',
        UpdatedAt = GETDATE()
    WHERE Id = 6396;
    PRINT N'✓ [6396] Bosna-Hersek Diplomatik Pasaport Referans Belgesi Güncellendi.';
END;

-- 2. Güvenlik Bölgelerini (DocumentRegions) Ekle
DELETE FROM DocumentRegions WHERE ReferenceDocumentId = 6396;

INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES
    (6396, 0, N'Biyometrik Portre Fotoğrafı Alanı', 60, 175, 260, 355),
    (6396, 1, N'Pasaport Seri Numarası (Sağ Üst)', 670, 60, 290, 60),
    (6396, 2, N'Doğum Tarihi (Date of Birth)', 350, 310, 250, 40),
    (6396, 3, N'Son Geçerlilik Tarihi (Date of Expiry)', 350, 480, 250, 40),
    (6396, 4, N'Cilt Dikiş İpliği Hattı', 5, 10, 40, 700),
    (6396, 5, N'ICAO TD3 2 Satırlı MRZ Bandı', 30, 575, 980, 130),
    (6396, 7, N'Güvenlik Filigranı ve Zemin Deseni', 350, 125, 350, 300);
PRINT N'✓ [6396] 7 Adet Adli Güvenlik Bölgesi Kaydedildi.';


-- ==========================================

-- =========================================================================================
-- EdisonTD #7453 - Bosna-Hersek Yabancılar Seyahat Belgesi (Model 001 (E-Travel Document)) Veritabanı Kayıt Betiği
-- Sistem: Sahtecilik Adli Belge İnceleme Laboratuvarı
-- Oluşturulma Tarihi: 2026-11-10T10:18:21.736Z
-- =========================================================================================

SET NOCOUNT ON;

-- 1. Referans Belge Kaydını Ekle / Güncelle
IF NOT EXISTS (SELECT 1 FROM ReferenceDocuments WHERE Id = 7453)
BEGIN
    SET IDENTITY_INSERT ReferenceDocuments ON;
    INSERT INTO ReferenceDocuments (
        Id,
        Country,
        DocumentType,
        Description,
        VisibleImagePath,
        UvImagePath,
        IrImagePath,
        WatermarkImagePath,
        MicroPrintImagePath,
        CreatedBy,
        CreatedBySicil,
        CreatedGate,
        SharingScope,
        CreatedAt,
        UpdatedAt
    )
    VALUES (
        7453,
        N'Bosna-Hersek',
        N'Yabancılar Seyahat Belgesi',
        N'Bosna-Hersek Yabancılar Seyahat Belgesi (Alien Travel Document - Model 001) [EdisonTD: 563.ALP.001.S.0 - No: 7453]. Vatansızlar ve mülteciler için elektronik seyahat belgesi, laminasyonlu biyoveri sayfası, emniyet filigranı, özel dikiş ipliği ve UV emisyon korumalı adli referans seyahat belgesi kaydı.',
        N'/Uploads/References/7453/vis.jpg',
        N'/Uploads/References/7453/uv.jpg',
        N'/Uploads/References/7453/ir.jpg',
        N'/Uploads/References/7453/watermark.jpg',
        N'/Uploads/References/7453/microprint.jpg',
        N'Naşit DAYAN',
        N'313258',
        N'ANTALYA GAZİPAŞA HAVA LİMANI',
        N'GateOnly',
        GETDATE(),
        GETDATE()
    );
    SET IDENTITY_INSERT ReferenceDocuments OFF;
    PRINT N'✓ [7453] Bosna-Hersek Yabancılar Seyahat Belgesi Referans Belgesi Eklendi.';
END
ELSE
BEGIN
    UPDATE ReferenceDocuments
    SET Country = N'Bosna-Hersek',
        DocumentType = N'Yabancılar Seyahat Belgesi',
        Description = N'Bosna-Hersek Yabancılar Seyahat Belgesi (Alien Travel Document - Model 001) [EdisonTD: 563.ALP.001.S.0 - No: 7453]. Vatansızlar ve mülteciler için elektronik seyahat belgesi, laminasyonlu biyoveri sayfası, emniyet filigranı, özel dikiş ipliği ve UV emisyon korumalı adli referans seyahat belgesi kaydı.',
        VisibleImagePath = N'/Uploads/References/7453/vis.jpg',
        UvImagePath = N'/Uploads/References/7453/uv.jpg',
        IrImagePath = N'/Uploads/References/7453/ir.jpg',
        WatermarkImagePath = N'/Uploads/References/7453/watermark.jpg',
        MicroPrintImagePath = N'/Uploads/References/7453/microprint.jpg',
        UpdatedAt = GETDATE()
    WHERE Id = 7453;
    PRINT N'✓ [7453] Bosna-Hersek Yabancılar Seyahat Belgesi Referans Belgesi Güncellendi.';
END;

-- 2. Güvenlik Bölgelerini (DocumentRegions) Ekle
DELETE FROM DocumentRegions WHERE ReferenceDocumentId = 7453;

INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES
    (7453, 0, N'Biyometrik Portre Fotoğrafı Alanı', 60, 175, 260, 355),
    (7453, 1, N'Pasaport Seri Numarası (Sağ Üst)', 670, 60, 290, 60),
    (7453, 2, N'Doğum Tarihi (Date of Birth)', 350, 310, 250, 40),
    (7453, 3, N'Son Geçerlilik Tarihi (Date of Expiry)', 350, 480, 250, 40),
    (7453, 4, N'Cilt Dikiş İpliği Hattı', 5, 10, 40, 700),
    (7453, 5, N'ICAO TD3 2 Satırlı MRZ Bandı', 30, 575, 980, 130),
    (7453, 7, N'Güvenlik Filigranı ve Zemin Deseni', 350, 125, 350, 300);
PRINT N'✓ [7453] 7 Adet Adli Güvenlik Bölgesi Kaydedildi.';


-- ==========================================

-- =========================================================================================
-- EdisonTD #10259 - Bosna-Hersek Vize (Model 001 (A Series)) Veritabanı Kayıt Betiği
-- Sistem: Sahtecilik Adli Belge İnceleme Laboratuvarı
-- Oluşturulma Tarihi: 2026-11-10T10:18:23.423Z
-- =========================================================================================

SET NOCOUNT ON;

-- 1. Referans Belge Kaydını Ekle / Güncelle
IF NOT EXISTS (SELECT 1 FROM ReferenceDocuments WHERE Id = 10259)
BEGIN
    SET IDENTITY_INSERT ReferenceDocuments ON;
    INSERT INTO ReferenceDocuments (
        Id,
        Country,
        DocumentType,
        Description,
        VisibleImagePath,
        UvImagePath,
        IrImagePath,
        WatermarkImagePath,
        MicroPrintImagePath,
        CreatedBy,
        CreatedBySicil,
        CreatedGate,
        SharingScope,
        CreatedAt,
        UpdatedAt
    )
    VALUES (
        10259,
        N'Bosna-Hersek',
        N'Vize',
        N'Bosna-Hersek Giriş Vizesi Etiketi (Visa Sticker - Model 001 A Series) [EdisonTD: 563.VSA.001.S.0 - No: 10259]. Kendinden yapışkanlı vize etiketi, kinegram optik elemanı, 2 satırlı MRZ bandı, gizli emniyet lifleri ve 365 nm UV ışık altında özel sarı-yeşil reaksiyonlu adli referans vize kaydı.',
        N'/Uploads/References/10259/vis.jpg',
        N'/Uploads/References/10259/uv.jpg',
        N'/Uploads/References/10259/ir.jpg',
        N'/Uploads/References/10259/watermark.jpg',
        N'/Uploads/References/10259/microprint.jpg',
        N'Naşit DAYAN',
        N'313258',
        N'ANTALYA GAZİPAŞA HAVA LİMANI',
        N'GateOnly',
        GETDATE(),
        GETDATE()
    );
    SET IDENTITY_INSERT ReferenceDocuments OFF;
    PRINT N'✓ [10259] Bosna-Hersek Vize Referans Belgesi Eklendi.';
END
ELSE
BEGIN
    UPDATE ReferenceDocuments
    SET Country = N'Bosna-Hersek',
        DocumentType = N'Vize',
        Description = N'Bosna-Hersek Giriş Vizesi Etiketi (Visa Sticker - Model 001 A Series) [EdisonTD: 563.VSA.001.S.0 - No: 10259]. Kendinden yapışkanlı vize etiketi, kinegram optik elemanı, 2 satırlı MRZ bandı, gizli emniyet lifleri ve 365 nm UV ışık altında özel sarı-yeşil reaksiyonlu adli referans vize kaydı.',
        VisibleImagePath = N'/Uploads/References/10259/vis.jpg',
        UvImagePath = N'/Uploads/References/10259/uv.jpg',
        IrImagePath = N'/Uploads/References/10259/ir.jpg',
        WatermarkImagePath = N'/Uploads/References/10259/watermark.jpg',
        MicroPrintImagePath = N'/Uploads/References/10259/microprint.jpg',
        UpdatedAt = GETDATE()
    WHERE Id = 10259;
    PRINT N'✓ [10259] Bosna-Hersek Vize Referans Belgesi Güncellendi.';
END;

-- 2. Güvenlik Bölgelerini (DocumentRegions) Ekle
DELETE FROM DocumentRegions WHERE ReferenceDocumentId = 10259;

INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES
    (10259, 1, N'Vize Seri Numarası (Sağ Üst Köşe)', 1350, 120, 600, 120),
    (10259, 2, N'Hamili Bilgileri Alanı (Ad, Soyad, Uyruk)', 250, 480, 900, 120),
    (10259, 3, N'Vize Geçerlilik Bitiş Tarihi (Until)', 900, 300, 550, 120),
    (10259, 5, N'ICAO Standartlarında 2 Satırlı Vize MRZ Alanı', 80, 1200, 1940, 260),
    (10259, 7, N'Optik Değişken Kinegram Güvenlik Cihazı', 1450, 350, 550, 750),
    (10259, 7, N'Floresan Güvenlik Lifleri (Mavi/Kırmızı/Yeşil)', 200, 200, 1500, 900);
PRINT N'✓ [10259] 6 Adet Adli Güvenlik Bölgesi Kaydedildi.';


-- ==========================================

-- =========================================================================================
-- EdisonTD #7892 - Bosna-Hersek Seyahat Belgesi (Model 002 (Aliens Travel Doc)) Veritabanı Kayıt Betiği
-- Sistem: Sahtecilik Adli Belge İnceleme Laboratuvarı
-- Oluşturulma Tarihi: 2026-11-10T10:18:24.953Z
-- =========================================================================================

SET NOCOUNT ON;

-- 1. Referans Belge Kaydını Ekle / Güncelle
IF NOT EXISTS (SELECT 1 FROM ReferenceDocuments WHERE Id = 7892)
BEGIN
    SET IDENTITY_INSERT ReferenceDocuments ON;
    INSERT INTO ReferenceDocuments (
        Id,
        Country,
        DocumentType,
        Description,
        VisibleImagePath,
        UvImagePath,
        IrImagePath,
        WatermarkImagePath,
        MicroPrintImagePath,
        CreatedBy,
        CreatedBySicil,
        CreatedGate,
        SharingScope,
        CreatedAt,
        UpdatedAt
    )
    VALUES (
        7892,
        N'Bosna-Hersek',
        N'Seyahat Belgesi',
        N'Bosna-Hersek Yabancılar Seyahat Belgesi (Travel Document for Aliens Model 002) [EdisonTD: 563.TRD.002.S.0 - No: 7892]. Yabancı uyruklular için tanzim edilen seyahat belgesi, laminasyonlu biyoveri sayfası, TD3 MRZ bandı, güvenlik zemin deseni ve UV floresan reaksiyonlu adli referans belge kaydı.',
        N'/Uploads/References/7892/vis.jpg',
        N'/Uploads/References/7892/uv.jpg',
        N'/Uploads/References/7892/ir.jpg',
        N'/Uploads/References/7892/watermark.jpg',
        N'/Uploads/References/7892/microprint.jpg',
        N'Naşit DAYAN',
        N'313258',
        N'ANTALYA GAZİPAŞA HAVA LİMANI',
        N'GateOnly',
        GETDATE(),
        GETDATE()
    );
    SET IDENTITY_INSERT ReferenceDocuments OFF;
    PRINT N'✓ [7892] Bosna-Hersek Seyahat Belgesi Referans Belgesi Eklendi.';
END
ELSE
BEGIN
    UPDATE ReferenceDocuments
    SET Country = N'Bosna-Hersek',
        DocumentType = N'Seyahat Belgesi',
        Description = N'Bosna-Hersek Yabancılar Seyahat Belgesi (Travel Document for Aliens Model 002) [EdisonTD: 563.TRD.002.S.0 - No: 7892]. Yabancı uyruklular için tanzim edilen seyahat belgesi, laminasyonlu biyoveri sayfası, TD3 MRZ bandı, güvenlik zemin deseni ve UV floresan reaksiyonlu adli referans belge kaydı.',
        VisibleImagePath = N'/Uploads/References/7892/vis.jpg',
        UvImagePath = N'/Uploads/References/7892/uv.jpg',
        IrImagePath = N'/Uploads/References/7892/ir.jpg',
        WatermarkImagePath = N'/Uploads/References/7892/watermark.jpg',
        MicroPrintImagePath = N'/Uploads/References/7892/microprint.jpg',
        UpdatedAt = GETDATE()
    WHERE Id = 7892;
    PRINT N'✓ [7892] Bosna-Hersek Seyahat Belgesi Referans Belgesi Güncellendi.';
END;

-- 2. Güvenlik Bölgelerini (DocumentRegions) Ekle
DELETE FROM DocumentRegions WHERE ReferenceDocumentId = 7892;

INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES
    (7892, 0, N'Biyometrik Portre Fotoğrafı', 50, 90, 250, 230),
    (7892, 1, N'Belge Numarası', 670, 35, 290, 40),
    (7892, 2, N'Doğum Tarihi (Date of Birth)', 330, 170, 250, 30),
    (7892, 3, N'Son Geçerlilik Tarihi (Expiry)', 330, 255, 250, 30),
    (7892, 5, N'ICAO Standartlarında MRZ Alanı', 25, 320, 990, 75),
    (7892, 7, N'Zemin Baskı ve UV Güvenlik Deseni', 330, 70, 350, 180);
PRINT N'✓ [7892] 6 Adet Adli Güvenlik Bölgesi Kaydedildi.';
