-- =========================================================================================
-- EdisonTD #9842 - Brezilya Pasaport (Model 2023 (Federal Polis)) Veritabanı Kayıt Betiği
-- Sistem: Sahtecilik Adli Belge İnceleme Laboratuvarı (Çoklu Spektral Mimari)
-- Oluşturulma Tarihi: 2026-11-10T10:49:51.107Z
-- =========================================================================================

SET NOCOUNT ON;

-- 1. Referans Belge Kaydını Ekle / Güncelle
IF NOT EXISTS (SELECT 1 FROM ReferenceDocuments WHERE Id = 9842)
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
        9842,
        N'Brezilya',
        N'Pasaport',
        N'Brezilya Ulusal Biyometrik Pasaportu (Model 2023 - Federal Polis) [EdisonTD: 403.NAP.014.S.0 - No: 9842]. Koyu mavi polimer/deri kapak, menteşeli polikarbonat biyoveri sayfası, ICAO TD3 MRZ bandı, çok renkli UV floresan emisyonları, çift emniyet filigranı ve lazer kişiselleştirme korumalı adli referans pasaport kaydı.',
        N'/Uploads/References/9842/vis.jpg',
        N'/Uploads/References/9842/uv.jpg',
        N'/Uploads/References/9842/ir.jpg',
        N'/Uploads/References/9842/watermark.jpg',
        N'/Uploads/References/9842/microprint.jpg',
        N'Naşit DAYAN',
        N'313258',
        N'ANTALYA GAZİPAŞA HAVA LİMANI',
        N'GateOnly',
        GETDATE(),
        GETDATE()
    );
    SET IDENTITY_INSERT ReferenceDocuments OFF;
    PRINT N'✓ [9842] Brezilya Pasaport Referans Belgesi Eklendi.';
END
ELSE
BEGIN
    UPDATE ReferenceDocuments
    SET Country = N'Brezilya',
        DocumentType = N'Pasaport',
        Description = N'Brezilya Ulusal Biyometrik Pasaportu (Model 2023 - Federal Polis) [EdisonTD: 403.NAP.014.S.0 - No: 9842]. Koyu mavi polimer/deri kapak, menteşeli polikarbonat biyoveri sayfası, ICAO TD3 MRZ bandı, çok renkli UV floresan emisyonları, çift emniyet filigranı ve lazer kişiselleştirme korumalı adli referans pasaport kaydı.',
        VisibleImagePath = N'/Uploads/References/9842/vis.jpg',
        UvImagePath = N'/Uploads/References/9842/uv.jpg',
        IrImagePath = N'/Uploads/References/9842/ir.jpg',
        WatermarkImagePath = N'/Uploads/References/9842/watermark.jpg',
        MicroPrintImagePath = N'/Uploads/References/9842/microprint.jpg',
        UpdatedAt = GETDATE()
    WHERE Id = 9842;
    PRINT N'✓ [9842] Brezilya Pasaport Referans Belgesi Güncellendi.';
END;

-- 2. Güvenlik Bölgelerini (DocumentRegions) Ekle
DELETE FROM DocumentRegions WHERE ReferenceDocumentId = 9842;

INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES
    (9842, 0, N'Biyometrik Portre Fotoğrafı ve OVD Güvenlik Katmanı', 110, 340, 530, 720),
    (9842, 1, N'Pasaport Seri Numarası (Sağ Üst Bölge)', 1350, 120, 580, 120),
    (9842, 2, N'Doğum Tarihi (Data de Nascimento)', 700, 620, 500, 80),
    (9842, 3, N'Son Geçerlilik Tarihi (Data de Validade)', 700, 960, 500, 80),
    (9842, 4, N'Cilt Dikiş İpliği ve Polikarbonat Menteşe', 10, 20, 80, 1400),
    (9842, 5, N'ICAO 9303 TD3 2-Satırlı Makine Okunabilir Alan (MRZ Bandı)', 60, 1150, 1960, 260),
    (9842, 7, N'Vize Sayfaları Emniyet Filigranı ve UV Reaksiyonu', 700, 250, 700, 600);
PRINT N'✓ [9842] 7 Adet Adli Güvenlik Bölgesi Kaydedildi.';

-- 3. Çoklu Spektral ve Ek Görselleri (ReferenceDocumentImages) Ekle
IF EXISTS (SELECT 1 FROM sys.tables WHERE name = 'ReferenceDocumentImages')
BEGIN
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = 9842;

    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt)
    VALUES
        (9842, 0, N'Görünür Beyaz Işık (VIS)', N'/Uploads/References/9842/vis.jpg', N'Standart beyaz ışık altında genel biyoveri sayfası', NULL, 1, GETDATE()),
        (9842, 1, N'Uzun Dalga UV (365 nm)', N'/Uploads/References/9842/uv.jpg', N'365 nm UV altında floresan emisyon ve lif reaksiyonları', N'365 nm', 2, GETDATE()),
        (9842, 4, N'Kızılötesi (IR / 850 nm)', N'/Uploads/References/9842/ir.jpg', N'Kızılötesi emici/geçirgen mürekkep kontrolü', N'850 nm', 3, GETDATE()),
        (9842, 5, N'Filigran / İletilen Işık', N'/Uploads/References/9842/watermark.jpg', N'Kağıt hamuruna gömülü güvenlik filigranı', N'İletilen Işık', 4, GETDATE()),
        (9842, 6, N'Mikrobaskı Detayı', N'/Uploads/References/9842/microprint.jpg', N'Yüksek optik büyütmeyle mikrometin ve portre detayları', NULL, 5, GETDATE()),
        (9842, 12, N'Pasaport Dış Kapağı', N'/Uploads/References/9842/extra_6_Cover.jpg', N'Koyu mavi kabartma yaldızlı Brezilya arması', NULL, 6, GETDATE()),
        (9842, 99, N'Ön Kapak İçi (Front Endpaper)', N'/Uploads/References/9842/extra_7_Other.jpg', N'Brezilya biyoçeşitliliği temalı güvenlik zemini', NULL, 7, GETDATE()),
        (9842, 13, N'Arka Kapak İçi (Rear Endpaper)', N'/Uploads/References/9842/extra_8_Back.jpg', N'Harita ve fauna desenli arka kapak içi', NULL, 8, GETDATE()),
        (9842, 14, N'Cilt Dikiş İpliği', N'/Uploads/References/9842/extra_9_Binding.jpg', N'Özel bükümlü floresan emniyet dikiş ipliği', NULL, 9, GETDATE()),
        (9842, 5, N'Vize Sayfası Filigranı (2)', N'/Uploads/References/9842/extra_10_Watermark.jpg', N'Çok tonlu gölgeli emniyet filigranı', N'İletilen Işık', 10, GETDATE()),
        (9842, 99, N'Vize Sayfaları Tasarımı', N'/Uploads/References/9842/extra_11_Other.jpg', N'Brezilya flora ve faunası temalı vize sayfaları', NULL, 11, GETDATE());
    PRINT N'✓ [9842] 11 Adet Spektral Görsel ReferenceDocumentImages Tablosuna Kaydedildi.';
END;


-- ==========================================

-- =========================================================================================
-- EdisonTD #10019 - Brezilya Diplomatik Pasaport (Model 2023 (Dışişleri Bakanlığı)) Veritabanı Kayıt Betiği
-- Sistem: Sahtecilik Adli Belge İnceleme Laboratuvarı (Çoklu Spektral Mimari)
-- Oluşturulma Tarihi: 2026-11-10T10:49:54.138Z
-- =========================================================================================

