using System.IO;
using System.Web.Mvc;
using Sahtecilik.Services;

namespace Sahtecilik.Controllers
{
    public class UploadsController : Controller
    {
        [AllowAnonymous]
        public ActionResult File(string pathInfo)
        {
            if (string.IsNullOrWhiteSpace(pathInfo))
                return HttpNotFound();

            var normalizedPathInfo = pathInfo.TrimStart('/', '\\').Replace('\\', '/');
            if (normalizedPathInfo.StartsWith("References/", System.StringComparison.OrdinalIgnoreCase))
                return new HttpStatusCodeResult(403, "Referans belgeler yalnızca korumalı görüntüleyici üzerinden açılabilir.");

            var virtualPath = UploadStorage.UploadsVirtualRoot + pathInfo.TrimStart('/', '\\');
            var physicalPath = UploadStorage.TryMapUploadsVirtualPath(
                virtualPath,
                vp => Server.MapPath("~" + (vp.StartsWith("/") ? vp : "/" + vp)));

            if (string.IsNullOrWhiteSpace(physicalPath) || !System.IO.File.Exists(physicalPath))
                return HttpNotFound();

            return File(physicalPath, UploadStorage.GetContentType(physicalPath));
        }
    }
}
