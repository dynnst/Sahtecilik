-- ============================================================================
-- ?? KISA VERSÝYON: Sicil 852313 Kullanýcýsýnýn Rolü ve Yetkilerini Kontrol Et
-- ============================================================================

USE CEZA;

DECLARE @Sicil NVARCHAR(50) = '852313';

-- Temel bilgiler al
SELECT 
    fldSicil AS [Sicil],
    fldName + ' ' + fldLastName AS [Ad Soyad],
    Role AS [Rol],
    CASE WHEN IsActive = 1 THEN '? Aktif' ELSE '? Pasif' END AS [Durum],
    LastLogin AS [Son Giriþ Tarihi]
FROM E_User
WHERE fldSicil = @Sicil;

-- Rol açýklamasý
DECLARE @Role NVARCHAR(50) = (SELECT Role FROM E_User WHERE fldSicil = @Sicil);

IF @Role = 'Admin'
    PRINT '?? ADMIN - Tüm iþlemleri yapabilir (Tüm belgeleri yönet, bölge ekle/sil)'
ELSE IF @Role = 'Teacher'
    PRINT '????? TEACHER - Kendi eklediði belgeleri düzenleyebilir (Kendi bölgelerini yönet)'
ELSE IF @Role = 'Student'
    PRINT '????? STUDENT - Sadece görüntüleyebilir (Detay sekmesine eriþim)'
ELSE IF @Role IS NULL
    PRINT '? Sicil ' + @Sicil + ' sisteme kayýtlý deðil!'