SET NOCOUNT ON;

-- 1. Referans Belge Kaydını Ekle / Güncelle
IF NOT EXISTS (SELECT 1 FROM ReferenceDocuments WHERE Id = 10019)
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
        10019,
        N'Brezilya',
        N'Diplomatik Pasaport',
        N'Brezilya Diplomatik Biyometrik Pasaportu (Model 2023 - Dışişleri Bakanlığı) [EdisonTD: 403.DIP.005.S.0 - No: 10019]. Kırmızı sentetik kapak üzeri altın yaldız Passaporte Diplomático baskısı, menteşeli polikarbonat biyoveri sayfası, çift filigran, UV floresan reaksiyonlar ve ICAO TD3 MRZ bandı içeren adli referans belge kaydı.',
        N'/Uploads/References/10019/vis.jpg',
        N'/Uploads/References/10019/uv.jpg',
        N'/Uploads/References/10019/ir.jpg',
        N'/Uploads/References/10019/watermark.jpg',
        N'/Uploads/References/10019/microprint.jpg',
        N'Naşit DAYAN',
        N'313258',
        N'ANTALYA GAZİPAŞA HAVA LİMANI',
        N'GateOnly',
        GETDATE(),
        GETDATE()
    );
    SET IDENTITY_INSERT ReferenceDocuments OFF;
    PRINT N'✓ [10019] Brezilya Diplomatik Pasaport Referans Belgesi Eklendi.';
END
ELSE
BEGIN
    UPDATE ReferenceDocuments
    SET Country = N'Brezilya',
        DocumentType = N'Diplomatik Pasaport',
        Description = N'Brezilya Diplomatik Biyometrik Pasaportu (Model 2023 - Dışişleri Bakanlığı) [EdisonTD: 403.DIP.005.S.0 - No: 10019]. Kırmızı sentetik kapak üzeri altın yaldız Passaporte Diplomático baskısı, menteşeli polikarbonat biyoveri sayfası, çift filigran, UV floresan reaksiyonlar ve ICAO TD3 MRZ bandı içeren adli referans belge kaydı.',
        VisibleImagePath = N'/Uploads/References/10019/vis.jpg',
        UvImagePath = N'/Uploads/References/10019/uv.jpg',
        IrImagePath = N'/Uploads/References/10019/ir.jpg',
        WatermarkImagePath = N'/Uploads/References/10019/watermark.jpg',
        MicroPrintImagePath = N'/Uploads/References/10019/microprint.jpg',
        UpdatedAt = GETDATE()
    WHERE Id = 10019;
    PRINT N'✓ [10019] Brezilya Diplomatik Pasaport Referans Belgesi Güncellendi.';
END;

-- 2. Güvenlik Bölgelerini (DocumentRegions) Ekle
DELETE FROM DocumentRegions WHERE ReferenceDocumentId = 10019;

INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES
    (10019, 0, N'Biyometrik Portre Fotoğrafı ve OVD Güvenlik Katmanı', 110, 340, 530, 720),
    (10019, 1, N'Pasaport Seri Numarası (Sağ Üst Bölge)', 1350, 120, 580, 120),
    (10019, 2, N'Doğum Tarihi (Data de Nascimento)', 700, 620, 500, 80),
    (10019, 3, N'Son Geçerlilik Tarihi (Data de Validade)', 700, 960, 500, 80),
    (10019, 4, N'Cilt Dikiş İpliği ve Polikarbonat Menteşe', 10, 20, 80, 1400),
    (10019, 5, N'ICAO 9303 TD3 2-Satırlı Makine Okunabilir Alan (MRZ Bandı)', 60, 1150, 1960, 260),
    (10019, 7, N'Vize Sayfaları Emniyet Filigranı ve UV Reaksiyonu', 700, 250, 700, 600);
PRINT N'✓ [10019] 7 Adet Adli Güvenlik Bölgesi Kaydedildi.';

-- 3. Çoklu Spektral ve Ek Görselleri (ReferenceDocumentImages) Ekle
IF EXISTS (SELECT 1 FROM sys.tables WHERE name = 'ReferenceDocumentImages')
BEGIN
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = 10019;

    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt)
    VALUES
        (10019, 0, N'Görünür Beyaz Işık (VIS)', N'/Uploads/References/10019/vis.jpg', N'Standart beyaz ışık altında genel biyoveri sayfası', NULL, 1, GETDATE()),
        (10019, 1, N'Uzun Dalga UV (365 nm)', N'/Uploads/References/10019/uv.jpg', N'365 nm UV altında floresan emisyon ve lif reaksiyonları', N'365 nm', 2, GETDATE()),
        (10019, 4, N'Kızılötesi (IR / 850 nm)', N'/Uploads/References/10019/ir.jpg', N'Kızılötesi emici/geçirgen mürekkep kontrolü', N'850 nm', 3, GETDATE()),
        (10019, 5, N'Filigran / İletilen Işık', N'/Uploads/References/10019/watermark.jpg', N'Kağıt hamuruna gömülü güvenlik filigranı', N'İletilen Işık', 4, GETDATE()),
        (10019, 6, N'Mikrobaskı Detayı', N'/Uploads/References/10019/microprint.jpg', N'Yüksek optik büyütmeyle mikrometin ve portre detayları', NULL, 5, GETDATE()),
        (10019, 12, N'Diplomatik Pasaport Dış Kapağı', N'/Uploads/References/10019/extra_6_Cover.jpg', N'Kırmızı kapak ve altın yaldız diplomatik arma', NULL, 6, GETDATE()),
        (10019, 99, N'Ön Kapak İçi', N'/Uploads/References/10019/extra_7_Other.jpg', N'Güvenlik desenli ön kapak içi', NULL, 7, GETDATE()),
        (10019, 13, N'Arka Kapak İçi', N'/Uploads/References/10019/extra_8_Back.jpg', N'Harita ve fauna desenli arka kapak içi', NULL, 8, GETDATE()),
        (10019, 14, N'Cilt Dikiş İpliği', N'/Uploads/References/10019/extra_9_Binding.jpg', N'Diplomatik seriye özel emniyet dikiş ipliği', NULL, 9, GETDATE()),
        (10019, 5, N'Vize Sayfası Filigranı (2)', N'/Uploads/References/10019/extra_10_Watermark.jpg', N'Özel diplomatik vize filigranı', N'İletilen Işık', 10, GETDATE()),
        (10019, 99, N'Diplomatik Vize Sayfaları', N'/Uploads/References/10019/extra_11_Other.jpg', N'Flora ve fauna temalı diplomatik vize sayfaları', NULL, 11, GETDATE());
    PRINT N'✓ [10019] 11 Adet Spektral Görsel ReferenceDocumentImages Tablosuna Kaydedildi.';
END;


-- ==========================================

-- =========================================================================================
-- EdisonTD #6594 - Brezilya Yabancılar Seyahat Belgesi (Model ES Serisi) Veritabanı Kayıt Betiği
-- Sistem: Sahtecilik Adli Belge İnceleme Laboratuvarı (Çoklu Spektral Mimari)
-- Oluşturulma Tarihi: 2026-11-10T10:49:56.052Z
-- =========================================================================================

SET NOCOUNT ON;

