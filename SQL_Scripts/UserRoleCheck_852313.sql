-- =====================================================
-- SQL SCRIPT: Sicil Numarasýna Göre Kullanýcý Rol Sorgulama
-- =====================================================
-- Bu script kullanýcýnýn Admin/Teacher/Student rolünü kontrol eder
-- Sicil: 852313

USE CEZA; -- CEZA veritabanýný kullan

-- 1?? TEMEL SORGU: Kullanýcý Bilgilerini ve Rolünü Getir
SELECT 
    fldId AS 'Kullanýcý ID',
    fldSicil AS 'Sicil Numarasý',
    fldName AS 'Ad',
    fldLastName AS 'Soyadý',
    fldName + ' ' + fldLastName AS 'Tam Ad',
    Role AS 'Rol',
    IsActive AS 'Aktif',
    LastLogin AS 'Son Giriþ'
FROM E_User
WHERE fldSicil = '852313';

-- ============================================================================

-- 2?? DETALI SORGU: Rol Tipine Göre Özel Mesaj ile
DECLARE @Sicil NVARCHAR(50) = '852313';
DECLARE @UserRole NVARCHAR(50);
DECLARE @UserName NVARCHAR(100);
DECLARE @IsActive BIT;

SELECT TOP 1
    @UserRole = Role,
    @UserName = fldName + ' ' + fldLastName,
    @IsActive = IsActive
FROM E_User
WHERE fldSicil = @Sicil;

IF @UserRole IS NULL
    PRINT '? HATA: Sicil numarasý ' + @Sicil + ' sistemde bulunamadý!';
ELSE
BEGIN
    IF @IsActive = 0
        PRINT '?? UYARI: Kullanýcý ' + @UserName + ' pasif durumdadýr (IsActive = 0)';
    
    PRINT '???????????????????????????????????????????????';
    PRINT 'KULLANICI BÝLGÝSÝ:';
    PRINT '???????????????????????????????????????????????';
    PRINT 'Sicil: ' + @Sicil;
    PRINT 'Ad Soyad: ' + @UserName;
    PRINT 'Rol: ' + UPPER(@UserRole);
    PRINT 'Durum: ' + CASE WHEN @IsActive = 1 THEN '? AKTÝF' ELSE '? PASÝF' END;
    PRINT '???????????????????????????????????????????????';
    
    -- Rol açýklamasý
    IF @UserRole = 'Admin'
        PRINT '?? YETKÝLER: Tüm belgeleri oluþtur, düzenle, sil + Bölge yönetimi';
    ELSE IF @UserRole = 'Teacher'
        PRINT '?? YETKÝLER: Kendi eklediði belgeleri düzenle, sil + Bölge yönetimi';
    ELSE IF @UserRole = 'Student'
        PRINT '?? YETKÝLER: Sadece referans belgeleri görüntüle (Detay)';
    ELSE
        PRINT '?? UYARI: Bilinmeyen rol (' + @UserRole + ')';
END

-- ============================================================================

-- 3?? ROL ÝSTATÝSTÝKLERÝ: Sistemdeki Tüm Rollerin Daðýlýmý
SELECT 
    Role AS 'Rol',
    COUNT(*) AS 'Kullanýcý Sayýsý',
    SUM(CASE WHEN IsActive = 1 THEN 1 ELSE 0 END) AS 'Aktif',
    SUM(CASE WHEN IsActive = 0 THEN 1 ELSE 0 END) AS 'Pasif'
FROM E_User
GROUP BY Role
ORDER BY COUNT(*) DESC;

-- ============================================================================

-- 4?? TÜM KULLANICILAR: Sistemde kayýtlý tüm kullanýcýlar
SELECT 
    fldSicil AS 'Sicil',
    fldName + ' ' + fldLastName AS 'Ad Soyad',
    Role AS 'Rol',
    CASE WHEN IsActive = 1 THEN '? Aktif' ELSE '? Pasif' END AS 'Durum',
    LastLogin AS 'Son Giriþ'
FROM E_User
ORDER BY Role, fldLastName;

-- ============================================================================

-- 5?? YETKÝ KONTROL TABLOSU: 852313 Kullanýcýsýnýn Yapabileceði Ýþlemler
DECLARE @CheckRole NVARCHAR(50) = (SELECT Role FROM E_User WHERE fldSicil = '852313');

SELECT 
    'Referans Belge Oluþtur' AS 'Ýþlem',
    CASE WHEN @CheckRole IN ('Admin', 'Teacher') THEN '? Evet' ELSE '? Hayýr' END AS 'Yetki'
UNION ALL
SELECT 'Referans Belge Düzenle (Tüm)', CASE WHEN @CheckRole = 'Admin' THEN '? Evet' ELSE '? Hayýr' END
UNION ALL
SELECT 'Referans Belge Düzenle (Kendi)', CASE WHEN @CheckRole IN ('Admin', 'Teacher') THEN '? Evet' ELSE '? Hayýr' END
UNION ALL
SELECT 'Referans Belge Sil (Tüm)', CASE WHEN @CheckRole = 'Admin' THEN '? Evet' ELSE '? Hayýr' END
UNION ALL
SELECT 'Referans Belge Sil (Kendi)', CASE WHEN @CheckRole IN ('Admin', 'Teacher') THEN '? Evet' ELSE '? Hayýr' END
UNION ALL
SELECT 'Bölge Ekleme/Silme', CASE WHEN @CheckRole IN ('Admin', 'Teacher') THEN '? Evet' ELSE '? Hayýr' END
UNION ALL
SELECT 'Detay Görüntüleme', CASE WHEN @CheckRole IN ('Admin', 'Teacher', 'Student') THEN '? Evet' ELSE '? Hayýr' END;

-- ============================================================================
-- NOT: Bu script'ler CEZA veritabanýnda E_User tablosuna karþý çalýþýr.
-- Sicil numarasýný deðiþtirerek farklý kullanýcýlarý sorgulayabilirsiniz.
-- ============================================================================
