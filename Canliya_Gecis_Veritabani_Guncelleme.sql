-- =========================================================================================
-- PASAPORT İNCELEME SİSTEMİ - CANLI ORTAM VERİTABANI GÜNCELLEME BETİĞİ (SQL SERVER)
-- Veritabanı : PasaportDB
-- Amaç       : Canlıdaki PasaportDB tablolarının (InspectionCases, ReferenceDocuments, 
--              DocumentRegions) tüm eksik kolonlarını güvenle ekler ve verileri günceller.
-- Özellik    : İdempotent (Güvenli: Kolonlar zaten varsa hata vermez, yoksa otomatik ekler).
-- =========================================================================================

USE [PasaportDB];
GO

PRINT N'----------------------------------------------------------------------';
PRINT N'PasaportDB Canlı Veritabanı Şema Kontrolü ve Güncellemesi Başlatılıyor...';
PRINT N'----------------------------------------------------------------------';
GO

-- =========================================================================================
-- BÖLÜM 1: dbo.InspectionCases Tablosu Güncellemeleri
-- =========================================================================================

-- 1.1 OperatorSicil (İncelemeyi yapan personelin sicil numarası - Yetkilendirme için zorunlu)
IF NOT EXISTS (
    SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS 
    WHERE TABLE_SCHEMA = 'dbo' 
      AND TABLE_NAME = 'InspectionCases' 
      AND COLUMN_NAME = 'OperatorSicil'
)
BEGIN
    PRINT N'[InspectionCases] OperatorSicil kolonu ekleniyor...';
    ALTER TABLE [dbo].[InspectionCases] ADD [OperatorSicil] NVARCHAR(100) NULL;
    PRINT N'[InspectionCases] OperatorSicil kolonu başarıyla eklendi.';
END
ELSE
BEGIN
    PRINT N'[InspectionCases] OperatorSicil kolonu zaten mevcut, atlandı.';
END
GO

-- 1.2 ImageSource (Görsel kaynağı: upload, optical_reader, unified_hub vb.)
IF NOT EXISTS (
    SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS 
    WHERE TABLE_SCHEMA = 'dbo' 
      AND TABLE_NAME = 'InspectionCases' 
      AND COLUMN_NAME = 'ImageSource'
)
BEGIN
    PRINT N'[InspectionCases] ImageSource kolonu ekleniyor...';
    ALTER TABLE [dbo].[InspectionCases] ADD [ImageSource] NVARCHAR(50) NULL;
    PRINT N'[InspectionCases] ImageSource kolonu başarıyla eklendi.';
END
ELSE
BEGIN
    PRINT N'[InspectionCases] ImageSource kolonu zaten mevcut, atlandı.';
END
GO

-- 1.3 SubmittedUvImagePath (UV Görsel Yolu)
IF NOT EXISTS (
    SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS 
    WHERE TABLE_SCHEMA = 'dbo' 
      AND TABLE_NAME = 'InspectionCases' 
      AND COLUMN_NAME = 'SubmittedUvImagePath'
)
BEGIN
    PRINT N'[InspectionCases] SubmittedUvImagePath kolonu ekleniyor...';
    ALTER TABLE [dbo].[InspectionCases] ADD [SubmittedUvImagePath] NVARCHAR(MAX) NULL;
    PRINT N'[InspectionCases] SubmittedUvImagePath kolonu eklendi.';
END
GO

-- 1.4 SubmittedIrImagePath (IR Görsel Yolu)
IF NOT EXISTS (
    SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS 
    WHERE TABLE_SCHEMA = 'dbo' 
      AND TABLE_NAME = 'InspectionCases' 
      AND COLUMN_NAME = 'SubmittedIrImagePath'
)
BEGIN
    PRINT N'[InspectionCases] SubmittedIrImagePath kolonu ekleniyor...';
    ALTER TABLE [dbo].[InspectionCases] ADD [SubmittedIrImagePath] NVARCHAR(MAX) NULL;
    PRINT N'[InspectionCases] SubmittedIrImagePath kolonu eklendi.';
END
GO

-- 1.5 SubmittedWatermarkImagePath (Filigran Görsel Yolu)
IF NOT EXISTS (
    SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS 
    WHERE TABLE_SCHEMA = 'dbo' 
      AND TABLE_NAME = 'InspectionCases' 
      AND COLUMN_NAME = 'SubmittedWatermarkImagePath'
)
BEGIN
    PRINT N'[InspectionCases] SubmittedWatermarkImagePath kolonu ekleniyor...';
    ALTER TABLE [dbo].[InspectionCases] ADD [SubmittedWatermarkImagePath] NVARCHAR(MAX) NULL;
    PRINT N'[InspectionCases] SubmittedWatermarkImagePath kolonu eklendi.';
END
GO

-- 1.6 SubmittedMicroPrintImagePath (Mikrobaskı Görsel Yolu)
IF NOT EXISTS (
    SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS 
    WHERE TABLE_SCHEMA = 'dbo' 
      AND TABLE_NAME = 'InspectionCases' 
      AND COLUMN_NAME = 'SubmittedMicroPrintImagePath'
)
BEGIN
    PRINT N'[InspectionCases] SubmittedMicroPrintImagePath kolonu ekleniyor...';
    ALTER TABLE [dbo].[InspectionCases] ADD [SubmittedMicroPrintImagePath] NVARCHAR(MAX) NULL;
    PRINT N'[InspectionCases] SubmittedMicroPrintImagePath kolonu eklendi.';
END
GO


-- =========================================================================================
-- BÖLÜM 2: dbo.ReferenceDocuments Tablosu Güncellemeleri
-- =========================================================================================

