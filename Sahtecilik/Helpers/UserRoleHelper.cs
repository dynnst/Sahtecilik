using System;
using System.Linq;
using Sahtecilik.Data;
using Sahtecilik.Infrastructure;

namespace Sahtecilik.Helpers
{
    /// <summary>
    /// Kullanıcı rolünü ve yetkilerini kontrol etmek için helper sınıfı
    /// </summary>
    public class UserRoleHelper
    {
        /// <summary>
        /// Sicil numarasına göre kullanıcı rolünü öğren
        /// </summary>
        public static string GetUserRoleBySicil(string sicil)
        {
            using (var context = new CezaDbContext())
            {
                var user = context.E_Users.FirstOrDefault(u => u.fldSicil == sicil);
                return user?.Role ?? "Bilinmiyor";
            }
        }

        /// <summary>
        /// Sicil numarasına göre kullanıcının bağlı olduğu hudut kapısını öğren
        /// </summary>
        public static string GetUserGateBySicil(string sicil)
        {
            if (string.IsNullOrWhiteSpace(sicil)) return string.Empty;
            using (var context = new CezaDbContext())
            {
                var user = context.E_Users.FirstOrDefault(u => u.fldSicil == sicil);
                return user?.fldBorder ?? string.Empty;
            }
        }

        /// <summary>
        /// Sicil numarasına göre kullanıcı bilgilerini getir
        /// </summary>
        public static (string FullName, string Role, bool IsActive, DateTime? LastLogin) GetUserInfoBySicil(string sicil)
        {
            using (var context = new CezaDbContext())
            {
                var user = context.E_Users.FirstOrDefault(u => u.fldSicil == sicil);
                if (user == null)
                    return ("Bulunamadı", null, false, null);

                bool isActive = (user.IsActive == null || user.IsActive == true) && user.fldActive != "0";
                return ($"{user.fldName} {user.fldLastName}", user.Role, isActive, user.LastLogin);
            }
        }

        /// <summary>
        /// Sicil numarasına göre hudut kapısı dahil kullanıcı bilgilerini getir
        /// </summary>
        public static (string FullName, string Role, bool IsActive, DateTime? LastLogin, string Border) GetFullUserInfoBySicil(string sicil)
        {
            using (var context = new CezaDbContext())
            {
                var user = context.E_Users.FirstOrDefault(u => u.fldSicil == sicil);
                if (user == null)
                    return ("Bulunamadı", null, false, null, null);

                bool isActive = (user.IsActive == null || user.IsActive == true) && user.fldActive != "0";
                return ($"{user.fldName} {user.fldLastName}", user.Role, isActive, user.LastLogin, user.fldBorder);
            }
        }

        /// <summary>
        /// Kullanıcı admin mi kontrol et
        /// </summary>
        public static bool IsAdmin(string sicil)
        {
            return GetUserRoleBySicil(sicil) == AppRoles.Admin;
        }

        /// <summary>
        /// Kullanıcı teacher mi kontrol et
        /// </summary>
        public static bool IsTeacher(string sicil)
        {
            return GetUserRoleBySicil(sicil) == AppRoles.Teacher;
        }

        /// <summary>
        /// Kullanıcı student mi kontrol et
        /// </summary>
        public static bool IsStudent(string sicil)
        {
            return GetUserRoleBySicil(sicil) == AppRoles.Student;
        }

        /// <summary>
        /// Kullanıcının aktif olup olmadığını kontrol et
        /// </summary>
        public static bool IsUserActive(string sicil)
        {
            using (var context = new CezaDbContext())
            {
                return context.E_Users.Any(u => u.fldSicil == sicil && (u.IsActive == null || u.IsActive == true) && u.fldActive != "0");
            }
        }

        /// <summary>
        /// Rol açıklamasını getir (Türkçe)
        /// </summary>
        public static string GetRoleDescription(string role)
        {
            if (role == AppRoles.Admin)
                return "YÖNETİCİ (Admin) - Tüm belgeleri oluşturma, düzenleme, silme, bölge yönetimi ve tüm adli vakaları denetleme yetkisine sahiptir.";
            else if (role == AppRoles.Teacher)
                return "ÖĞRETMEN (Teacher) - Yeni referans belge ekleme, paket yükleme, kendi eklediği belgeleri düzenleme/silme ve adli inceleme yetkisine sahiptir.";
            else if (role == AppRoles.Student)
                return "PERSONEL (Student) - Referans belge ekleme (kendi kapısına/öğretmenlere/herkese açma), kendi eklediği belgeleri yönetme ve adli inceleme yetkisine sahiptir.";
            else
                return "Bilinmeyen Rol";
        }

        /// <summary>
        /// Sistemdeki toplam kullanıcı sayısını getir
        /// </summary>
        public static int GetTotalUserCount()
        {
            using (var context = new CezaDbContext())
            {
                return context.E_Users.Count();
            }
        }

        /// <summary>
        /// Rol bazlı kullanıcı sayılarını getir
        /// </summary>
        public static (int AdminCount, int TeacherCount, int StudentCount) GetUserCountByRole()
        {
            using (var context = new CezaDbContext())
            {
                int admins = context.E_Users.Count(u => u.Role == AppRoles.Admin);
                int teachers = context.E_Users.Count(u => u.Role == AppRoles.Teacher);
                int students = context.E_Users.Count(u => u.Role == AppRoles.Student);

                return (admins, teachers, students);
            }
        }

        /// <summary>
        /// Sicil numarasının sistemde mevcut olup olmadığını kontrol et
        /// </summary>
        public static bool UserExists(string sicil)
        {
            using (var context = new CezaDbContext())
            {
                return context.E_Users.Any(u => u.fldSicil == sicil);
            }
        }
    }
}
