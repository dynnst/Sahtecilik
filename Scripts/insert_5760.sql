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