-- 2.1 CreatedGate (Eklenen Hudut Kapısı)
IF NOT EXISTS (
    SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS 
    WHERE TABLE_SCHEMA = 'dbo' 
      AND TABLE_NAME = 'ReferenceDocuments' 
      AND COLUMN_NAME = 'CreatedGate'
)
BEGIN
    PRINT N'[ReferenceDocuments] CreatedGate kolonu ekleniyor...';
    ALTER TABLE [dbo].[ReferenceDocuments] ADD [CreatedGate] NVARCHAR(200) NULL;
    PRINT N'[ReferenceDocuments] CreatedGate kolonu başarıyla eklendi.';
END
ELSE
BEGIN
    PRINT N'[ReferenceDocuments] CreatedGate kolonu zaten mevcut, atlandı.';
END
GO

-- 2.2 CreatedBySicil (Ekleyen Personel Sicil Numarası)
IF NOT EXISTS (
    SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS 
    WHERE TABLE_SCHEMA = 'dbo' 
      AND TABLE_NAME = 'ReferenceDocuments' 
      AND COLUMN_NAME = 'CreatedBySicil'
)
BEGIN
    PRINT N'[ReferenceDocuments] CreatedBySicil kolonu ekleniyor...';
    ALTER TABLE [dbo].[ReferenceDocuments] ADD [CreatedBySicil] NVARCHAR(50) NULL;
    PRINT N'[ReferenceDocuments] CreatedBySicil kolonu başarıyla eklendi.';
END
ELSE
BEGIN
    PRINT N'[ReferenceDocuments] CreatedBySicil kolonu zaten mevcut, atlandı.';
END
GO

-- 2.3 SharingScope (Görünürlük / Paylaşım Kapsamı: GateOnly, Public, TeachersOnly, Private)
IF NOT EXISTS (
    SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS 
    WHERE TABLE_SCHEMA = 'dbo' 
      AND TABLE_NAME = 'ReferenceDocuments' 
      AND COLUMN_NAME = 'SharingScope'
)
BEGIN
    PRINT N'[ReferenceDocuments] SharingScope kolonu ekleniyor...';
    ALTER TABLE [dbo].[ReferenceDocuments] ADD [SharingScope] NVARCHAR(50) NULL;
    PRINT N'[ReferenceDocuments] SharingScope kolonu başarıyla eklendi.';
END
ELSE
BEGIN
    PRINT N'[ReferenceDocuments] SharingScope kolonu zaten mevcut, atlandı.';
END
GO

-- 2.4 WatermarkImagePath (Filigran Görsel Yolu)
IF NOT EXISTS (
    SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS 
    WHERE TABLE_SCHEMA = 'dbo' 
      AND TABLE_NAME = 'ReferenceDocuments' 
      AND COLUMN_NAME = 'WatermarkImagePath'
)
BEGIN
    PRINT N'[ReferenceDocuments] WatermarkImagePath kolonu ekleniyor...';
    ALTER TABLE [dbo].[ReferenceDocuments] ADD [WatermarkImagePath] NVARCHAR(MAX) NULL;
    PRINT N'[ReferenceDocuments] WatermarkImagePath kolonu eklendi.';
END
GO

-- 2.5 MicroPrintImagePath (Mikrobaskı Görsel Yolu)
IF NOT EXISTS (
    SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS 
    WHERE TABLE_SCHEMA = 'dbo' 
      AND TABLE_NAME = 'ReferenceDocuments' 
      AND COLUMN_NAME = 'MicroPrintImagePath'
)
BEGIN
    PRINT N'[ReferenceDocuments] MicroPrintImagePath kolonu ekleniyor...';
    ALTER TABLE [dbo].[ReferenceDocuments] ADD [MicroPrintImagePath] NVARCHAR(MAX) NULL;
    PRINT N'[ReferenceDocuments] MicroPrintImagePath kolonu eklendi.';
END
GO


-- =========================================================================================
-- BÖLÜM 3: dbo.DocumentRegions Tablosu Güncellemeleri
-- =========================================================================================

-- 3.1 CustomRegionName (Manuel / Özel Bölge Adı)
IF NOT EXISTS (
    SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS 
    WHERE TABLE_SCHEMA = 'dbo' 
      AND TABLE_NAME = 'DocumentRegions' 
      AND COLUMN_NAME = 'CustomRegionName'
)
BEGIN
    PRINT N'[DocumentRegions] CustomRegionName kolonu ekleniyor...';
    ALTER TABLE [dbo].[DocumentRegions] ADD [CustomRegionName] NVARCHAR(100) NULL;
    PRINT N'[DocumentRegions] CustomRegionName kolonu eklendi.';
END
ELSE
BEGIN
    PRINT N'[DocumentRegions] CustomRegionName kolonu zaten mevcut, atlandı.';
END
GO


-- =========================================================================================
-- BÖLÜM 4: Varsayılan Değerleri Doldurma ve Veri Bütünlüğü
-- =========================================================================================

PRINT N'Mevcut referans kayıtları varsayılan yetki seviyesine (GateOnly) güncelleniyor...';
UPDATE [dbo].[ReferenceDocuments]
SET [SharingScope] = 'GateOnly'
WHERE [SharingScope] IS NULL OR [SharingScope] = '';
GO

PRINT N'----------------------------------------------------------------------';
PRINT N'TÜM İŞLEMLER BAŞARIYLA TAMAMLANDI. PASAPORTDB CANLI KULLANIMA HAZIRDIR.';
PRINT N'----------------------------------------------------------------------';
GO
