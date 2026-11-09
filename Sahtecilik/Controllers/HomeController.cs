using System;
using System.Collections.Generic;
using System.Data.Entity;
using System.Linq;
using System.Web.Mvc;
using Sahtecilik.Data;
using Sahtecilik.Infrastructure;
using Sahtecilik.Models;
using Sahtecilik.Services;

namespace Sahtecilik.Controllers
{
    public class HomeController : Controller
    {
        private AppDbContext _context;
        private AppDbContext Db => _context ?? (_context = new AppDbContext());

        public HomeController()
        {
            _context = new AppDbContext();
        }

        // DI container için
        public HomeController(AppDbContext context)
        {
            _context = context ?? new AppDbContext();
        }

        protected override void Dispose(bool disposing)
        {
            if (disposing)
                _context?.Dispose();
            base.Dispose(disposing);
        }

        [AllowAnonymous]
        public ActionResult Index()
        {
            try
            {
                var db = Db;
                var recentRefs = db.ReferenceDocuments
                    .Include(r => r.Regions)
                    .OrderByDescending(r => r.CreatedAt)
                    .Take(6)
                    .ToList();

                ViewBag.RecentReferences = recentRefs;
                ViewBag.TotalReferencesCount = db.ReferenceDocuments.Count();
            }
            catch
            {
                ViewBag.RecentReferences = new List<ReferenceDocument>();
                ViewBag.TotalReferencesCount = 0;
            }

            return View();
        }

        /// <summary>
        /// Ana sayfa vitrin kartları için referans kapak/görsel önizlemesi sunar.
        /// Sunucu ortamında IIS statik dosya ve dış depolama çakışmalarını aşarak
        /// resmi UploadStorage üzerinden (yerel Uploads, dış depolama veya alternatif yollar)
        /// doğrudan bulur ve önbellek dostu image/jpeg olarak tarayıcıya basar.
        /// </summary>
        [AllowAnonymous]
        [OutputCache(Duration = 3600, VaryByParam = "id")]
        public ActionResult ReferenceThumbnail(int id)
        {
            try
            {
                var doc = Db.ReferenceDocuments.FirstOrDefault(d => d.Id == id);
                if (doc == null || string.IsNullOrWhiteSpace(doc.VisibleImagePath))
                    return HttpNotFound();

                var virtualPath = doc.VisibleImagePath.Trim();
                var physicalPath = UploadStorage.TryMapUploadsVirtualPath(
                    virtualPath,
                    vp => Server.MapPath("~" + (vp.StartsWith("/") ? vp : "/" + vp)));

                // Doğrudan dosya adı ile de arayalım (fallback)
                if (string.IsNullOrWhiteSpace(physicalPath) || !System.IO.File.Exists(physicalPath))
                {
                    var fileName = System.IO.Path.GetFileName(virtualPath);
                    var candidate = UploadStorage.TryMapUploadsVirtualPath(
                        "/Uploads/References/" + fileName,
                        vp => Server.MapPath("~" + (vp.StartsWith("/") ? vp : "/" + vp)));
                    if (!string.IsNullOrWhiteSpace(candidate) && System.IO.File.Exists(candidate))
                    {
                        physicalPath = candidate;
                    }
                }

                if (string.IsNullOrWhiteSpace(physicalPath) || !System.IO.File.Exists(physicalPath))
                    return HttpNotFound();

                Response.Cache.SetCacheability(System.Web.HttpCacheability.Public);
                Response.Cache.SetMaxAge(TimeSpan.FromHours(12));
                return File(physicalPath, UploadStorage.GetContentType(physicalPath));
            }
            catch
            {
                return HttpNotFound();
            }
        }

        [Authorize]
        public ActionResult Dashboard()
        {
            var db = Db;

            try
            {
                // İstatistik veri sayıları çekiliyor
                ViewBag.TotalReferences = db.ReferenceDocuments != null ? db.ReferenceDocuments.Count() : 0;
                ViewBag.TotalInspections = db.InspectionCases != null ? db.InspectionCases.Count() : 0;
                ViewBag.Approved     = db.InspectionCases != null ? db.InspectionCases.Count(i => i.Decision == InspectionDecision.Approved) : 0;
                ViewBag.Suspicious   = db.InspectionCases != null ? db.InspectionCases.Count(i => i.Decision == InspectionDecision.Suspicious) : 0;
                ViewBag.ManualReview = db.InspectionCases != null ? db.InspectionCases.Count(i => i.Decision == InspectionDecision.ManualReview) : 0;
                ViewBag.Pending      = db.InspectionCases != null ? db.InspectionCases.Count(i => i.Decision == null) : 0;

                // Son 5 inceleme ilişkili tablosuyla birlikte belleğe çekiliyor
                ViewBag.RecentCases = db.InspectionCases != null
                    ? db.InspectionCases
                        .Include(i => i.ReferenceDocument)
                        .OrderByDescending(i => i.InspectedAt)
                        .Take(5)
                        .ToList()
                    : new List<InspectionCase>();
            }
            catch (Exception ex)
            {
                ViewBag.DbWarning = "Veritabanı istatistikleri alınırken bir durum oluştu: " + ex.Message;
                ViewBag.TotalReferences = 0;
                ViewBag.TotalInspections = 0;
                ViewBag.Approved = 0;
                ViewBag.Suspicious = 0;
                ViewBag.ManualReview = 0;
                ViewBag.Pending = 0;
                ViewBag.RecentCases = new List<InspectionCase>();
            }

            return View();
        }

        [AllowAnonymous]
        public ActionResult Error()
        {
            Response.StatusCode = 500;
            var ex = HttpContext.Items["LastError"] as Exception ?? Server.GetLastError();
            if (ex != null)
            {
                ViewBag.ErrorMessage = ex.Message;
                ViewBag.ErrorDetails = ex.ToString();
            }
            return View("~/Views/Shared/Error.cshtml");
        }

        [AllowAnonymous]
        public ActionResult NotFound()
        {
            Response.StatusCode = 404;
            return View("~/Views/Shared/NotFound.cshtml");
        }

        [AllowAnonymous]
        public ActionResult Unauthorized()
        {
            Response.StatusCode = 403;
            return View("~/Views/Shared/Unauthorized.cshtml");
        }
    }
}
