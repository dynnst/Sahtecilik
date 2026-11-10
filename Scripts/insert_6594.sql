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