-- 1. Referans Belge Kaydını Ekle / Güncelle
IF NOT EXISTS (SELECT 1 FROM ReferenceDocuments WHERE Id = 6594)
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
        6594,
        N'Brezilya',
        N'Yabancılar Seyahat Belgesi',
        N'Brezilya Yabancılar Seyahat Belgesi (Alien Travel Document - ES Serisi) [EdisonTD: 403.ALP.002.S.0 - No: 6594]. Sarı sentetik kapak üzeri Passaporte para Estrangeiro ibaresi, laminasyonlu biyoveri sayfası, ICAO TD3 MRZ bandı, emniyet filigranı ve UV floresan reaksiyonlu adli referans yabancı seyahat belgesi kaydı.',
        N'/Uploads/References/6594/vis.jpg',
        N'/Uploads/References/6594/uv.jpg',
        N'/Uploads/References/6594/ir.jpg',
        N'/Uploads/References/6594/watermark.jpg',
        N'/Uploads/References/6594/microprint.jpg',
        N'Naşit DAYAN',
        N'313258',
        N'ANTALYA GAZİPAŞA HAVA LİMANI',
        N'GateOnly',
        GETDATE(),
        GETDATE()
    );
    SET IDENTITY_INSERT ReferenceDocuments OFF;
    PRINT N'✓ [6594] Brezilya Yabancılar Seyahat Belgesi Referans Belgesi Eklendi.';
END
ELSE
BEGIN
    UPDATE ReferenceDocuments
    SET Country = N'Brezilya',
        DocumentType = N'Yabancılar Seyahat Belgesi',
        Description = N'Brezilya Yabancılar Seyahat Belgesi (Alien Travel Document - ES Serisi) [EdisonTD: 403.ALP.002.S.0 - No: 6594]. Sarı sentetik kapak üzeri Passaporte para Estrangeiro ibaresi, laminasyonlu biyoveri sayfası, ICAO TD3 MRZ bandı, emniyet filigranı ve UV floresan reaksiyonlu adli referans yabancı seyahat belgesi kaydı.',
        VisibleImagePath = N'/Uploads/References/6594/vis.jpg',
        UvImagePath = N'/Uploads/References/6594/uv.jpg',
        IrImagePath = N'/Uploads/References/6594/ir.jpg',
        WatermarkImagePath = N'/Uploads/References/6594/watermark.jpg',
        MicroPrintImagePath = N'/Uploads/References/6594/microprint.jpg',
        UpdatedAt = GETDATE()
    WHERE Id = 6594;
    PRINT N'✓ [6594] Brezilya Yabancılar Seyahat Belgesi Referans Belgesi Güncellendi.';
END;

-- 2. Güvenlik Bölgelerini (DocumentRegions) Ekle
DELETE FROM DocumentRegions WHERE ReferenceDocumentId = 6594;

INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES
    (6594, 0, N'Biyometrik Portre Fotoğrafı Alanı', 60, 175, 260, 355),
    (6594, 1, N'Pasaport Seri Numarası (Sağ Üst)', 670, 60, 290, 60),
    (6594, 2, N'Doğum Tarihi (Data de Nascimento)', 350, 310, 250, 40),
    (6594, 3, N'Son Geçerlilik Tarihi (Validade)', 350, 480, 250, 40),
    (6594, 4, N'Cilt Dikiş İpliği Hattı', 5, 10, 40, 700),
    (6594, 5, N'ICAO TD3 2 Satırlı MRZ Bandı', 30, 575, 980, 130),
    (6594, 7, N'Güvenlik Filigranı ve Zemin Deseni', 350, 125, 350, 300);
PRINT N'✓ [6594] 7 Adet Adli Güvenlik Bölgesi Kaydedildi.';

-- 3. Çoklu Spektral ve Ek Görselleri (ReferenceDocumentImages) Ekle
IF EXISTS (SELECT 1 FROM sys.tables WHERE name = 'ReferenceDocumentImages')
BEGIN
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = 6594;

    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt)
    VALUES
        (6594, 0, N'Görünür Beyaz Işık (VIS)', N'/Uploads/References/6594/vis.jpg', N'Standart beyaz ışık altında genel biyoveri sayfası', NULL, 1, GETDATE()),
        (6594, 1, N'Uzun Dalga UV (365 nm)', N'/Uploads/References/6594/uv.jpg', N'365 nm UV altında floresan emisyon ve lif reaksiyonları', N'365 nm', 2, GETDATE()),
        (6594, 4, N'Kızılötesi (IR / 850 nm)', N'/Uploads/References/6594/ir.jpg', N'Kızılötesi emici/geçirgen mürekkep kontrolü', N'850 nm', 3, GETDATE()),
        (6594, 5, N'Filigran / İletilen Işık', N'/Uploads/References/6594/watermark.jpg', N'Kağıt hamuruna gömülü güvenlik filigranı', N'İletilen Işık', 4, GETDATE()),
        (6594, 6, N'Mikrobaskı Detayı', N'/Uploads/References/6594/microprint.jpg', N'Yüksek optik büyütmeyle mikrometin ve portre detayları', NULL, 5, GETDATE()),
        (6594, 12, N'Yabancılar Pasaportu Dış Kapağı', N'/Uploads/References/6594/extra_6_Cover.jpg', N'Sarı kapak ve Passaporte para Estrangeiro ibaresi', NULL, 6, GETDATE()),
        (6594, 99, N'Ön Kapak İçi', N'/Uploads/References/6594/extra_7_Other.jpg', N'Güvenlik desenli ön kapak içi', NULL, 7, GETDATE()),
        (6594, 14, N'Cilt Dikiş İpliği', N'/Uploads/References/6594/extra_8_Binding.jpg', N'Defter dikiş ipliği ve kenar bağlantısı', NULL, 8, GETDATE());
    PRINT N'✓ [6594] 8 Adet Spektral Görsel ReferenceDocumentImages Tablosuna Kaydedildi.';
END;


-- ==========================================

-- =========================================================================================
-- EdisonTD #10279 - Brezilya Resmi / Görev Pasaportu (Model 2023 (Sayfa 3 Laminatlı)) Veritabanı Kayıt Betiği
-- Sistem: Sahtecilik Adli Belge İnceleme Laboratuvarı (Çoklu Spektral Mimari)
-- Oluşturulma Tarihi: 2026-11-10T10:49:58.777Z
-- =========================================================================================

SET NOCOUNT ON;

-- 1. Referans Belge Kaydını Ekle / Güncelle
IF NOT EXISTS (SELECT 1 FROM ReferenceDocuments WHERE Id = 10279)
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
        10279,
        N'Brezilya',
        N'Resmi / Görev Pasaportu',
        N'Brezilya Resmi / Hizmet Pasaportu (Official Passport - Model 2023) [EdisonTD: 403.OFP.004.S.0 - No: 10279]. Yeşil kapaklı Passaporte Oficial, Sayfa 3 üzerinde güvenlik laminatı, optik değişken cihaz (OVD), ICAO TD3 MRZ bandı, çift filigran ve UV floresan reaksiyonlu adli referans resmi pasaport kaydı.',
        N'/Uploads/References/10279/vis.jpg',
        N'/Uploads/References/10279/uv.jpg',
        N'/Uploads/References/10279/ir.jpg',
        N'/Uploads/References/10279/watermark.jpg',
        N'/Uploads/References/10279/microprint.jpg',
        N'Naşit DAYAN',
        N'313258',
        N'ANTALYA GAZİPAŞA HAVA LİMANI',
        N'GateOnly',
        GETDATE(),
        GETDATE()
    );
    SET IDENTITY_INSERT ReferenceDocuments OFF;
    PRINT N'✓ [10279] Brezilya Resmi / Görev Pasaportu Referans Belgesi Eklendi.';
