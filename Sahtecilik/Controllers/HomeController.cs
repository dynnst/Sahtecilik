using System;
using System.Collections.Generic;
using System.Data.Entity;
using System.Linq;
using System.Web.Mvc;
using Sahtecilik.Data;
using Sahtecilik.Infrastructure;
using Sahtecilik.Helpers;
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
                var visibleReferences = db.ReferenceDocuments
                    .Include(r => r.Regions)
                    .OrderByDescending(r => r.CreatedAt)
                    .ToList()
                    .Where(CanViewReference)
                    .ToList();

                ViewBag.RecentReferences = visibleReferences.Take(6).ToList();
                ViewBag.TotalReferencesCount = visibleReferences.Count;
            }
            catch
            {
                ViewBag.RecentReferences = new List<ReferenceDocument>();
                ViewBag.TotalReferencesCount = 0;
            }

            ViewBag.HomeSlides = LoadPublishedSlides();
            return View();
        }

        [AllowAnonymous]
        public ActionResult News(int id)
        {
            try
            {
                Db.EnsureHomeSlides();
                var slide = Db.HomeSlides.FirstOrDefault(s => s.Id == id && s.IsPublished);
                if (slide == null)
                    return HttpNotFound();
                return View(slide);
            }
            catch
            {
                return HttpNotFound();
            }
        }

        [AllowAnonymous]
        public ActionResult SlideImage(int id)
        {
            try
            {
                Db.EnsureHomeSlides();
                var slide = Db.HomeSlides.FirstOrDefault(s => s.Id == id);
                if (slide == null || string.IsNullOrWhiteSpace(slide.ImagePath))
                    return HttpNotFound();
                if (!slide.IsPublished && !(User.Identity.IsAuthenticated && User.IsInRole(AppRoles.Admin)))
                    return HttpNotFound();

                var physicalPath = UploadStorage.TryMapUploadsVirtualPath(
                    slide.ImagePath,
                    vp => Server.MapPath("~" + (vp.StartsWith("/") ? vp : "/" + vp)));

                if (string.IsNullOrWhiteSpace(physicalPath))
                    return HttpNotFound();

                Response.Cache.SetCacheability(System.Web.HttpCacheability.Public);
                Response.Cache.SetMaxAge(TimeSpan.FromHours(6));
                return File(physicalPath, UploadStorage.GetContentType(physicalPath));
            }
            catch
            {
                return HttpNotFound();
            }
        }

        private List<HomeSlide> LoadPublishedSlides()
        {
            try
            {
                Db.EnsureHomeSlides();
                return Db.HomeSlides
                    .Where(s => s.IsPublished)
                    .OrderBy(s => s.SortOrder)
                    .ThenByDescending(s => s.PublishedAt)
                    .Take(8)
                    .ToList();
            }
            catch
            {
                return new List<HomeSlide>();
            }
        }

        /// <summary>
        /// Ana sayfa vitrin kartları için referans kapak/görsel önizlemesi sunar.
        /// Sunucu ortamında IIS statik dosya ve dış depolama çakışmalarını aşarak
        /// resmi UploadStorage üzerinden (yerel Uploads, dış depolama veya alternatif yollar)
        /// doğrudan bulur ve önbellek dostu image/jpeg olarak tarayıcıya basar.
        /// </summary>
        [Authorize(Roles = "Admin,Teacher,Student")]
        public ActionResult ReferenceThumbnail(int id)
        {
            try
            {
                var doc = Db.ReferenceDocuments.FirstOrDefault(d => d.Id == id);
                if (doc == null || !CanViewReference(doc) || string.IsNullOrWhiteSpace(doc.VisibleImagePath))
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

                Response.Cache.SetCacheability(System.Web.HttpCacheability.Private);
                Response.Cache.SetNoStore();
                return File(physicalPath, UploadStorage.GetContentType(physicalPath));
            }
            catch
            {
                return HttpNotFound();
            }
        }

        private string CurrentUserSicil => User?.Identity?.Name ?? string.Empty;
        private string CurrentUserFullName => (Session?["UserFullName"] ?? CurrentUserSicil ?? "Sistem").ToString();
        private string CurrentUserGate
        {
            get
            {
                var gate = Session?["UserGate"] as string;
                if (string.IsNullOrWhiteSpace(gate) && !string.IsNullOrWhiteSpace(CurrentUserSicil))
                {
                    gate = UserRoleHelper.GetUserGateBySicil(CurrentUserSicil);
                    if (Session != null && !string.IsNullOrWhiteSpace(gate))
                        Session["UserGate"] = gate;
                }
                return gate ?? string.Empty;
            }
        }

        private bool CanViewReference(ReferenceDocument doc)
        {
            return User?.Identity?.IsAuthenticated == true
                && ReferenceDocumentAccessHelper.CanUserViewDocument(
                    doc, User, CurrentUserFullName, CurrentUserSicil, CurrentUserGate);
        }

        private bool CanAccessInspection(InspectionCase inspection)
        {
            if (inspection == null) return false;
            if (User.IsInRole(AppRoles.Admin)) return true;

            // Öncelikle ID (sicil) bazlı kontrol — en güvenilir yöntem
            if (!string.IsNullOrWhiteSpace(inspection.OperatorSicil))
                return string.Equals(inspection.OperatorSicil, CurrentUserSicil, StringComparison.OrdinalIgnoreCase);

            // Geriye dönük uyumluluk: eski kayıtlarda OperatorSicil boş olabilir
            return string.Equals(inspection.OperatorName, CurrentUserFullName, StringComparison.OrdinalIgnoreCase)
                || string.Equals(inspection.OperatorName, CurrentUserSicil, StringComparison.OrdinalIgnoreCase);
        }

        [Authorize]
        public ActionResult Dashboard()
        {
            var db = Db;

            try
            {
                var isAdmin = User.IsInRole(AppRoles.Admin);
                var currentSicil = CurrentUserSicil;
                var currentFullName = CurrentUserFullName;

                // İnceleme sorgusu: Admin tümünü, normal personel ise sadece kendi yaptıklarını görür
                var casesQuery = db.InspectionCases.Include(i => i.ReferenceDocument);

                IQueryable<InspectionCase> filteredCases;
                if (isAdmin)
                {
                    filteredCases = casesQuery;
                }
                else
                {
                    filteredCases = casesQuery.Where(i =>
                        (!string.IsNullOrEmpty(i.OperatorSicil) && i.OperatorSicil == currentSicil) ||
                        (string.IsNullOrEmpty(i.OperatorSicil) && (i.OperatorName == currentFullName || i.OperatorName == currentSicil)));
                }

                // İstatistik veri sayıları (yetkiye göre)
                ViewBag.TotalReferences = db.ReferenceDocuments != null ? db.ReferenceDocuments.Count() : 0;
                ViewBag.TotalInspections = filteredCases.Count();
                ViewBag.Approved     = filteredCases.Count(i => i.Decision == InspectionDecision.Approved);
                ViewBag.Suspicious   = filteredCases.Count(i => i.Decision == InspectionDecision.Suspicious);
                ViewBag.ManualReview = filteredCases.Count(i => i.Decision == InspectionDecision.ManualReview);
                ViewBag.Pending      = filteredCases.Count(i => i.Decision == null);

                // Son 10 inceleme (yetkiye göre)
                ViewBag.RecentCases = filteredCases
                    .OrderByDescending(i => i.InspectedAt)
                    .Take(10)
                    .ToList();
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
