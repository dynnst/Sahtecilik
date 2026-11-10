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