END
ELSE
BEGIN
    UPDATE ReferenceDocuments
    SET Country = N'Brezilya',
        DocumentType = N'Resmi / Görev Pasaportu',
        Description = N'Brezilya Resmi / Hizmet Pasaportu (Official Passport - Model 2023) [EdisonTD: 403.OFP.004.S.0 - No: 10279]. Yeşil kapaklı Passaporte Oficial, Sayfa 3 üzerinde güvenlik laminatı, optik değişken cihaz (OVD), ICAO TD3 MRZ bandı, çift filigran ve UV floresan reaksiyonlu adli referans resmi pasaport kaydı.',
        VisibleImagePath = N'/Uploads/References/10279/vis.jpg',
        UvImagePath = N'/Uploads/References/10279/uv.jpg',
        IrImagePath = N'/Uploads/References/10279/ir.jpg',
        WatermarkImagePath = N'/Uploads/References/10279/watermark.jpg',
        MicroPrintImagePath = N'/Uploads/References/10279/microprint.jpg',
        UpdatedAt = GETDATE()
    WHERE Id = 10279;
    PRINT N'✓ [10279] Brezilya Resmi / Görev Pasaportu Referans Belgesi Güncellendi.';
END;

-- 2. Güvenlik Bölgelerini (DocumentRegions) Ekle
DELETE FROM DocumentRegions WHERE ReferenceDocumentId = 10279;

INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES
    (10279, 0, N'Biyometrik Portre Fotoğrafı ve OVD Güvenlik Katmanı', 110, 340, 530, 720),
    (10279, 1, N'Pasaport Seri Numarası (Sağ Üst Bölge)', 1350, 120, 580, 120),
    (10279, 2, N'Doğum Tarihi (Data de Nascimento)', 700, 620, 500, 80),
    (10279, 3, N'Son Geçerlilik Tarihi (Data de Validade)', 700, 960, 500, 80),
    (10279, 4, N'Cilt Dikiş İpliği ve Polikarbonat Menteşe', 10, 20, 80, 1400),
    (10279, 5, N'ICAO 9303 TD3 2-Satırlı Makine Okunabilir Alan (MRZ Bandı)', 60, 1150, 1960, 260),
    (10279, 7, N'Vize Sayfaları Emniyet Filigranı ve UV Reaksiyonu', 700, 250, 700, 600);
PRINT N'✓ [10279] 7 Adet Adli Güvenlik Bölgesi Kaydedildi.';

-- 3. Çoklu Spektral ve Ek Görselleri (ReferenceDocumentImages) Ekle
IF EXISTS (SELECT 1 FROM sys.tables WHERE name = 'ReferenceDocumentImages')
BEGIN
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = 10279;

    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt)
    VALUES
        (10279, 0, N'Görünür Beyaz Işık (VIS)', N'/Uploads/References/10279/vis.jpg', N'Standart beyaz ışık altında genel biyoveri sayfası', NULL, 1, GETDATE()),
        (10279, 1, N'Uzun Dalga UV (365 nm)', N'/Uploads/References/10279/uv.jpg', N'365 nm UV altında floresan emisyon ve lif reaksiyonları', N'365 nm', 2, GETDATE()),
        (10279, 4, N'Kızılötesi (IR / 850 nm)', N'/Uploads/References/10279/ir.jpg', N'Kızılötesi emici/geçirgen mürekkep kontrolü', N'850 nm', 3, GETDATE()),
        (10279, 5, N'Filigran / İletilen Işık', N'/Uploads/References/10279/watermark.jpg', N'Kağıt hamuruna gömülü güvenlik filigranı', N'İletilen Işık', 4, GETDATE()),
        (10279, 6, N'Mikrobaskı Detayı', N'/Uploads/References/10279/microprint.jpg', N'Yüksek optik büyütmeyle mikrometin ve portre detayları', NULL, 5, GETDATE()),
        (10279, 12, N'Resmi Pasaport Dış Kapağı', N'/Uploads/References/10279/extra_6_Cover.jpg', N'Yeşil kapak ve Passaporte Oficial ibaresi', NULL, 6, GETDATE()),
        (10279, 99, N'Ön Kapak İçi', N'/Uploads/References/10279/extra_7_Other.jpg', N'Güvenlik desenli ön kapak içi', NULL, 7, GETDATE()),
        (10279, 13, N'Arka Kapak İçi', N'/Uploads/References/10279/extra_8_Back.jpg', N'Fauna ve harita desenli arka kapak içi', NULL, 8, GETDATE()),
        (10279, 14, N'Cilt Dikiş İpliği', N'/Uploads/References/10279/extra_9_Binding.jpg', N'Resmi pasaport emniyet dikiş hattı', NULL, 9, GETDATE()),
        (10279, 99, N'Güvenlikli Kağıt Substratı', N'/Uploads/References/10279/extra_10_Other.jpg', N'Optik parlatıcı içermeyen güvenlik hamuru', NULL, 10, GETDATE()),
        (10279, 99, N'Optik Güvenlik Unsuru (4)', N'/Uploads/References/10279/extra_11_Other.jpg', N'Laminasyon altı gizli desen', NULL, 11, GETDATE()),
        (10279, 99, N'Optik Güvenlik Unsuru (5)', N'/Uploads/References/10279/extra_12_Other.jpg', N'Mikrometin ve giyos detayları', NULL, 12, GETDATE());
    PRINT N'✓ [10279] 12 Adet Spektral Görsel ReferenceDocumentImages Tablosuna Kaydedildi.';
END;


-- ==========================================

-- =========================================================================================
-- EdisonTD #3724 - Brezilya Hizmet Pasaportu (Model SA Serisi) Veritabanı Kayıt Betiği
-- Sistem: Sahtecilik Adli Belge İnceleme Laboratuvarı (Çoklu Spektral Mimari)
-- Oluşturulma Tarihi: 2026-11-10T10:50:00.484Z
-- =========================================================================================

SET NOCOUNT ON;

-- 1. Referans Belge Kaydını Ekle / Güncelle
IF NOT EXISTS (SELECT 1 FROM ReferenceDocuments WHERE Id = 3724)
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
        3724,
        N'Brezilya',
        N'Hizmet Pasaportu',
        N'Brezilya Hizmet Pasaportu (Service Passport - SA Serisi) [EdisonTD: 403.SEP.001.S.0 - No: 3724]. Açık mavi kapaklı Passaporte de Serviço, laminat korumalı kağıt biyoveri sayfası, ICAO TD3 MRZ alanı, emniyet filigranı ve UV ışık altında özel güvenlik reaksiyonları içeren adli referans pasaport kaydı.',
        N'/Uploads/References/3724/vis.jpg',
        N'/Uploads/References/3724/uv.jpg',
        N'/Uploads/References/3724/ir.jpg',
        N'/Uploads/References/3724/watermark.jpg',
        N'/Uploads/References/3724/microprint.jpg',
        N'Naşit DAYAN',
        N'313258',
        N'ANTALYA GAZİPAŞA HAVA LİMANI',
        N'GateOnly',
        GETDATE(),
        GETDATE()
    );
    SET IDENTITY_INSERT ReferenceDocuments OFF;
    PRINT N'✓ [3724] Brezilya Hizmet Pasaportu Referans Belgesi Eklendi.';
