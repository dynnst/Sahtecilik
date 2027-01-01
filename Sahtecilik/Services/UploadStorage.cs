using System;
using System.Configuration;
using System.IO;

namespace Sahtecilik.Services
{
    public static class UploadStorage
    {
        public const string UploadsVirtualRoot = "/Uploads/";

        public static string RootPath
        {
            get
            {
                // 1. CEZAM projesinde kullanılan ExternalFileStorageRoot öncelikli okunur
                var configured = ConfigurationManager.AppSettings["ExternalFileStorageRoot"];
                if (string.IsNullOrWhiteSpace(configured))
                    configured = ConfigurationManager.AppSettings["UploadStorageRoot"];
                if (!string.IsNullOrWhiteSpace(configured))
                {
                    try
                    {
                        var configuredPath = Path.GetFullPath(configured.Trim());
                        if (Directory.Exists(configuredPath))
                            return configuredPath;
                    }
                    catch { }
                }

                // 2. Masaüstü veri klasörü kontrolü (Desktop\veri)
                try
                {
                    var desktopVeri = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.DesktopDirectory), "veri");
                    if (Directory.Exists(desktopVeri))
                        return Path.GetFullPath(desktopVeri);
                }
                catch { }

                // 3. Sunucu genel veri klasörleri (D:\veri, C:\veri, E:\veri)
                try
                {
                    if (Directory.Exists(@"D:\veri")) return @"D:\veri";
                    if (Directory.Exists(@"C:\veri")) return @"C:\veri";
                    if (Directory.Exists(@"E:\veri")) return @"E:\veri";
                }
                catch { }

                // 4. Web uygulaması içinde çalışıyorsa web kök dizini (~/)
                if (System.Web.Hosting.HostingEnvironment.IsHosted)
                {
                    var appRoot = System.Web.Hosting.HostingEnvironment.MapPath("~/");
                    if (!string.IsNullOrWhiteSpace(appRoot) && Directory.Exists(appRoot))
                    {
                        var privateDataRoot = Path.Combine(appRoot, "App_Data", "SahtecilikStorage");
                        Directory.CreateDirectory(privateDataRoot);
                        return Path.GetFullPath(privateDataRoot);
                    }
                }

                // 5. Web dışında veya test ortamında uygulama dizinini kullan
                var baseDir = AppDomain.CurrentDomain.BaseDirectory;
                if (!string.IsNullOrWhiteSpace(baseDir) && !baseDir.Contains("System32") && !baseDir.Contains("SysWOW64"))
                {
                    var cur = new DirectoryInfo(baseDir);
                    while (cur != null)
                    {
                        if (File.Exists(Path.Combine(cur.FullName, "Web.config")))
                        {
                            var privateDataRoot = Path.Combine(cur.FullName, "App_Data", "SahtecilikStorage");
                            Directory.CreateDirectory(privateDataRoot);
                            return Path.GetFullPath(privateDataRoot);
                        }
                        cur = cur.Parent;
                    }
                    if (Directory.Exists(baseDir))
                        return Path.GetFullPath(baseDir);
                }

                // 6. Son çare: uygulama kökü değil, daima web tarafından doğrudan sunulmayan App_Data.
                if (!string.IsNullOrWhiteSpace(configured))
                    return Path.GetFullPath(configured.Trim());

                if (System.Web.Hosting.HostingEnvironment.IsHosted)
                {
                    var privateDataRoot = System.Web.Hosting.HostingEnvironment.MapPath("~/App_Data/SahtecilikStorage");
                    if (!string.IsNullOrWhiteSpace(privateDataRoot))
                        return Path.GetFullPath(privateDataRoot);
                }

