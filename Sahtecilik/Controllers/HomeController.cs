using System.Data.Entity; // .Include metodu için gerekli
using System.Linq;
using System.Web.Mvc;
using Sahtecilik.Data;
using Sahtecilik.Models;

namespace Sahtecilik.Controllers
{
    public class HomeController : Controller
    {
        private readonly AppDbContext _context = new AppDbContext();

        [AllowAnonymous]
        public ActionResult Index()
        {
            return View();
        }

        [Authorize]
        public ActionResult Dashboard()
        {
            // İstatistik veri sayıları çekiliyor
            ViewBag.TotalReferences = _context.ReferenceDocuments.Count();
            ViewBag.TotalInspections = _context.InspectionCases.Count();
            ViewBag.Approved = _context.InspectionCases.Count(i => i.Decision == InspectionDecision.Approved);
            ViewBag.Suspicious = _context.InspectionCases.Count(i => i.Decision == InspectionDecision.Suspicious);
            ViewBag.ManualReview = _context.InspectionCases.Count(i => i.Decision == InspectionDecision.ManualReview);
            ViewBag.Pending = _context.InspectionCases.Count(i => i.Decision == null);

            // Son 5 inceleme ilişkili tablosuyla birlikte belleğe çekiliyor (.ToList() ile)
            ViewBag.RecentCases = _context.InspectionCases
                .Include(i => i.ReferenceDocument) // String yerine daha güvenli olan Lambda kullanımı
                .OrderByDescending(i => i.InspectedAt)
                .Take(5)
                .ToList();

            return View();
        }

        // Controller kapandığında veritabanı bağlantısını güvenli bir şekilde kapatır
        protected override void Dispose(bool disposing)
        {
            if (disposing)
            {
                _context.Dispose();
            }
            base.Dispose(disposing);
        }
    }
}