END
ELSE
BEGIN
    UPDATE ReferenceDocuments
    SET Country = N'Brezilya',
        DocumentType = N'Hizmet Pasaportu',
        Description = N'Brezilya Hizmet Pasaportu (Service Passport - SA Serisi) [EdisonTD: 403.SEP.001.S.0 - No: 3724]. Açık mavi kapaklı Passaporte de Serviço, laminat korumalı kağıt biyoveri sayfası, ICAO TD3 MRZ alanı, emniyet filigranı ve UV ışık altında özel güvenlik reaksiyonları içeren adli referans pasaport kaydı.',
        VisibleImagePath = N'/Uploads/References/3724/vis.jpg',
        UvImagePath = N'/Uploads/References/3724/uv.jpg',
        IrImagePath = N'/Uploads/References/3724/ir.jpg',
        WatermarkImagePath = N'/Uploads/References/3724/watermark.jpg',
        MicroPrintImagePath = N'/Uploads/References/3724/microprint.jpg',
        UpdatedAt = GETDATE()
    WHERE Id = 3724;
    PRINT N'✓ [3724] Brezilya Hizmet Pasaportu Referans Belgesi Güncellendi.';
END;

-- 2. Güvenlik Bölgelerini (DocumentRegions) Ekle
DELETE FROM DocumentRegions WHERE ReferenceDocumentId = 3724;

INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES
    (3724, 0, N'Hamili Fotoğrafı ve Güvenlik Damgası', 40, 170, 200, 260),
    (3724, 1, N'Belge Numarası', 380, 60, 190, 50),
    (3724, 2, N'Doğum Tarihi', 260, 280, 180, 40),
    (3724, 3, N'Geçerlilik Bitiş Tarihi', 260, 410, 180, 40),
    (3724, 4, N'Cilt Dikiş Hattı', 5, 10, 30, 720),
    (3724, 5, N'Makine Okunabilir MRZ Alanı', 20, 610, 550, 110),
    (3724, 7, N'Emniyet Filigranı Deseni', 250, 140, 250, 250);
PRINT N'✓ [3724] 7 Adet Adli Güvenlik Bölgesi Kaydedildi.';

-- 3. Çoklu Spektral ve Ek Görselleri (ReferenceDocumentImages) Ekle
IF EXISTS (SELECT 1 FROM sys.tables WHERE name = 'ReferenceDocumentImages')
BEGIN
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = 3724;

    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt)
    VALUES
        (3724, 0, N'Görünür Beyaz Işık (VIS)', N'/Uploads/References/3724/vis.jpg', N'Standart beyaz ışık altında genel biyoveri sayfası', NULL, 1, GETDATE()),
        (3724, 1, N'Uzun Dalga UV (365 nm)', N'/Uploads/References/3724/uv.jpg', N'365 nm UV altında floresan emisyon ve lif reaksiyonları', N'365 nm', 2, GETDATE()),
        (3724, 4, N'Kızılötesi (IR / 850 nm)', N'/Uploads/References/3724/ir.jpg', N'Kızılötesi emici/geçirgen mürekkep kontrolü', N'850 nm', 3, GETDATE()),
        (3724, 5, N'Filigran / İletilen Işık', N'/Uploads/References/3724/watermark.jpg', N'Kağıt hamuruna gömülü güvenlik filigranı', N'İletilen Işık', 4, GETDATE()),
        (3724, 6, N'Mikrobaskı Detayı', N'/Uploads/References/3724/microprint.jpg', N'Yüksek optik büyütmeyle mikrometin ve portre detayları', NULL, 5, GETDATE()),
        (3724, 12, N'Hizmet Pasaportu Dış Kapağı', N'/Uploads/References/3724/extra_6_Cover.jpg', N'Açık mavi kapak ve Passaporte de Serviço ibaresi', NULL, 6, GETDATE()),
        (3724, 99, N'Ön Kapak İçi', N'/Uploads/References/3724/extra_7_Other.jpg', N'Güvenlik desenli ön kapak içi', NULL, 7, GETDATE());
    PRINT N'✓ [3724] 7 Adet Spektral Görsel ReferenceDocumentImages Tablosuna Kaydedildi.';
END;


-- ==========================================

-- =========================================================================================
-- EdisonTD #8895 - Brezilya Acil Pasaport (Model PE Serisi) Veritabanı Kayıt Betiği
-- Sistem: Sahtecilik Adli Belge İnceleme Laboratuvarı (Çoklu Spektral Mimari)
-- Oluşturulma Tarihi: 2026-11-10T10:50:02.437Z
-- =========================================================================================

SET NOCOUNT ON;

-- 1. Referans Belge Kaydını Ekle / Güncelle
IF NOT EXISTS (SELECT 1 FROM ReferenceDocuments WHERE Id = 8895)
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
        8895,
        N'Brezilya',
        N'Acil Pasaport',
        N'Brezilya Acil / Geçici Pasaportu (Emergency Passport - PE Serisi) [EdisonTD: 403.EMP.002.S.0 - No: 8895]. Açık mavi kapaklı Passaporte de Emergência, yapışkanlı laminat korumalı kağıt biyoveri sayfası, ICAO TD3 MRZ bandı, emniyet filigranı ve UV emisyon korumalı adli referans acil pasaport kaydı.',
        N'/Uploads/References/8895/vis.jpg',
        N'/Uploads/References/8895/uv.jpg',
        N'/Uploads/References/8895/ir.jpg',
        N'/Uploads/References/8895/watermark.jpg',
        N'/Uploads/References/8895/microprint.jpg',
        N'Naşit DAYAN',
        N'313258',
        N'ANTALYA GAZİPAŞA HAVA LİMANI',
        N'GateOnly',
        GETDATE(),
        GETDATE()
    );
    SET IDENTITY_INSERT ReferenceDocuments OFF;
    PRINT N'✓ [8895] Brezilya Acil Pasaport Referans Belgesi Eklendi.';
END
ELSE
BEGIN
    UPDATE ReferenceDocuments
    SET Country = N'Brezilya',
        DocumentType = N'Acil Pasaport',
        Description = N'Brezilya Acil / Geçici Pasaportu (Emergency Passport - PE Serisi) [EdisonTD: 403.EMP.002.S.0 - No: 8895]. Açık mavi kapaklı Passaporte de Emergência, yapışkanlı laminat korumalı kağıt biyoveri sayfası, ICAO TD3 MRZ bandı, emniyet filigranı ve UV emisyon korumalı adli referans acil pasaport kaydı.',
        VisibleImagePath = N'/Uploads/References/8895/vis.jpg',
        UvImagePath = N'/Uploads/References/8895/uv.jpg',
        IrImagePath = N'/Uploads/References/8895/ir.jpg',
        WatermarkImagePath = N'/Uploads/References/8895/watermark.jpg',
        MicroPrintImagePath = N'/Uploads/References/8895/microprint.jpg',
        UpdatedAt = GETDATE()
    WHERE Id = 8895;
    PRINT N'✓ [8895] Brezilya Acil Pasaport Referans Belgesi Güncellendi.';
END;

