-- =========================================================================================
-- PASAPORT VE ADLİ BELGE İNCELEME SİSTEMİ
-- CANLIYA GEÇİŞ MASTER VERİTABANI GÜNCELLEME BETİĞİ (SQL SERVER)
-- =========================================================================================
-- Hedef Veritabanı : PasaportDB
-- Tarih             : 2026-11-11
-- Amaç              : Sistemin canlı ortama (Production) taşınması öncesinde;
--                     1. 5 Spektral katman kolonlarının güvenle eklenmesi (VIS, UV, IR, Filigran, Mikro)
--                     2. Hudut Kapısı bazlı yetkilendirme (GateOnly, Public) alanlarının açılması
--                     3. İnceleme vakaları (InspectionCases) operatör sicil ve çoklu görsel yollarının açılması
--                     4. Çoklu dinamik spektral katmanlar tablosunun (ReferenceDocumentImages) oluşturulması
--
-- GÜVENLİK VE UYUMLULUK GARANTİSİ:
-- * Bu betik %100 İDEMPOTENTTİR (Tekrar tekrar çalıştırılsa bile asla hata vermez).
-- * Hiçbir tabloyu veya kolonu SİLMEZ, mevcut verilerinize kesinlikle ZARAR VERMEZ.
-- * Daha önceden kaydedilmiş tüm eski referans belgeleriniz ve inceleme vakalarınız
--   (%100 geriye dönük uyumlulukla) eksiksiz çalışmaya devam eder.
-- =========================================================================================

USE [PasaportDB];
GO

SET NOCOUNT ON;

PRINT N'=========================================================================================';
PRINT N'  PASAPORT İNCELEME SİSTEMİ - CANLIYA GEÇİŞ KONTROLLERİ VE GÜNCELLEMESİ BAŞLATILIYOR...';
PRINT N'=========================================================================================';
GO

-- =========================================================================================
-- 1. BÖLÜM: dbo.ReferenceDocuments Tablosu (Spektral ve Yetkilendirme Kolonları)
-- =========================================================================================
PRINT N'[*] ReferenceDocuments tablosu denetleniyor...';

-- 1.1 CreatedGate (Belgenin oluşturulduğu hudut kapısı adı)
IF NOT EXISTS (
    SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS 
    WHERE TABLE_SCHEMA = 'dbo' AND TABLE_NAME = 'ReferenceDocuments' AND COLUMN_NAME = 'CreatedGate'
)
BEGIN
    ALTER TABLE [dbo].[ReferenceDocuments] ADD [CreatedGate] NVARCHAR(200) NULL;
    PRINT N'  + [ReferenceDocuments] CreatedGate kolonu eklendi.';
END

-- 1.2 CreatedBySicil (Ekleyen personelin sicil numarası)
IF NOT EXISTS (
    SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS 
    WHERE TABLE_SCHEMA = 'dbo' AND TABLE_NAME = 'ReferenceDocuments' AND COLUMN_NAME = 'CreatedBySicil'
)
BEGIN
    ALTER TABLE [dbo].[ReferenceDocuments] ADD [CreatedBySicil] NVARCHAR(50) NULL;
    PRINT N'  + [ReferenceDocuments] CreatedBySicil kolonu eklendi.';
END

-- 1.3 SharingScope (Paylaşım Kapsamı: GateOnly, Public, TeachersOnly, Private)
IF NOT EXISTS (
    SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS 
    WHERE TABLE_SCHEMA = 'dbo' AND TABLE_NAME = 'ReferenceDocuments' AND COLUMN_NAME = 'SharingScope'
)
BEGIN
    ALTER TABLE [dbo].[ReferenceDocuments] ADD [SharingScope] NVARCHAR(50) NULL;
    PRINT N'  + [ReferenceDocuments] SharingScope kolonu eklendi.';
END

-- 1.4 WatermarkImagePath (Filigran Görsel Yolu)
IF NOT EXISTS (
    SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS 
    WHERE TABLE_SCHEMA = 'dbo' AND TABLE_NAME = 'ReferenceDocuments' AND COLUMN_NAME = 'WatermarkImagePath'
)
BEGIN
    ALTER TABLE [dbo].[ReferenceDocuments] ADD [WatermarkImagePath] NVARCHAR(MAX) NULL;
    PRINT N'  + [ReferenceDocuments] WatermarkImagePath kolonu eklendi.';
END

-- 1.5 MicroPrintImagePath (Mikrobaskı Görsel Yolu)
IF NOT EXISTS (
    SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS 
    WHERE TABLE_SCHEMA = 'dbo' AND TABLE_NAME = 'ReferenceDocuments' AND COLUMN_NAME = 'MicroPrintImagePath'
)
BEGIN
    ALTER TABLE [dbo].[ReferenceDocuments] ADD [MicroPrintImagePath] NVARCHAR(MAX) NULL;
    PRINT N'  + [ReferenceDocuments] MicroPrintImagePath kolonu eklendi.';
END
GO

-- Varsayılan yetki seviyesini belirleme (Eski kayıtların sistemde görünür kalması için)
UPDATE [dbo].[ReferenceDocuments]
SET [SharingScope] = 'GateOnly'
WHERE [SharingScope] IS NULL OR [SharingScope] = '';
GO

