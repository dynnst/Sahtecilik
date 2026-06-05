# ?? SQL & C# Kod: Sicil 852313 Kullanýcýsýnýn Rol Kontrolü

## ?? Hýzlý Özet

**Sicil: 852313** olan kullanýcýnýn rolünü (Admin/Teacher/Student) ve yetkilerini kontrol etmek için:

### Seçenek 1??: SQL ile Kontrol
```sql
USE CEZA;
SELECT fldSicil, fldName, fldLastName, Role, IsActive
FROM E_User
WHERE fldSicil = '852313';
```

### Seçenek 2??: C# Kodu ile Kontrol
```csharp
using Sahtecilik.Helpers;

string role = UserRoleHelper.GetUserRoleBySicil("852313");
Console.WriteLine($"Rol: {role}");
```

### Seçenek 3??: Web Admin Paneli ile Kontrol
Admin olarak login yapýp `/Admin/Dashboard` sayfasýný açýn ve sicil numarasýný girin.

---

## ?? Oluþturulan Dosyalar

### 1. SQL Script'ler
| Dosya | Açýklama |
|-------|---------|
| `SQL_Scripts/UserRoleCheck_852313.sql` | Tam versiyon (5 farklý sorgu) |
| `SQL_Scripts/UserRoleCheck_Short.sql` | Kýsa versiyon (Hýzlý kontrol) |
| `SQL_Scripts/README_UserRoleCheck.md` | SQL kullaným kýlavuzu |

### 2. C# Kodlarý
| Dosya | Açýklama |
|-------|---------|
| `Sahtecilik/Helpers/UserRoleHelper.cs` | Rol kontrolü helper sýnýfý |
| `Sahtecilik/Controllers/AdminController.cs` | Admin paneli controller |
| `Sahtecilik/Views/Admin/Dashboard.cshtml` | Admin paneli view |

---

## ?? Kullaným Senaryolarý

### Senaryo 1: Hýzlý SQL Sorgusu
Veritabanýnda sicil 852313 olan kiþinin rolünü hemen öðren:

```sql
USE CEZA;

-- Temel bilgiler
SELECT 
    fldSicil [Sicil],
    fldName + ' ' + fldLastName [Ad Soyad],
    Role [Rol],
    IsActive [Aktif]
FROM E_User
WHERE fldSicil = '852313';
```

**Örnek Çýktý:**
```
Sicil: 852313
Ad Soyad: Ahmet Yýlmaz
Rol: Teacher
Aktif: 1
```

---

### Senaryo 2: Detaylý SQL Sorgusu (Rol Açýklamasý ile)
```sql
DECLARE @Sicil NVARCHAR(50) = '852313';
DECLARE @Role NVARCHAR(50) = (SELECT Role FROM E_User WHERE fldSicil = @Sicil);

IF @Role = 'Admin'
    PRINT '?? ADMIN - Tüm belgeleri yönetebilir'
ELSE IF @Role = 'Teacher'
    PRINT '????? TEACHER - Kendi belgelerini yönetebilir'
ELSE IF @Role = 'Student'
    PRINT '????? STUDENT - Sadece görüntüleyebilir'
ELSE IF @Role IS NULL
    PRINT '? Sicil bulunamadý'
```

---

### Senaryo 3: C# Kodu ile Rol Kontrolü

#### 3.1 Temel Kontrolü
```csharp
// Controller, View ya da Service içinde kullan
string role = UserRoleHelper.GetUserRoleBySicil("852313");

if (role == "Admin")
    // Admin iþlemleri
else if (role == "Teacher")
    // Öðretmen iþlemleri
else if (role == "Student")
    // Öðrenci iþlemleri
```

#### 3.2 Detaylý Bilgi Alma
```csharp
var (fullName, role, isActive, lastLogin) = UserRoleHelper.GetUserInfoBySicil("852313");

Console.WriteLine($"Ad Soyad: {fullName}");
Console.WriteLine($"Rol: {role}");
Console.WriteLine($"Aktif: {(isActive ? "Evet" : "Hayýr")}");
Console.WriteLine($"Son Giriþ: {lastLogin:dd.MM.yyyy HH:mm:ss}");
```

