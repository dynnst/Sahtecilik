-- =========================================================================================
-- PASAPORT İNCELEME SİSTEMİ - CANLI ORTAM VERİTABANI GÜNCELLEME BETİĞİ (SQL SERVER)
-- Veritabanı : PasaportDB
-- Amaç       : ReferenceDocuments tablosuna Hudut Kapısı, Ekleyen Sicil ve Görünürlük Yetki alanlarını ekler.
-- Özellik    : İdempotent (Güvenli: Kolonlar zaten varsa hata vermez, yoksa ekler).
-- =========================================================================================

USE [PasaportDB];
GO

PRINT N'PasaportDB güncelleme kontrolü başlatılıyor...';
GO

-- 1. CreatedGate (Eklenen Hudut Kapısı)
IF NOT EXISTS (
    SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS 
    WHERE TABLE_SCHEMA = 'dbo' 
      AND TABLE_NAME = 'ReferenceDocuments' 
      AND COLUMN_NAME = 'CreatedGate'
)
BEGIN
    PRINT N'CreatedGate kolonu ekleniyor...';
    ALTER TABLE [dbo].[ReferenceDocuments] ADD [CreatedGate] NVARCHAR(200) NULL;
    PRINT N'CreatedGate kolonu başarıyla eklendi.';
END
ELSE
BEGIN
    PRINT N'CreatedGate kolonu zaten mevcut, atlandı.';
END
GO

-- 2. CreatedBySicil (Ekleyen Personel Sicil Numarası)
IF NOT EXISTS (
    SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS 
    WHERE TABLE_SCHEMA = 'dbo' 
      AND TABLE_NAME = 'ReferenceDocuments' 
      AND COLUMN_NAME = 'CreatedBySicil'
)
BEGIN
    PRINT N'CreatedBySicil kolonu ekleniyor...';
    ALTER TABLE [dbo].[ReferenceDocuments] ADD [CreatedBySicil] NVARCHAR(50) NULL;
    PRINT N'CreatedBySicil kolonu başarıyla eklendi.';
END
ELSE
BEGIN
    PRINT N'CreatedBySicil kolonu zaten mevcut, atlandı.';
END
GO

-- 3. SharingScope (Görünürlük / Paylaşım Kapsamı: GateOnly, Public, TeachersOnly, Private)
IF NOT EXISTS (
    SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS 
    WHERE TABLE_SCHEMA = 'dbo' 
      AND TABLE_NAME = 'ReferenceDocuments' 
      AND COLUMN_NAME = 'SharingScope'
)
BEGIN
    PRINT N'SharingScope kolonu ekleniyor...';
    ALTER TABLE [dbo].[ReferenceDocuments] ADD [SharingScope] NVARCHAR(50) NULL;
    PRINT N'SharingScope kolonu başarıyla eklendi.';
END
ELSE
BEGIN
    PRINT N'SharingScope kolonu zaten mevcut, atlandı.';
END
GO

-- 4. Mevcut eski kayıtların varsayılan değerlerini doldurma
PRINT N'Mevcut referans kayıtları varsayılan yetki seviyesine (GateOnly) güncelleniyor...';
UPDATE [dbo].[ReferenceDocuments]
SET [SharingScope] = 'GateOnly'
WHERE [SharingScope] IS NULL OR [SharingScope] = '';
GO

PRINT N'Tüm işlemler başarıyla tamamlandı. PasaportDB canlı kullanıma hazırdır.';
GO
