using System;
using System.Linq;
using Sahtecilik.Data;

namespace Sahtecilik.Helpers
{
    /// <summary>
    /// Kullanýcý rolünü ve yetkilerini kontrol etmek için helper sýnýfý
    /// </summary>
    public class UserRoleHelper
    {
        /// <summary>
        /// Sicil numarasýna göre kullanýcý rolünü öðren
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
        /// Sicil numarasýna göre kullanýcý bilgilerini getir
        /// </summary>
        public static (string FullName, string Role, bool IsActive, DateTime? LastLogin) GetUserInfoBySicil(string sicil)
        {
            using (var context = new CezaDbContext())
            {
                var user = context.E_Users.FirstOrDefault(u => u.fldSicil == sicil);
                if (user == null)
                    return ("Bulunamadý", null, false, null);

                return ($"{user.fldName} {user.fldLastName}", user.Role, user.IsActive, user.LastLogin);
            }
        }

        /// <summary>
        /// Kullanýcý admin mi kontrol et
        /// </summary>
        public static bool IsAdmin(string sicil)
        {
            return GetUserRoleBySicil(sicil) == "Admin";
        }

        /// <summary>
        /// Kullanýcý teacher mi kontrol et
        /// </summary>
        public static bool IsTeacher(string sicil)
        {
            return GetUserRoleBySicil(sicil) == "Teacher";
        }

        /// <summary>
        /// Kullanýcý student mi kontrol et
        /// </summary>
        public static bool IsStudent(string sicil)
        {
            return GetUserRoleBySicil(sicil) == "Student";
        }

        /// <summary>
        /// Kullanýcýnýn aktif olup olmadýðýný kontrol et
        /// </summary>
        public static bool IsUserActive(string sicil)
        {
            using (var context = new CezaDbContext())
            {
                return context.E_Users.Any(u => u.fldSicil == sicil && u.IsActive);
            }
        }

        /// <summary>
        /// Rol açýklamasýný getir (Türkçe)
        /// </summary>
        public static string GetRoleDescription(string role)
        {
            if (role == "Admin")
                return "?? ADMÝN - Tüm belgeleri oluþtur, düzenle, sil + Bölge yönetimi";
            else if (role == "Teacher")
                return "????? ÖÐRETMEN - Kendi eklediði belgeleri düzenle, sil + Bölge yönetimi";
            else if (role == "Student")
                return "????? ÖÐRENCÝ - Sadece referans belgeleri görüntüle (Detay sekmesi)";
            else
                return "? Bilinmeyen Rol";
        }

        /// <summary>
        /// Sistemdeki toplam kullanýcý sayýsýný getir
        /// </summary>
        public static int GetTotalUserCount()
        {
            using (var context = new CezaDbContext())
            {
                return context.E_Users.Count();
            }
        }

        /// <summary>
        /// Rol bazlý kullanýcý sayýlarýný getir
        /// </summary>
        public static (int AdminCount, int TeacherCount, int StudentCount) GetUserCountByRole()
        {
            using (var context = new CezaDbContext())
            {
                int admins = context.E_Users.Count(u => u.Role == "Admin");
                int teachers = context.E_Users.Count(u => u.Role == "Teacher");
                int students = context.E_Users.Count(u => u.Role == "Student");

                return (admins, teachers, students);
            }
        }

        /// <summary>
        /// Sicil numarasýnýn sistemde mevcut olup olmadýðýný kontrol et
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
