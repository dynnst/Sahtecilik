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
