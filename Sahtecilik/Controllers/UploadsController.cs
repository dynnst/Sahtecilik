using System.IO;
using System.Web.Mvc;
using Sahtecilik.Services;

namespace Sahtecilik.Controllers
{
    [Authorize]
    public class UploadsController : Controller
    {
        public ActionResult File(string pathInfo)
        {
            if (string.IsNullOrWhiteSpace(pathInfo))
                return HttpNotFound();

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
