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