-- =========================================================================================
-- 2. BÖLÜM: dbo.InspectionCases Tablosu (Operatör ve Spektral İnceleme Kolonları)
-- =========================================================================================
PRINT N'[*] InspectionCases tablosu denetleniyor...';

-- 2.1 OperatorSicil
IF NOT EXISTS (
    SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS 
    WHERE TABLE_SCHEMA = 'dbo' AND TABLE_NAME = 'InspectionCases' AND COLUMN_NAME = 'OperatorSicil'
)
BEGIN
    ALTER TABLE [dbo].[InspectionCases] ADD [OperatorSicil] NVARCHAR(100) NULL;
    PRINT N'  + [InspectionCases] OperatorSicil kolonu eklendi.';
END

-- 2.2 ImageSource
IF NOT EXISTS (
    SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS 
    WHERE TABLE_SCHEMA = 'dbo' AND TABLE_NAME = 'InspectionCases' AND COLUMN_NAME = 'ImageSource'
)
BEGIN
    ALTER TABLE [dbo].[InspectionCases] ADD [ImageSource] NVARCHAR(50) NULL;
    PRINT N'  + [InspectionCases] ImageSource kolonu eklendi.';
END

-- 2.3 SubmittedUvImagePath
IF NOT EXISTS (
    SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS 
    WHERE TABLE_SCHEMA = 'dbo' AND TABLE_NAME = 'InspectionCases' AND COLUMN_NAME = 'SubmittedUvImagePath'
)
BEGIN
    ALTER TABLE [dbo].[InspectionCases] ADD [SubmittedUvImagePath] NVARCHAR(MAX) NULL;
    PRINT N'  + [InspectionCases] SubmittedUvImagePath kolonu eklendi.';
END

-- 2.4 SubmittedIrImagePath
IF NOT EXISTS (
    SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS 
    WHERE TABLE_SCHEMA = 'dbo' AND TABLE_NAME = 'InspectionCases' AND COLUMN_NAME = 'SubmittedIrImagePath'
)
BEGIN
    ALTER TABLE [dbo].[InspectionCases] ADD [SubmittedIrImagePath] NVARCHAR(MAX) NULL;
    PRINT N'  + [InspectionCases] SubmittedIrImagePath kolonu eklendi.';
END

-- 2.5 SubmittedWatermarkImagePath
IF NOT EXISTS (
    SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS 
    WHERE TABLE_SCHEMA = 'dbo' AND TABLE_NAME = 'InspectionCases' AND COLUMN_NAME = 'SubmittedWatermarkImagePath'
)
BEGIN
    ALTER TABLE [dbo].[InspectionCases] ADD [SubmittedWatermarkImagePath] NVARCHAR(MAX) NULL;
    PRINT N'  + [InspectionCases] SubmittedWatermarkImagePath kolonu eklendi.';
END

-- 2.6 SubmittedMicroPrintImagePath
IF NOT EXISTS (
    SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS 
    WHERE TABLE_SCHEMA = 'dbo' AND TABLE_NAME = 'InspectionCases' AND COLUMN_NAME = 'SubmittedMicroPrintImagePath'
)
BEGIN
    ALTER TABLE [dbo].[InspectionCases] ADD [SubmittedMicroPrintImagePath] NVARCHAR(MAX) NULL;
    PRINT N'  + [InspectionCases] SubmittedMicroPrintImagePath kolonu eklendi.';
END
GO

-- =========================================================================================
-- 3. BÖLÜM: dbo.DocumentRegions Tablosu (Özel Bölge Tanımı)
-- =========================================================================================
PRINT N'[*] DocumentRegions tablosu denetleniyor...';

IF NOT EXISTS (
    SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS 
    WHERE TABLE_SCHEMA = 'dbo' AND TABLE_NAME = 'DocumentRegions' AND COLUMN_NAME = 'CustomRegionName'
)
BEGIN
    ALTER TABLE [dbo].[DocumentRegions] ADD [CustomRegionName] NVARCHAR(100) NULL;
    PRINT N'  + [DocumentRegions] CustomRegionName kolonu eklendi.';
END
GO

-- =========================================================================================
-- 4. BÖLÜM: dbo.ReferenceDocumentImages Tablosu (Sınırsız Çoklu Spektral Görsel Desteği)
-- =========================================================================================
PRINT N'[*] ReferenceDocumentImages (Çoklu Spektral Tablo) denetleniyor...';

IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = N'ReferenceDocumentImages' AND type = 'U')
BEGIN
    CREATE TABLE [dbo].[ReferenceDocumentImages] (
        [Id]                  INT IDENTITY (1, 1) NOT NULL,
        [ReferenceDocumentId] INT NOT NULL,
        [ChannelType]         INT NOT NULL DEFAULT (0), -- 0:VIS, 1:UV, 4:IR, 5:Filigran, 6:Mikro vb.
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

    PRINT N'  + [ReferenceDocumentImages] tablosu ve indeksleri başarıyla oluşturuldu.';
END
ELSE
BEGIN
    PRINT N'  = [ReferenceDocumentImages] tablosu zaten mevcut, atlandı.';
END
GO

PRINT N'=========================================================================================';
PRINT N'  TÜM ŞEMA KONTROLLERİ TAMAMLANDI. PASAPORTDB CANLI KULLANIMA %100 HAZIRDIR!';
PRINT N'=========================================================================================';
GO
