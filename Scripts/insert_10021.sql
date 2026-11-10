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
