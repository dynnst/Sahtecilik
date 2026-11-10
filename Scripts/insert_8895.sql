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