#### 3.3 Rol Açýklamasý
```csharp
string role = UserRoleHelper.GetUserRoleBySicil("852313");
string description = UserRoleHelper.GetRoleDescription(role);
Console.WriteLine(description);
// Çýktý: ????? ÖÐRETMEN - Kendi eklediði belgeleri düzenle, sil + Bölge yönetimi
```

#### 3.4 Yetki Kontrolü
```csharp
bool isAdmin = UserRoleHelper.IsAdmin("852313");
bool isTeacher = UserRoleHelper.IsTeacher("852313");
bool isStudent = UserRoleHelper.IsStudent("852313");
bool isActive = UserRoleHelper.IsUserActive("852313");

if (isTeacher && isActive)
    // Aktif öðretmen iþlemleri
```

#### 3.5 Ýstatistikler
```csharp
var (adminCount, teacherCount, studentCount) = UserRoleHelper.GetUserCountByRole();

Console.WriteLine($"Adminler: {adminCount}");
Console.WriteLine($"Öðretmenler: {teacherCount}");
Console.WriteLine($"Öðrenciler: {studentCount}");
Console.WriteLine($"Toplam: {UserRoleHelper.GetTotalUserCount()}");
```

---

### Senaryo 4: Admin Paneli ile Web Arayüzü
1. Admin olarak login yapýn
2. `/Admin/Dashboard` sayfasýný açýn
3. Sicil numarasý (852313) girin
4. "Kontrol Et" butonuna basýn
5. Kullanýcýnýn:
   - Ad Soyad
   - Rol
   - Durum (Aktif/Pasif)
   - Son Giriþ Tarihi
   - Tüm Yetkiler

gösterilecektir.

---

## ?? Rol Tablosu

| Ýþlem | Admin | Teacher | Student |
|-------|-------|---------|---------|
| **Referans Oluþtur** | ? | ? | ? |
| **Referans Düzenle (Tüm)** | ? | ? | ? |
| **Referans Düzenle (Kendi)** | ? | ? | ? |
| **Referans Sil (Tüm)** | ? | ? | ? |
| **Referans Sil (Kendi)** | ? | ? | ? |
| **Bölge Ekle/Sil** | ? | ? | ? |
| **Detay Görüntüle** | ? | ? | ? |

---

## ??? Kod Örnekleri

### Örnek 1: Controller'da Kullaným
```csharp
public class MyController : Controller
{
    public ActionResult MyAction(string sicil)
    {
        // Rol kontrolü
        string role = UserRoleHelper.GetUserRoleBySicil(sicil);
        
        if (!UserRoleHelper.IsUserActive(sicil))
        {
            TempData["ErrorMessage"] = "Bu kullanýcý pasif durumdadýr.";
            return RedirectToAction("Index");
        }

        ViewBag.UserRole = role;
        ViewBag.RoleDescription = UserRoleHelper.GetRoleDescription(role);
        
        return View();
    }
}
```

### Örnek 2: View'de Kullaným
```html
@{
    string role = ViewBag.UserRole;
}

@if (role == "Admin")
{
    <div class="alert alert-danger">
        ?? Admin olarak tüm iþlemleri yapabilirsiniz.
    </div>
}
else if (role == "Teacher")
{
    <div class="alert alert-warning">
        ????? Kendi eklediðiniz belgeleri yönetebilirsiniz.
    </div>
}
else if (role == "Student")
{
    <div class="alert alert-info">
        ????? Sadece belgeleri görüntüleyebilirsiniz.
    </div>
}
```

