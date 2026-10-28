-- =========================================================================================
-- PASAPORT Ä°NCELEME SÄ°STEMÄ° - CANLI ORTAM VERÄ°TABANI GÃœNCELLEME BETÄ°ÄÄ° (SQL SERVER)
-- VeritabanÄ± : PasaportDB
-- AmaÃ§       : ReferenceDocuments tablosuna Hudut KapÄ±sÄ±, Ekleyen Sicil ve GÃ¶rÃ¼nÃ¼rlÃ¼k Yetki alanlarÄ±nÄ± ekler.
-- Ã–zellik    : Ä°dempotent (GÃ¼venli: Kolonlar zaten varsa hata vermez, yoksa ekler).
-- =========================================================================================

USE [PasaportDB];
GO

PRINT N'PasaportDB gÃ¼ncelleme kontrolÃ¼ baÅŸlatÄ±lÄ±yor...';
GO

-- 1. CreatedGate (Eklenen Hudut KapÄ±sÄ±)
IF NOT EXISTS (
    SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS 
    WHERE TABLE_SCHEMA = 'dbo' 
      AND TABLE_NAME = 'ReferenceDocuments' 
      AND COLUMN_NAME = 'CreatedGate'
)
BEGIN
    PRINT N'CreatedGate kolonu ekleniyor...';
    ALTER TABLE [dbo].[ReferenceDocuments] ADD [CreatedGate] NVARCHAR(200) NULL;
    PRINT N'CreatedGate kolonu baÅŸarÄ±yla eklendi.';
END
ELSE
BEGIN
    PRINT N'CreatedGate kolonu zaten mevcut, atlandÄ±.';
END
GO

-- 2. CreatedBySicil (Ekleyen Personel Sicil NumarasÄ±)
IF NOT EXISTS (
    SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS 
    WHERE TABLE_SCHEMA = 'dbo' 
      AND TABLE_NAME = 'ReferenceDocuments' 
      AND COLUMN_NAME = 'CreatedBySicil'
)
BEGIN
    PRINT N'CreatedBySicil kolonu ekleniyor...';
    ALTER TABLE [dbo].[ReferenceDocuments] ADD [CreatedBySicil] NVARCHAR(50) NULL;
    PRINT N'CreatedBySicil kolonu baÅŸarÄ±yla eklendi.';
END
ELSE
BEGIN
    PRINT N'CreatedBySicil kolonu zaten mevcut, atlandÄ±.';
END
GO

-- 3. SharingScope (GÃ¶rÃ¼nÃ¼rlÃ¼k / PaylaÅŸÄ±m KapsamÄ±: GateOnly, Public, TeachersOnly, Private)
IF NOT EXISTS (
    SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS 
    WHERE TABLE_SCHEMA = 'dbo' 
      AND TABLE_NAME = 'ReferenceDocuments' 
      AND COLUMN_NAME = 'SharingScope'
)
BEGIN
    PRINT N'SharingScope kolonu ekleniyor...';
    ALTER TABLE [dbo].[ReferenceDocuments] ADD [SharingScope] NVARCHAR(50) NULL;
    PRINT N'SharingScope kolonu baÅŸarÄ±yla eklendi.';
END
ELSE
BEGIN
    PRINT N'SharingScope kolonu zaten mevcut, atlandÄ±.';
END
GO

-- 4. Mevcut eski kayÄ±tlarÄ±n varsayÄ±lan deÄŸerlerini doldurma
PRINT N'Mevcut referans kayÄ±tlarÄ± varsayÄ±lan yetki seviyesine (GateOnly) gÃ¼ncelleniyor...';
UPDATE [dbo].[ReferenceDocuments]
SET [SharingScope] = 'GateOnly'
WHERE [SharingScope] IS NULL OR [SharingScope] = '';
GO

PRINT N'TÃ¼m iÅŸlemler baÅŸarÄ±yla tamamlandÄ±. PasaportDB canlÄ± kullanÄ±ma hazÄ±rdÄ±r.';
GO

