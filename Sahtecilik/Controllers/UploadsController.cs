using System;
using System.IO;
using System.Linq;
using System.Web.Mvc;
using Sahtecilik.Services;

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
            var physicalPath = UploadStorage.TryMapUploadsVirtualPath(
                virtualPath,
                vp => Server.MapPath("~" + (vp.StartsWith("/") ? vp : "/" + vp)));

            if (string.IsNullOrWhiteSpace(physicalPath) || !System.IO.File.Exists(physicalPath))
                return HttpNotFound();

            // Inspection uploads may contain passport/person data; never cache or expose them anonymously.
            Response.Cache.SetCacheability(System.Web.HttpCacheability.NoCache);
            Response.Cache.SetNoStore();
            return File(physicalPath, UploadStorage.GetContentType(physicalPath));
        }
    }
}
