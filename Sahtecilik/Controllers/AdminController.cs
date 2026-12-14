using System;
using System.Linq;
using System.Web.Mvc;
using Sahtecilik.Data;
using Sahtecilik.Helpers;
using Sahtecilik.Infrastructure;
using Sahtecilik.Models;

namespace Sahtecilik.Controllers
{
    /// <summary>
    /// Admin tarafından sistem istatistiklerini ve kullanıcı bilgilerini görüntülemek için
    /// </summary>
    [Authorize(Roles = AppRoles.Admin)]
    public class AdminController : Controller
    {
        public ActionResult DocumentNavigation()
        {
            using (var db = new AppDbContext())
            {
                var logs = db.DocumentNavigationLogs.OrderByDescending(x => x.OccurredAtUtc).Take(500).ToList();
                return View(logs);
            }
        }

        public ActionResult AuditLogs(int? inspectionId = null, string sicil = null)
        {
            using (var db = new AppDbContext())
            {
                var query = db.ForensicAuditLogs.AsQueryable();
                if (inspectionId.HasValue && inspectionId.Value > 0)
                    query = query.Where(x => x.InspectionId == inspectionId.Value);
                if (!string.IsNullOrWhiteSpace(sicil))
                {
                    var s = sicil.Trim();
                    query = query.Where(x => x.UserSicil == s);
                }

                ViewBag.FilterInspectionId = inspectionId;
                ViewBag.FilterSicil = sicil;
                var logs = query.OrderByDescending(x => x.OccurredAtUtc).Take(500).ToList();
                return View(logs);
            }
        }

        // GET: Admin/Dashboard
        public ActionResult Dashboard()
        {
            var (adminCount, teacherCount, studentCount) = UserRoleHelper.GetUserCountByRole();
            
            ViewBag.AdminCount = adminCount;
            ViewBag.TeacherCount = teacherCount;
            ViewBag.StudentCount = studentCount;
            ViewBag.TotalUsers = UserRoleHelper.GetTotalUserCount();

            return View();
        }

        // GET: Admin/CheckUserRole
        public ActionResult CheckUserRole(string sicil = "")
        {
            if (string.IsNullOrEmpty(sicil))
                return View();

            if (!UserRoleHelper.UserExists(sicil))
            {
                ViewBag.ErrorMessage = $"Sicil {sicil} sistemde bulunamadı!";
                return View();
            }

            var (fullName, role, isActive, lastLogin) = UserRoleHelper.GetUserInfoBySicil(sicil);

            ViewBag.Sicil = sicil;
            ViewBag.FullName = fullName;
            ViewBag.Role = role;
            ViewBag.IsActive = isActive;
            ViewBag.LastLogin = lastLogin;
            ViewBag.RoleDescription = UserRoleHelper.GetRoleDescription(role);

            return View();
        }

        // GET: Admin/UserQuickCheck
        [HttpGet]
        public ActionResult UserQuickCheck(string sicil)
        {
            if (string.IsNullOrEmpty(sicil))
                return Json(new { success = false, message = "Sicil numarası boş" }, JsonRequestBehavior.AllowGet);

            if (!UserRoleHelper.UserExists(sicil))
                return Json(new { success = false, message = $"Sicil {sicil} sistemde bulunamadı" }, JsonRequestBehavior.AllowGet);

            var (fullName, role, isActive, lastLogin) = UserRoleHelper.GetUserInfoBySicil(sicil);

            return Json(new
            {
                success = true,
                sicil = sicil,
                fullName = fullName,
                role = role,
                isActive = isActive,
                lastLogin = lastLogin?.ToString("dd.MM.yyyy HH:mm:ss"),
                roleDescription = UserRoleHelper.GetRoleDescription(role),
                permissions = new
                {
                    createDocument = role == AppRoles.Admin || role == AppRoles.Teacher,
                    editAllDocuments = role == AppRoles.Admin,
                    editOwnDocuments = role == AppRoles.Teacher,
                    deleteAllDocuments = role == AppRoles.Admin,
                    deleteOwnDocuments = role == AppRoles.Teacher,
                    addRegions = role == AppRoles.Admin || role == AppRoles.Teacher,
                    viewDetails = true
                }
            }, JsonRequestBehavior.AllowGet);
        }
    }
}