### Örnek 3: Service'de Kullaným
```csharp
public class DocumentService
{
    public bool CanEditDocument(string sicil, int documentId, Document doc)
    {
        string role = UserRoleHelper.GetUserRoleBySicil(sicil);
        
        if (role == "Admin")
            return true; // Admin her þeyi edit edebilir
        
        if (role == "Teacher" && doc.CreatedBy == sicil)
            return true; // Teacher kendi belgelerini edit edebilir
        
        return false; // Student edit edemez
    }
}
```

---

## ?? SQL Sorgularýnýn Çýktýlarý

### Sorgu 1: Kullanýcý Bilgileri
```
Sicil Numarasý: 852313
Ad:             Ahmet
Soyadý:         Yýlmaz
Tam Ad:         Ahmet Yýlmaz
Rol:            Teacher
Aktif:          1 (Evet)
Son Giriþ:      2024-01-15 14:30:00
```

### Sorgu 3: Rol Ýstatistikleri
```
Rol      Kullanýcý Sayýsý  Aktif  Pasif
Admin    5                 5      0
Teacher  12                11     1
Student  45                43     2
?????????????????????????????????????????
TOPLAM   62                59     3
```

### Sorgu 5: Yetki Tablosu
```
Ýþlem                              Yetki
Referans Belge Oluþtur             ? Evet
Referans Belge Düzenle (Tüm)       ? Hayýr (Sadece Admin)
Referans Belge Düzenle (Kendi)     ? Evet (Teacher)
Referans Belge Sil (Tüm)           ? Hayýr (Sadece Admin)
Referans Belge Sil (Kendi)         ? Evet (Teacher)
Bölge Ekleme/Silme                 ? Evet
Detay Görüntüleme                  ? Evet
```

---

## ?? Hýzlý Baþlangýç

### SQL Management Studio'da:
1. `UserRoleCheck_852313.sql` dosyasýný aç
2. Sorguyu çalýþtýr (F5)
3. Sonuçlarý gör

### Visual Studio'da:
```csharp
// Program.cs ya da herhangi bir yerde
using Sahtecilik.Helpers;

var role = UserRoleHelper.GetUserRoleBySicil("852313");
Console.WriteLine($"Sicil 852313 ? Rol: {role}");
```

### Web Arayüzünde:
1. Admin olarak login yapýn
2. `/Admin/Dashboard` adresine gidin
3. Sicil numarasý girin
4. Bilgiler gösterilecektir

---

## ?? Teknik Bilgiler

### Veritabaný
- **Veritabaný**: CEZA
- **Tablo**: E_User
- **Anahtar**: fldSicil (Sicil Numarasý)

### Roller
- **Admin**: Tam yetkili
- **Teacher**: Kýsýtlý yetkili (Kendi belgeleri)
- **Student**: Sadece okuma (Detay sekmesi)

### Helper Metodlarý
```csharp
// Tek rol kontrolü
string role = UserRoleHelper.GetUserRoleBySicil(sicil);

// Detaylý bilgi
(string fullName, string role, bool isActive, DateTime? lastLogin) = 
    UserRoleHelper.GetUserInfoBySicil(sicil);

// Hýzlý kontroller
bool isAdmin = UserRoleHelper.IsAdmin(sicil);
bool isTeacher = UserRoleHelper.IsTeacher(sicil);
bool isStudent = UserRoleHelper.IsStudent(sicil);
bool isActive = UserRoleHelper.IsUserActive(sicil);

// Ýstatistikler
int total = UserRoleHelper.GetTotalUserCount();
var (adminCnt, teacherCnt, studentCnt) = UserRoleHelper.GetUserCountByRole();

// Varýþ kontrolü
bool exists = UserRoleHelper.UserExists(sicil);

// Rol açýklamasý
string desc = UserRoleHelper.GetRoleDescription(role);
```

---

## ?? Sorularýnýz?
Bu kýlavuzda yer alan metodlarý istediðiniz yerde kullanabilirsiniz. SQL sorgularýný da doðrudan veritabanýnda çalýþtýrabilirsiniz.
