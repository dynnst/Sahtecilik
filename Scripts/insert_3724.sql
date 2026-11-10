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