-- 2. Güvenlik Bölgelerini (DocumentRegions) Ekle
DELETE FROM DocumentRegions WHERE ReferenceDocumentId = 8895;

INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES
    (8895, 0, N'Biyometrik Portre Fotoğrafı ve OVD Güvenlik Katmanı', 110, 340, 530, 720),
    (8895, 1, N'Pasaport Seri Numarası (Sağ Üst Bölge)', 1350, 120, 580, 120),
    (8895, 2, N'Doğum Tarihi (Data de Nascimento)', 700, 620, 500, 80),
    (8895, 3, N'Son Geçerlilik Tarihi (Data de Validade)', 700, 960, 500, 80),
    (8895, 4, N'Cilt Dikiş İpliği ve Polikarbonat Menteşe', 10, 20, 80, 1400),
    (8895, 5, N'ICAO 9303 TD3 2-Satırlı Makine Okunabilir Alan (MRZ Bandı)', 60, 1150, 1960, 260),
    (8895, 7, N'Vize Sayfaları Emniyet Filigranı ve UV Reaksiyonu', 700, 250, 700, 600);
PRINT N'✓ [8895] 7 Adet Adli Güvenlik Bölgesi Kaydedildi.';

-- 3. Çoklu Spektral ve Ek Görselleri (ReferenceDocumentImages) Ekle
IF EXISTS (SELECT 1 FROM sys.tables WHERE name = 'ReferenceDocumentImages')
BEGIN
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = 8895;

    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt)
    VALUES
        (8895, 0, N'Görünür Beyaz Işık (VIS)', N'/Uploads/References/8895/vis.jpg', N'Standart beyaz ışık altında genel biyoveri sayfası', NULL, 1, GETDATE()),
        (8895, 1, N'Uzun Dalga UV (365 nm)', N'/Uploads/References/8895/uv.jpg', N'365 nm UV altında floresan emisyon ve lif reaksiyonları', N'365 nm', 2, GETDATE()),
        (8895, 4, N'Kızılötesi (IR / 850 nm)', N'/Uploads/References/8895/ir.jpg', N'Kızılötesi emici/geçirgen mürekkep kontrolü', N'850 nm', 3, GETDATE()),
        (8895, 5, N'Filigran / İletilen Işık', N'/Uploads/References/8895/watermark.jpg', N'Kağıt hamuruna gömülü güvenlik filigranı', N'İletilen Işık', 4, GETDATE()),
        (8895, 6, N'Mikrobaskı Detayı', N'/Uploads/References/8895/microprint.jpg', N'Yüksek optik büyütmeyle mikrometin ve portre detayları', NULL, 5, GETDATE()),
        (8895, 12, N'Acil Pasaport Dış Kapağı', N'/Uploads/References/8895/extra_6_Cover.jpg', N'Açık mavi kapak ve Passaporte de Emergência ibaresi', NULL, 6, GETDATE()),
        (8895, 99, N'Ön Kapak İçi', N'/Uploads/References/8895/extra_7_Other.jpg', N'Güvenlik zeminli ön kapak içi', NULL, 7, GETDATE()),
        (8895, 14, N'Cilt Dikiş İpliği', N'/Uploads/References/8895/extra_8_Binding.jpg', N'Defter dikiş ipliği ve ciltleme kontrolü', NULL, 8, GETDATE());
    PRINT N'✓ [8895] 8 Adet Spektral Görsel ReferenceDocumentImages Tablosuna Kaydedildi.';
END;


-- ==========================================

-- =========================================================================================
-- EdisonTD #10021 - Brezilya Geçiş Belgesi (Laissez-Passer) (Model 2023 (Federal Polis)) Veritabanı Kayıt Betiği
-- Sistem: Sahtecilik Adli Belge İnceleme Laboratuvarı (Çoklu Spektral Mimari)
-- Oluşturulma Tarihi: 2026-11-10T10:50:05.415Z
-- =========================================================================================

SET NOCOUNT ON;

-- 1. Referans Belge Kaydını Ekle / Güncelle
IF NOT EXISTS (SELECT 1 FROM ReferenceDocuments WHERE Id = 10021)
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
        10021,
        N'Brezilya',
        N'Geçiş Belgesi (Laissez-Passer)',
        N'Brezilya Özel Giriş / Geçiş Belgesi (Laissez-Passer - Model 2023) [EdisonTD: 403.LAP.005.S.0 - No: 10021]. Sarı kapaklı Laissez-Passer seyahat belgesi, menteşeli polikarbonat biyoveri sayfası, ICAO TD3 MRZ bandı, çift emniyet filigranı ve çok renkli UV floresan korumalı adli referans seyahat belgesi kaydı.',
        N'/Uploads/References/10021/vis.jpg',
        N'/Uploads/References/10021/uv.jpg',
        N'/Uploads/References/10021/ir.jpg',
        N'/Uploads/References/10021/watermark.jpg',
        N'/Uploads/References/10021/microprint.jpg',
        N'Naşit DAYAN',
        N'313258',
        N'ANTALYA GAZİPAŞA HAVA LİMANI',
        N'GateOnly',
        GETDATE(),
        GETDATE()
    );
    SET IDENTITY_INSERT ReferenceDocuments OFF;
    PRINT N'✓ [10021] Brezilya Geçiş Belgesi (Laissez-Passer) Referans Belgesi Eklendi.';
END
ELSE
BEGIN
    UPDATE ReferenceDocuments
    SET Country = N'Brezilya',
        DocumentType = N'Geçiş Belgesi (Laissez-Passer)',
        Description = N'Brezilya Özel Giriş / Geçiş Belgesi (Laissez-Passer - Model 2023) [EdisonTD: 403.LAP.005.S.0 - No: 10021]. Sarı kapaklı Laissez-Passer seyahat belgesi, menteşeli polikarbonat biyoveri sayfası, ICAO TD3 MRZ bandı, çift emniyet filigranı ve çok renkli UV floresan korumalı adli referans seyahat belgesi kaydı.',
        VisibleImagePath = N'/Uploads/References/10021/vis.jpg',
        UvImagePath = N'/Uploads/References/10021/uv.jpg',
        IrImagePath = N'/Uploads/References/10021/ir.jpg',
        WatermarkImagePath = N'/Uploads/References/10021/watermark.jpg',
        MicroPrintImagePath = N'/Uploads/References/10021/microprint.jpg',
        UpdatedAt = GETDATE()
    WHERE Id = 10021;
    PRINT N'✓ [10021] Brezilya Geçiş Belgesi (Laissez-Passer) Referans Belgesi Güncellendi.';
END;

-- 2. Güvenlik Bölgelerini (DocumentRegions) Ekle
DELETE FROM DocumentRegions WHERE ReferenceDocumentId = 10021;

INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES
    (10021, 0, N'Biyometrik Portre Fotoğrafı ve OVD Güvenlik Katmanı', 110, 340, 530, 720),
    (10021, 1, N'Pasaport Seri Numarası (Sağ Üst Bölge)', 1350, 120, 580, 120),
    (10021, 2, N'Doğum Tarihi (Data de Nascimento)', 700, 620, 500, 80),
    (10021, 3, N'Son Geçerlilik Tarihi (Data de Validade)', 700, 960, 500, 80),
    (10021, 4, N'Cilt Dikiş İpliği ve Polikarbonat Menteşe', 10, 20, 80, 1400),
    (10021, 5, N'ICAO 9303 TD3 2-Satırlı Makine Okunabilir Alan (MRZ Bandı)', 60, 1150, 1960, 260),
    (10021, 7, N'Vize Sayfaları Emniyet Filigranı ve UV Reaksiyonu', 700, 250, 700, 600);