                return Path.GetFullPath(Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "App_Data", "SahtecilikStorage"));
            }
        }

        public static string GetUploadDirectory(string folder)
        {
            var dir = Path.Combine(RootPath, "Uploads", CleanSegment(folder));
            Directory.CreateDirectory(dir);
            return dir;
        }

        public static string GetAppDataDirectory(string folder)
        {
            var dir = Path.Combine(RootPath, "App_Data", CleanSegment(folder));
            Directory.CreateDirectory(dir);
            return dir;
        }

        public static string ToUploadsVirtualPath(string folder, string fileName)
        {
            return UploadsVirtualRoot + CleanSegment(folder) + "/" + Path.GetFileName(fileName);
        }

        public static string ToPublicUrl(string virtualPath)
        {
            if (string.IsNullOrWhiteSpace(virtualPath)) return virtualPath;

            var normalized = NormalizeVirtualPath(virtualPath);
            if (!normalized.StartsWith(UploadsVirtualRoot, StringComparison.OrdinalIgnoreCase))
                return virtualPath;

            return "/UploadedFile/" + normalized.Substring(UploadsVirtualRoot.Length);
        }

        public static string MapUploadsVirtualPath(string virtualPath, Func<string, string> legacyMapPath = null)
        {
            if (string.IsNullOrWhiteSpace(virtualPath)) return null;

            var normalized = NormalizeVirtualPath(virtualPath);
            if (!normalized.StartsWith(UploadsVirtualRoot, StringComparison.OrdinalIgnoreCase))
                return legacyMapPath != null ? legacyMapPath(virtualPath) : null;

            var relative = normalized.Substring(UploadsVirtualRoot.Length)
                .Replace('/', Path.DirectorySeparatorChar);

            // 1. Web root yerel klasör (~/Uploads/...) - Sunucuda doğrudan yayınlanan dosyalar
            if (legacyMapPath != null)
            {
                try
                {
                    var legacy = legacyMapPath(virtualPath);
                    if (!string.IsNullOrWhiteSpace(legacy) && File.Exists(legacy))
                        return legacy;
                }
                catch { }
            }

            // 1b. HostingEnvironment üzerinden doğrudan kontrol
            if (System.Web.Hosting.HostingEnvironment.IsHosted)
            {
                try
                {
                    var webLocal = System.Web.Hosting.HostingEnvironment.MapPath("~/Uploads/" + relative);
                    if (!string.IsNullOrWhiteSpace(webLocal) && File.Exists(webLocal))
                        return webLocal;
                }
                catch { }
            }

            // 2. Dış Depolama (ExternalFileStorageRoot / Uploads / relative)
            try
            {
                var external = GetSafePath(Path.Combine(RootPath, "Uploads"), relative);
                if (File.Exists(external))
                    return external;
            }
            catch { }

            // 3. Dış Depolama doğrudan RootPath altında (Uploads olmadan)
            try
            {
                var directInRoot = GetSafePath(RootPath, relative);
                if (File.Exists(directInRoot))
                    return directInRoot;
            }
            catch { }

            // 4. CEZAM files klasörü yapısı (RootPath / files / relative veya doğrudan dosya adı)
            try
            {
                var inFiles = Path.Combine(RootPath, "files", relative);
                if (File.Exists(inFiles))
                    return inFiles;

                var inFilesFlat = Path.Combine(RootPath, "files", Path.GetFileName(relative));
                if (File.Exists(inFilesFlat))
                    return inFilesFlat;
            }
            catch { }

            // 5. Masaüstü veri klasörü Uploads
            try
            {
                var desktopVeri = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.DesktopDirectory), "veri", "Uploads", relative);
                if (File.Exists(desktopVeri))
                    return desktopVeri;
            }
            catch { }

            // 5b. Sunucu genel veri klasörleri (C:\veri, D:\veri, E:\veri)
            try
            {
                string[] serverRoots = new[] { @"D:\veri", @"C:\veri", @"E:\veri" };
                foreach (var sRoot in serverRoots)
                {
                    if (Directory.Exists(sRoot))
                    {
                        var inServerUploads = Path.Combine(sRoot, "Uploads", relative);
                        if (File.Exists(inServerUploads)) return inServerUploads;

                        var inServerDirect = Path.Combine(sRoot, relative);
                        if (File.Exists(inServerDirect)) return inServerDirect;

                        var inServerFlat = Path.Combine(sRoot, Path.GetFileName(relative));
                        if (File.Exists(inServerFlat)) return inServerFlat;
                    }
                }
            }
            catch { }

            // 6. Dosya henüz mevcut değilse varsayılan dış yükleme yolunu döndür (yazma işlemleri için)
            return GetSafePath(Path.Combine(RootPath, "Uploads"), relative);
        }

        public static string TryMapUploadsVirtualPath(string virtualPath, Func<string, string> legacyMapPath = null)
        {
            var path = MapUploadsVirtualPath(virtualPath, legacyMapPath);
            return !string.IsNullOrWhiteSpace(path) && File.Exists(path) ? path : null;
        }

        public static string GetContentType(string path)
        {
            var ext = Path.GetExtension(path).ToLowerInvariant();
            switch (ext)
            {
                case ".png": return "image/png";
                case ".gif": return "image/gif";
                case ".pdf": return "application/pdf";
                case ".jpg":
                case ".jpeg":
                default: return "image/jpeg";
            }
        }

        private static string NormalizeVirtualPath(string virtualPath)
        {
            var normalized = virtualPath.Trim();
            if (normalized.StartsWith("~", StringComparison.Ordinal))
                normalized = normalized.Substring(1);
            if (!normalized.StartsWith("/", StringComparison.Ordinal))
                normalized = "/" + normalized;
            return normalized.Replace('\\', '/');
        }

        private static string GetSafePath(string root, string relative)
        {
            var fullRoot = Path.GetFullPath(root).TrimEnd(Path.DirectorySeparatorChar, Path.AltDirectorySeparatorChar)
                + Path.DirectorySeparatorChar;
            var fullPath = Path.GetFullPath(Path.Combine(fullRoot, relative ?? string.Empty));

            if (!fullPath.StartsWith(fullRoot, StringComparison.OrdinalIgnoreCase))
                throw new UnauthorizedAccessException("Geçersiz dosya yolu.");

            return fullPath;
        }

        private static string CleanSegment(string segment)
        {
            segment = (segment ?? string.Empty).Trim().Trim('/', '\\');
            if (segment.IndexOfAny(Path.GetInvalidFileNameChars()) >= 0 || segment.Contains(".."))
                throw new UnauthorizedAccessException("Geçersiz klasör adı.");
            return segment;
        }
    }
}
