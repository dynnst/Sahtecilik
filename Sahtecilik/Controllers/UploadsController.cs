using System;
using System.IO;
using System.Linq;
using System.Web.Mvc;
using Sahtecilik.Services;
using Sahtecilik.Data;

namespace Sahtecilik.Controllers
{
    [Authorize]
    public class UploadsController : Controller
    {
        [HttpGet]
        public ActionResult File(string pathInfo)
        {
            if (string.IsNullOrWhiteSpace(pathInfo))
                return HttpNotFound();

            var decodedPathInfo = System.Web.HttpUtility.UrlDecode(pathInfo);
            var normalized = (decodedPathInfo ?? string.Empty).Replace('\\', '/').Trim('/');
            // Reject residual percent escapes to prevent double-encoded traversal.
            if (normalized.IndexOf('%') >= 0)
                return new HttpStatusCodeResult(400, "Geçersiz dosya yolu.");
            var segments = normalized.Split('/');
            if (segments.Length == 0 || segments.Any(x => string.IsNullOrWhiteSpace(x) || x == "." || x == ".." || x.IndexOf(':') >= 0))
                return new HttpStatusCodeResult(400, "Geçersiz dosya yolu.");

            // Referans örnekleri yalnızca yetki denetimli görüntüleyici üzerinden sunulur.
            if (string.Equals(segments[0], "References", StringComparison.OrdinalIgnoreCase))
                return new HttpStatusCodeResult(403, "Referans belgeler yalnızca korumalı görüntüleyici üzerinden açılabilir.");

            var virtualPath = UploadStorage.UploadsVirtualRoot + string.Join("/", segments);
            if (string.Equals(segments[0], "Inspections", StringComparison.OrdinalIgnoreCase))
            {
                using (var db = new AppDbContext())
                {
                    var inspection = db.InspectionCases.FirstOrDefault(i =>
                        i.SubmittedImagePath == virtualPath ||
                        i.SubmittedUvImagePath == virtualPath ||
                        i.SubmittedIrImagePath == virtualPath ||
                        i.SubmittedWatermarkImagePath == virtualPath ||
                        i.SubmittedMicroPrintImagePath == virtualPath);

                    if (inspection == null)
                    {
                        var imageRecord = db.InspectionCaseImages.FirstOrDefault(x => x.ImagePath == virtualPath);
                        if (imageRecord != null)
                            inspection = db.InspectionCases.FirstOrDefault(i => i.Id == imageRecord.InspectionCaseId);
                    }

                    if (inspection == null)
                        return HttpNotFound();

                    if (!User.IsInRole("Admin"))
                    {
                        var sicil = User.Identity.Name ?? string.Empty;
                        var fullName = (Session?["UserFullName"] ?? sicil).ToString();
                        bool owner = !string.IsNullOrWhiteSpace(inspection.OperatorSicil)
                            ? string.Equals(inspection.OperatorSicil, sicil, StringComparison.OrdinalIgnoreCase)
                            : string.Equals(inspection.OperatorName, fullName, StringComparison.OrdinalIgnoreCase)
                                || string.Equals(inspection.OperatorName, sicil, StringComparison.OrdinalIgnoreCase);
                        if (!owner)
                            return new HttpStatusCodeResult(403, "Bu inceleme görseline erişim yetkiniz bulunmuyor.");
                    }
                }
            }
            else if (string.Equals(segments[0], "News", StringComparison.OrdinalIgnoreCase))
            {
                if (!User.IsInRole("Admin"))
                    return new HttpStatusCodeResult(403, "Duyuru görsellerine erişim yetkiniz bulunmuyor.");
            }
            else
            {
                return new HttpStatusCodeResult(403, "Bu dosya klasörüne doğrudan erişim izni yok.");
            }

            var physicalPath = UploadStorage.TryMapUploadsVirtualPath(
                virtualPath,
                vp => Server.MapPath("~" + (vp.StartsWith("/") ? vp : "/" + vp)));

            if (string.IsNullOrWhiteSpace(physicalPath) || !System.IO.File.Exists(physicalPath))
                return HttpNotFound();

            var extension = Path.GetExtension(physicalPath).ToLowerInvariant();
            var allowedImageExtensions = new[] { ".jpg", ".jpeg", ".png", ".gif", ".bmp", ".tif", ".tiff", ".webp" };
            if (!allowedImageExtensions.Contains(extension))
                return HttpNotFound();

            // Inspection uploads may contain passport/person data; never cache or expose them anonymously.
            Response.Cache.SetCacheability(System.Web.HttpCacheability.NoCache);
            Response.Cache.SetNoStore();
            return File(physicalPath, UploadStorage.GetContentType(physicalPath));
        }
    }
}
