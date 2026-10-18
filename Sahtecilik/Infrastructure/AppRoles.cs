namespace Sahtecilik.Infrastructure
{
    /// <summary>
    /// Uygulamada kullanılan rol isimlerini merkezi olarak tanımlar.
    /// Magic string kullanımını önler; yazım hatalarını derleme zamanında yakalar.
    /// </summary>
    public static class AppRoles
    {
        public const string Admin   = "Admin";
        public const string Teacher = "Teacher";
        public const string Student = "Student";

        /// <summary>Admin veya Teacher rollerini içeren, Authorize attribute'unda kullanılmak üzere birleştirilmiş string.</summary>
        public const string AdminOrTeacher = Admin + "," + Teacher;

        /// <summary>Tüm rolleri içeren, Authorize attribute'unda kullanılmak üzere birleştirilmiş string.</summary>
        public const string All = Admin + "," + Teacher + "," + Student;
    }
}
