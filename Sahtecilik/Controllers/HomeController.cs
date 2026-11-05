using System;
using System.Collections.Generic;
using System.Data.Entity;
using System.Linq;
using System.Web.Mvc;
using Sahtecilik.Data;
using Sahtecilik.Infrastructure;
using Sahtecilik.Models;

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
