-- =========================================================================================
-- CEZAM Sahtecilik Adli Belge İnceleme Laboratuvarı
-- Veritabanı Genişletme Betiği: ReferenceDocumentImages (Çoklu Spektral Görsel Desteği)
-- Tarih: 2026-11-10
-- Hedef Veritabanı: PasaportDB (veya CEZA)
-- 
-- AÇIKLAMA:
-- Bu betik, Referans Belgeler için 5 sabit ışık kanalına (VIS, UV, IR, Filigran, Mikrobaskı) ek olarak
-- sınırsız sayıda yeni optik/spektral görsel (Koaksiyel, Teğet Işık, UV 254nm, UV 313nm, 
-- Kızılötesi Işıma, Cilt Dikiş İpliği, Kapak vb.) eklenmesine olanak sağlayan
-- 'ReferenceDocumentImages' tablosunu oluşturur.
--
-- GERİYE DÖNÜK UYUMLULUK:
-- Bu işlem mevcut ReferenceDocuments tablosundaki hiçbir veriyi veya sütunu DEĞİŞTİRMEZ ve SİLMEZ.
-- Daha önce kaydedilmiş tüm referans belgeleriniz (%100) eksiksiz çalışmaya devam eder.
-- =========================================================================================

SET NOCOUNT ON;

PRINT N'[*] ReferenceDocumentImages tablosu denetleniyor...';

IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = N'ReferenceDocumentImages' AND type = 'U')
BEGIN
    CREATE TABLE [dbo].[ReferenceDocumentImages] (
        [Id]                  INT IDENTITY (1, 1) NOT NULL,
        [ReferenceDocumentId] INT NOT NULL,
        [ChannelType]         INT NOT NULL DEFAULT (0),
        [Title]               NVARCHAR (150) NOT NULL,
        [ImagePath]           NVARCHAR (500) NOT NULL,
        [Description]         NVARCHAR (500) NULL,
        [WavelengthOrAngle]   NVARCHAR (100) NULL,
        [SortOrder]           INT NOT NULL DEFAULT (0),
        [CreatedAt]           DATETIME NOT NULL DEFAULT (GETDATE()),

        CONSTRAINT [PK_dbo.ReferenceDocumentImages] PRIMARY KEY CLUSTERED ([Id] ASC),
        CONSTRAINT [FK_dbo.ReferenceDocumentImages_dbo.ReferenceDocuments_ReferenceDocumentId] 
            FOREIGN KEY ([ReferenceDocumentId]) 
            REFERENCES [dbo].[ReferenceDocuments] ([Id]) 
            ON DELETE CASCADE
    );

    CREATE NONCLUSTERED INDEX [IX_ReferenceDocumentId]
        ON [dbo].[ReferenceDocumentImages]([ReferenceDocumentId] ASC);

    PRINT N'✓ [BAŞARILI] ReferenceDocumentImages tablosu ve indeksleri başarıyla oluşturuldu.';
END
ELSE
BEGIN
    PRINT N'✓ [BİLGİ] ReferenceDocumentImages tablosu zaten mevcut, herhangi bir işlem yapılmadı.';
END;

-- =========================================================================================
-- OPTİSTEĞE BAĞLI EŞLEME / SENKRONİZASYON (İsteğe bağlı)
-- Eğer mevcut 5 sabit sütundaki (vis, uv, ir, watermark, microprint) görselleri 
-- bu yeni dinamik tabloya da kopyalayarak tam senkronizasyon sağlamak isterseniz
-- aşağıdaki bloğu çalıştırabilirsiniz. (C# kodumuz her iki yapıyı da otomatik birleştirdiği için zorunlu değildir)
-- =========================================================================================

/*
PRINT N'[*] Mevcut kayıtların yeni tabloya senkronizasyonu başlatılıyor...';

-- VIS Görselleri
INSERT INTO [dbo].[ReferenceDocumentImages] (ReferenceDocumentId, ChannelType, Title, ImagePath, SortOrder, CreatedAt)
SELECT Id, 0, N'Görünür Beyaz Işık (VIS)', VisibleImagePath, 1, CreatedAt
FROM [dbo].[ReferenceDocuments] r
WHERE VisibleImagePath IS NOT NULL AND VisibleImagePath <> ''
  AND NOT EXISTS (SELECT 1 FROM [dbo].[ReferenceDocumentImages] i WHERE i.ReferenceDocumentId = r.Id AND i.ChannelType = 0);

-- UV Görselleri
INSERT INTO [dbo].[ReferenceDocumentImages] (ReferenceDocumentId, ChannelType, Title, ImagePath, WavelengthOrAngle, SortOrder, CreatedAt)
SELECT Id, 1, N'Uzun Dalga UV (365 nm)', UvImagePath, N'365 nm', 2, CreatedAt
FROM [dbo].[ReferenceDocuments] r
WHERE UvImagePath IS NOT NULL AND UvImagePath <> ''
  AND NOT EXISTS (SELECT 1 FROM [dbo].[ReferenceDocumentImages] i WHERE i.ReferenceDocumentId = r.Id AND i.ChannelType = 1);

-- IR Görselleri
INSERT INTO [dbo].[ReferenceDocumentImages] (ReferenceDocumentId, ChannelType, Title, ImagePath, WavelengthOrAngle, SortOrder, CreatedAt)
SELECT Id, 4, N'Kızılötesi (IR / 850 nm)', IrImagePath, N'850 nm', 3, CreatedAt
FROM [dbo].[ReferenceDocuments] r
WHERE IrImagePath IS NOT NULL AND IrImagePath <> ''
  AND NOT EXISTS (SELECT 1 FROM [dbo].[ReferenceDocumentImages] i WHERE i.ReferenceDocumentId = r.Id AND i.ChannelType = 4);

-- Filigran Görselleri
INSERT INTO [dbo].[ReferenceDocumentImages] (ReferenceDocumentId, ChannelType, Title, ImagePath, SortOrder, CreatedAt)
SELECT Id, 5, N'Filigran / İletilen Işık', WatermarkImagePath, 4, CreatedAt
FROM [dbo].[ReferenceDocuments] r
WHERE WatermarkImagePath IS NOT NULL AND WatermarkImagePath <> ''
  AND NOT EXISTS (SELECT 1 FROM [dbo].[ReferenceDocumentImages] i WHERE i.ReferenceDocumentId = r.Id AND i.ChannelType = 5);

-- Mikrobaskı Görselleri
INSERT INTO [dbo].[ReferenceDocumentImages] (ReferenceDocumentId, ChannelType, Title, ImagePath, SortOrder, CreatedAt)
SELECT Id, 6, N'Mikrobaskı Detayı', MicroPrintImagePath, 5, CreatedAt
FROM [dbo].[ReferenceDocuments] r
WHERE MicroPrintImagePath IS NOT NULL AND MicroPrintImagePath <> ''
  AND NOT EXISTS (SELECT 1 FROM [dbo].[ReferenceDocumentImages] i WHERE i.ReferenceDocumentId = r.Id AND i.ChannelType = 6);

PRINT N'✓ [BAŞARILI] Mevcut görseller ReferenceDocumentImages tablosu ile senkronize edildi.';
*/

PRINT N'✓ [TAMAMLANDI] Veritabanı çoklu spektral yapıya hazır.';