PRINT N'✓ [10021] 7 Adet Adli Güvenlik Bölgesi Kaydedildi.';

-- 3. Çoklu Spektral ve Ek Görselleri (ReferenceDocumentImages) Ekle
IF EXISTS (SELECT 1 FROM sys.tables WHERE name = 'ReferenceDocumentImages')
BEGIN
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = 10021;

    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt)
    VALUES
        (10021, 0, N'Görünür Beyaz Işık (VIS)', N'/Uploads/References/10021/vis.jpg', N'Standart beyaz ışık altında genel biyoveri sayfası', NULL, 1, GETDATE()),
        (10021, 1, N'Uzun Dalga UV (365 nm)', N'/Uploads/References/10021/uv.jpg', N'365 nm UV altında floresan emisyon ve lif reaksiyonları', N'365 nm', 2, GETDATE()),
        (10021, 4, N'Kızılötesi (IR / 850 nm)', N'/Uploads/References/10021/ir.jpg', N'Kızılötesi emici/geçirgen mürekkep kontrolü', N'850 nm', 3, GETDATE()),
        (10021, 5, N'Filigran / İletilen Işık', N'/Uploads/References/10021/watermark.jpg', N'Kağıt hamuruna gömülü güvenlik filigranı', N'İletilen Işık', 4, GETDATE()),
        (10021, 6, N'Mikrobaskı Detayı', N'/Uploads/References/10021/microprint.jpg', N'Yüksek optik büyütmeyle mikrometin ve portre detayları', NULL, 5, GETDATE()),
        (10021, 12, N'Laissez-Passer Dış Kapağı', N'/Uploads/References/10021/extra_6_Cover.jpg', N'Sarı kapak ve Laissez-Passer ibaresi', NULL, 6, GETDATE()),
        (10021, 99, N'Ön Kapak İçi', N'/Uploads/References/10021/extra_7_Other.jpg', N'Güvenlik desenli ön kapak içi', NULL, 7, GETDATE()),
        (10021, 13, N'Arka Kapak İçi', N'/Uploads/References/10021/extra_8_Back.jpg', N'Fauna ve harita desenli arka kapak içi', NULL, 8, GETDATE()),
        (10021, 14, N'Cilt Dikiş İpliği', N'/Uploads/References/10021/extra_9_Binding.jpg', N'Özel bükümlü emniyet dikiş ipliği', NULL, 9, GETDATE()),
        (10021, 5, N'Vize Sayfası Filigranı (2)', N'/Uploads/References/10021/extra_10_Watermark.jpg', N'İkinci emniyet filigranı detayı', N'İletilen Işık', 10, GETDATE()),
        (10021, 99, N'Vize Sayfaları Tasarımı', N'/Uploads/References/10021/extra_11_Other.jpg', N'Brezilya biyoçeşitliliği temalı sayfalar', NULL, 11, GETDATE());
    PRINT N'✓ [10021] 11 Adet Spektral Görsel ReferenceDocumentImages Tablosuna Kaydedildi.';
END;


-- ==========================================

-- =========================================================================================
-- EdisonTD #3725 - Brezilya Gemiadamı Cüzdanı (Model 001 (Yeşil Kapak)) Veritabanı Kayıt Betiği
-- Sistem: Sahtecilik Adli Belge İnceleme Laboratuvarı (Çoklu Spektral Mimari)
-- Oluşturulma Tarihi: 2026-11-10T10:50:07.051Z
-- =========================================================================================

SET NOCOUNT ON;

-- 1. Referans Belge Kaydını Ekle / Güncelle
IF NOT EXISTS (SELECT 1 FROM ReferenceDocuments WHERE Id = 3725)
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
        3725,
        N'Brezilya',
        N'Gemiadamı Cüzdanı',
        N'Brezilya Gemiadamı Kimlik Cüzdanı ve Pasaportu (Seaman Book - Model 001) [EdisonTD: 403.SIB.001.S.0 - No: 3725]. Yeşil sentetik kapak, denizcilik ve gemiadamları için uluslararası seyahat belgesi, laminatlı biyoveri sayfası, filigran ve UV emisyon korumalı adli referans belge kaydı.',
        N'/Uploads/References/3725/vis.jpg',
        N'/Uploads/References/3725/uv.jpg',
        N'/Uploads/References/3725/ir.jpg',
        N'/Uploads/References/3725/watermark.jpg',
        N'/Uploads/References/3725/microprint.jpg',
        N'Naşit DAYAN',
        N'313258',
        N'ANTALYA GAZİPAŞA HAVA LİMANI',
        N'GateOnly',
        GETDATE(),
        GETDATE()
    );
    SET IDENTITY_INSERT ReferenceDocuments OFF;
    PRINT N'✓ [3725] Brezilya Gemiadamı Cüzdanı Referans Belgesi Eklendi.';
END
ELSE
BEGIN
    UPDATE ReferenceDocuments
    SET Country = N'Brezilya',
        DocumentType = N'Gemiadamı Cüzdanı',
        Description = N'Brezilya Gemiadamı Kimlik Cüzdanı ve Pasaportu (Seaman Book - Model 001) [EdisonTD: 403.SIB.001.S.0 - No: 3725]. Yeşil sentetik kapak, denizcilik ve gemiadamları için uluslararası seyahat belgesi, laminatlı biyoveri sayfası, filigran ve UV emisyon korumalı adli referans belge kaydı.',
        VisibleImagePath = N'/Uploads/References/3725/vis.jpg',
        UvImagePath = N'/Uploads/References/3725/uv.jpg',
        IrImagePath = N'/Uploads/References/3725/ir.jpg',
        WatermarkImagePath = N'/Uploads/References/3725/watermark.jpg',
        MicroPrintImagePath = N'/Uploads/References/3725/microprint.jpg',
        UpdatedAt = GETDATE()
    WHERE Id = 3725;
    PRINT N'✓ [3725] Brezilya Gemiadamı Cüzdanı Referans Belgesi Güncellendi.';
END;

-- 2. Güvenlik Bölgelerini (DocumentRegions) Ekle
DELETE FROM DocumentRegions WHERE ReferenceDocumentId = 3725;

INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES
    (3725, 0, N'Hamili Fotoğrafı ve Güvenlik Damgası', 40, 170, 200, 260),
    (3725, 1, N'Belge Numarası', 380, 60, 190, 50),
    (3725, 2, N'Doğum Tarihi', 260, 280, 180, 40),
    (3725, 3, N'Geçerlilik Bitiş Tarihi', 260, 410, 180, 40),
    (3725, 4, N'Cilt Dikiş Hattı', 5, 10, 30, 720),
    (3725, 5, N'Makine Okunabilir MRZ Alanı', 20, 610, 550, 110),
    (3725, 7, N'Emniyet Filigranı Deseni', 250, 140, 250, 250);
PRINT N'✓ [3725] 7 Adet Adli Güvenlik Bölgesi Kaydedildi.';

