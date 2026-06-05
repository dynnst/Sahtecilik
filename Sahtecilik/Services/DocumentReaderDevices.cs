using System;
using System.Diagnostics;
using System.IO;

namespace Sahtecilik.Services
{
    public static class DeviceImageHelper
    {
        public static string SaveBytes(byte[] data, string prefix, string uploadRoot)
        {
            if (data == null || data.Length == 0) return null;
            var dir = UploadStorage.GetUploadDirectory("Inspections");
            var name = prefix + "_" + Guid.NewGuid().ToString() + ".jpg";
            File.WriteAllBytes(Path.Combine(dir, name), data);
            return UploadStorage.ToUploadsVirtualPath("Inspections", name);
        }
    }

    // Device integrations removed — no hardware SDK used in this deployment.
    // The application uses file uploads for inspection images.

    // Regula device integration removed.
}
