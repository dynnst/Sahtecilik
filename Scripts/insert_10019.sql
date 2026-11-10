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