-- 3. Çoklu Spektral ve Ek Görselleri (ReferenceDocumentImages) Ekle
IF EXISTS (SELECT 1 FROM sys.tables WHERE name = 'ReferenceDocumentImages')
BEGIN
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = 3725;

    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt)
    VALUES
        (3725, 0, N'Görünür Beyaz Işık (VIS)', N'/Uploads/References/3725/vis.jpg', N'Standart beyaz ışık altında genel biyoveri sayfası', NULL, 1, GETDATE()),
        (3725, 1, N'Uzun Dalga UV (365 nm)', N'/Uploads/References/3725/uv.jpg', N'365 nm UV altında floresan emisyon ve lif reaksiyonları', N'365 nm', 2, GETDATE()),
        (3725, 4, N'Kızılötesi (IR / 850 nm)', N'/Uploads/References/3725/ir.jpg', N'Kızılötesi emici/geçirgen mürekkep kontrolü', N'850 nm', 3, GETDATE()),
        (3725, 5, N'Filigran / İletilen Işık', N'/Uploads/References/3725/watermark.jpg', N'Kağıt hamuruna gömülü güvenlik filigranı', N'İletilen Işık', 4, GETDATE()),
        (3725, 6, N'Mikrobaskı Detayı', N'/Uploads/References/3725/microprint.jpg', N'Yüksek optik büyütmeyle mikrometin ve portre detayları', NULL, 5, GETDATE()),
        (3725, 12, N'Gemiadamı Cüzdanı Dış Kapağı', N'/Uploads/References/3725/extra_6_Cover.jpg', N'Yeşil kapak ve denizcilik arması', NULL, 6, GETDATE()),
        (3725, 99, N'Ön Kapak İçi', N'/Uploads/References/3725/extra_7_Other.jpg', N'Güvenlik desenli ön kapak içi', NULL, 7, GETDATE());
    PRINT N'✓ [3725] 7 Adet Spektral Görsel ReferenceDocumentImages Tablosuna Kaydedildi.';
END;


-- ==========================================

-- =========================================================================================
-- EdisonTD #5760 - Brezilya Yeniden Giriş İzni (Model 001 (Tek Sayfa Form)) Veritabanı Kayıt Betiği
-- Sistem: Sahtecilik Adli Belge İnceleme Laboratuvarı (Çoklu Spektral Mimari)
-- Oluşturulma Tarihi: 2026-11-10T10:50:08.454Z
-- =========================================================================================

SET NOCOUNT ON;

-- 1. Referans Belge Kaydını Ekle / Güncelle
IF NOT EXISTS (SELECT 1 FROM ReferenceDocuments WHERE Id = 5760)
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
        5760,
        N'Brezilya',
        N'Yeniden Giriş İzni',
        N'Brezilya Yeniden Giriş İzni (Permit to Re-enter - Model 001) [EdisonTD: 403.PTR.001.S.0 - No: 5760]. Tek sayfa güvenlikli kağıt doküman, hamili fotoğrafı, resmi mühür ve imza alanları, kağıt hamuruna gömülü filigran ve UV floresan güvenlik lifleri içeren adli referans izin belgesi kaydı.',
        N'/Uploads/References/5760/vis.jpg',
        N'/Uploads/References/5760/uv.jpg',
        N'/Uploads/References/5760/ir.jpg',
        N'/Uploads/References/5760/watermark.jpg',
        N'/Uploads/References/5760/microprint.jpg',
        N'Naşit DAYAN',
        N'313258',
        N'ANTALYA GAZİPAŞA HAVA LİMANI',
        N'GateOnly',
        GETDATE(),
        GETDATE()
    );
    SET IDENTITY_INSERT ReferenceDocuments OFF;
    PRINT N'✓ [5760] Brezilya Yeniden Giriş İzni Referans Belgesi Eklendi.';
END
ELSE
BEGIN
    UPDATE ReferenceDocuments
    SET Country = N'Brezilya',
        DocumentType = N'Yeniden Giriş İzni',
        Description = N'Brezilya Yeniden Giriş İzni (Permit to Re-enter - Model 001) [EdisonTD: 403.PTR.001.S.0 - No: 5760]. Tek sayfa güvenlikli kağıt doküman, hamili fotoğrafı, resmi mühür ve imza alanları, kağıt hamuruna gömülü filigran ve UV floresan güvenlik lifleri içeren adli referans izin belgesi kaydı.',
        VisibleImagePath = N'/Uploads/References/5760/vis.jpg',
        UvImagePath = N'/Uploads/References/5760/uv.jpg',
        IrImagePath = N'/Uploads/References/5760/ir.jpg',
        WatermarkImagePath = N'/Uploads/References/5760/watermark.jpg',
        MicroPrintImagePath = N'/Uploads/References/5760/microprint.jpg',
        UpdatedAt = GETDATE()
    WHERE Id = 5760;
    PRINT N'✓ [5760] Brezilya Yeniden Giriş İzni Referans Belgesi Güncellendi.';
END;

-- 2. Güvenlik Bölgelerini (DocumentRegions) Ekle
DELETE FROM DocumentRegions WHERE ReferenceDocumentId = 5760;

INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)
VALUES
    (5760, 0, N'Hamili Fotoğrafı ve Kabartma Damga', 70, 140, 240, 300),
    (5760, 1, N'İzin Belgesi Referans Numarası', 650, 60, 320, 60),
    (5760, 2, N'Hamili Doğum Tarihi', 350, 220, 280, 45),
    (5760, 3, N'İzin Geçerlilik Süresi', 350, 320, 280, 45),
    (5760, 7, N'Emniyet Filigranı ve Güvenlik Lifleri', 350, 110, 350, 250);
PRINT N'✓ [5760] 5 Adet Adli Güvenlik Bölgesi Kaydedildi.';

-- 3. Çoklu Spektral ve Ek Görselleri (ReferenceDocumentImages) Ekle
IF EXISTS (SELECT 1 FROM sys.tables WHERE name = 'ReferenceDocumentImages')
BEGIN
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = 5760;

    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt)
    VALUES
        (5760, 0, N'Görünür Beyaz Işık (VIS)', N'/Uploads/References/5760/vis.jpg', N'Standart beyaz ışık altında genel biyoveri sayfası', NULL, 1, GETDATE()),
        (5760, 1, N'Uzun Dalga UV (365 nm)', N'/Uploads/References/5760/uv.jpg', N'365 nm UV altında floresan emisyon ve lif reaksiyonları', N'365 nm', 2, GETDATE()),
        (5760, 4, N'Kızılötesi (IR / 850 nm)', N'/Uploads/References/5760/ir.jpg', N'Kızılötesi emici/geçirgen mürekkep kontrolü', N'850 nm', 3, GETDATE()),
        (5760, 5, N'Filigran / İletilen Işık', N'/Uploads/References/5760/watermark.jpg', N'Kağıt hamuruna gömülü güvenlik filigranı', N'İletilen Işık', 4, GETDATE()),
        (5760, 6, N'Mikrobaskı Detayı', N'/Uploads/References/5760/microprint.jpg', N'Yüksek optik büyütmeyle mikrometin ve portre detayları', NULL, 5, GETDATE()),
        (5760, 0, N'Belge Ön Yüz Genel Görünüm', N'/Uploads/References/5760/extra_6_Visible.jpg', N'Tek sayfa izin belgesi genel planı', NULL, 6, GETDATE());
    PRINT N'✓ [5760] 6 Adet Spektral Görsel ReferenceDocumentImages Tablosuna Kaydedildi.';
END;
