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
                var root = string.IsNullOrWhiteSpace(configured)
                    ? Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.DesktopDirectory), "sahte")
                    : configured.Trim();

                return Path.GetFullPath(root);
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
