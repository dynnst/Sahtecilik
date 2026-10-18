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
                var configured = ConfigurationManager.AppSettings["UploadStorageRoot"];
                if (!string.IsNullOrWhiteSpace(configured))
                {
                    return Path.GetFullPath(configured.Trim());
                }

                // Web uygulaması içinde çalışıyorsa varsayılan olarak web kök dizinini kullan
                if (System.Web.Hosting.HostingEnvironment.IsHosted)
                {
                    var appRoot = System.Web.Hosting.HostingEnvironment.MapPath("~/");
                    if (!string.IsNullOrWhiteSpace(appRoot))
                        return Path.GetFullPath(appRoot);
                }

                // Web dışında veya test ortamında uygulama dizinini kullan
                var baseDir = AppDomain.CurrentDomain.BaseDirectory;
                if (!string.IsNullOrWhiteSpace(baseDir) && !baseDir.Contains("System32") && !baseDir.Contains("SysWOW64"))
                {
                    var cur = new DirectoryInfo(baseDir);
                    while (cur != null)
                    {
                        if (File.Exists(Path.Combine(cur.FullName, "Web.config")))
                            return cur.FullName;
                        cur = cur.Parent;
                    }
                    return Path.GetFullPath(baseDir);
                }

                // Proje dizini kontrolü
                var projPath = @"c:\Users\fb\source\repos\Sahtecilik-master\Sahtecilik-master\Sahtecilik";
                if (Directory.Exists(projPath))
                    return projPath;

                // Son çare yedek yol
                return Path.GetFullPath(Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.DesktopDirectory), "sahte"));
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
            var external = GetSafePath(Path.Combine(RootPath, "Uploads"), relative);
            if (File.Exists(external))
                return external;

            try
            {
                var desktopSahte = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.DesktopDirectory), "sahte", "Uploads", relative);
                if (File.Exists(desktopSahte))
                    return desktopSahte;
            }
            catch { }

            return legacyMapPath != null ? legacyMapPath(virtualPath) : external;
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
