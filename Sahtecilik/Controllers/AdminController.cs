using System;
using System.Globalization;
using System.IO;
using System.Linq;
using System.Web;
using System.Web.Mvc;
using Sahtecilik.Data;
using Sahtecilik.Helpers;
using Sahtecilik.Infrastructure;
using Sahtecilik.Models;
using Sahtecilik.Services;
using Sahtecilik.ViewModels;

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

        public ActionResult Slides()
        {
            using (var db = new AppDbContext())
            {
                db.EnsureHomeSlides();
                var slides = db.HomeSlides
                    .OrderBy(s => s.SortOrder)
                    .ThenByDescending(s => s.PublishedAt)
                    .ToList();
                return View(slides);
            }
        }

        public ActionResult SlideCreate()
        {
            return View("SlideForm", new HomeSlideForm
            {
                IsPublished = true,
                PublishedAt = DateTime.Now,
                SortOrder = 1
            });
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult SlideCreate(HomeSlideForm form)
        {
            ValidateSlide(form);
            if (!ModelState.IsValid)
                return View("SlideForm", form);

            using (var db = new AppDbContext())
            {
                db.EnsureHomeSlides();
                var slide = new HomeSlide { CreatedAt = DateTime.Now };
                ApplySlide(form, slide);
                db.HomeSlides.Add(slide);
                db.SaveChanges();
            }

            return RedirectToAction("Slides");
        }

        public ActionResult SlideEdit(int id)
        {
            using (var db = new AppDbContext())
            {
                db.EnsureHomeSlides();
                var slide = db.HomeSlides.FirstOrDefault(s => s.Id == id);
                if (slide == null) return HttpNotFound();
                return View("SlideForm", ToForm(slide));
            }
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult SlideEdit(HomeSlideForm form)
        {
            ValidateSlide(form);
            if (!ModelState.IsValid)
                return View("SlideForm", form);

            using (var db = new AppDbContext())
            {
                db.EnsureHomeSlides();
                var slide = db.HomeSlides.FirstOrDefault(s => s.Id == form.Id);
                if (slide == null) return HttpNotFound();
                ApplySlide(form, slide);
                db.SaveChanges();
            }

            return RedirectToAction("Slides");
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult SlideDelete(int id)
        {
            using (var db = new AppDbContext())
            {
                db.EnsureHomeSlides();
                var slide = db.HomeSlides.FirstOrDefault(s => s.Id == id);
                if (slide != null)
                {
                    DeleteSlideImage(slide.ImagePath);
                    db.HomeSlides.Remove(slide);
                    db.SaveChanges();
                }
            }

            return RedirectToAction("Slides");
        }

        private static HomeSlideForm ToForm(HomeSlide slide)
        {
            return new HomeSlideForm
            {
                Id = slide.Id,
                Title = slide.Title,
                Summary = slide.Summary,
                Body = slide.Body,
                LinkUrl = slide.LinkUrl,
                IsPublished = slide.IsPublished,
                SortOrder = slide.SortOrder,
                PublishedAt = slide.PublishedAt,
                ExistingImagePath = slide.ImagePath
            };
        }

        private void ValidateSlide(HomeSlideForm form)
        {
            if (form == null) return;

            var rawDate = Request.Form["PublishedAt"];
            DateTime parsedDate;
            if (!string.IsNullOrWhiteSpace(rawDate) &&
                DateTime.TryParseExact(rawDate, new[] { "yyyy-MM-ddTHH:mm", "yyyy-MM-ddTHH:mm:ss" }, CultureInfo.InvariantCulture, DateTimeStyles.None, out parsedDate))
            {
                form.PublishedAt = parsedDate;
                ModelState.Remove("PublishedAt");
            }

            if (!string.IsNullOrWhiteSpace(form.LinkUrl))
            {
                form.LinkUrl = form.LinkUrl.Trim();
                if (!IsSafeLink(form.LinkUrl))
                    ModelState.AddModelError("LinkUrl", "Bağlantı site içi bir yol ya da http/https adresi olmalı.");
            }

            var file = form.ImageFile;
            if (file != null && file.ContentLength > 0)
            {
                var ext = Path.GetExtension(file.FileName ?? string.Empty).ToLowerInvariant();
                if (ext != ".jpg" && ext != ".jpeg" && ext != ".png" && ext != ".gif")
                    ModelState.AddModelError("ImageFile", "Görsel jpg, png veya gif olmalı.");
                else if (file.ContentLength > 4 * 1024 * 1024)
                    ModelState.AddModelError("ImageFile", "Görsel 4 MB sınırını aşıyor.");
            }
        }

        private void ApplySlide(HomeSlideForm form, HomeSlide slide)
        {
            slide.Title = form.Title.Trim();
            slide.Summary = form.Summary.Trim();
            slide.Body = string.IsNullOrWhiteSpace(form.Body) ? null : form.Body.Trim();
            slide.LinkUrl = string.IsNullOrWhiteSpace(form.LinkUrl) ? null : form.LinkUrl.Trim();
            slide.IsPublished = form.IsPublished;
            slide.SortOrder = form.SortOrder;
            slide.PublishedAt = form.PublishedAt;
            if (string.IsNullOrWhiteSpace(slide.CreatedBy))
                slide.CreatedBy = CurrentEditorName();

            var file = form.ImageFile;
            if (file != null && file.ContentLength > 0)
            {
                var previous = slide.ImagePath;
                slide.ImagePath = SaveSlideImage(file);
                DeleteSlideImage(previous);
            }
            else if (form.RemoveImage)
            {
                DeleteSlideImage(slide.ImagePath);
                slide.ImagePath = null;
            }
        }

        private static string CurrentEditorName()
        {
            var sessionName = System.Web.HttpContext.Current?.Session?["UserFullName"] as string;
            if (!string.IsNullOrWhiteSpace(sessionName)) return sessionName.Trim();
            var identity = System.Web.HttpContext.Current?.User?.Identity?.Name;
            return string.IsNullOrWhiteSpace(identity) ? "Yönetici" : identity;
        }

        private static string SaveSlideImage(HttpPostedFileBase file)
        {
            var ext = Path.GetExtension(file.FileName).ToLowerInvariant();
            var name = Guid.NewGuid().ToString("N") + ext;
            var dir = UploadStorage.GetUploadDirectory("News");
            file.SaveAs(Path.Combine(dir, name));
            return UploadStorage.ToUploadsVirtualPath("News", name);
        }

        private static void DeleteSlideImage(string virtualPath)
        {
            if (string.IsNullOrWhiteSpace(virtualPath)) return;
            try
            {
                var path = UploadStorage.MapUploadsVirtualPath(virtualPath);
                if (!string.IsNullOrWhiteSpace(path) && System.IO.File.Exists(path))
                    System.IO.File.Delete(path);
            }
            catch
            {
            }
        }

        private static bool IsSafeLink(string url)
        {
            if (url.StartsWith("/") && !url.StartsWith("//") && !url.StartsWith("/\\"))
                return true;

            Uri uri;
            return Uri.TryCreate(url, UriKind.Absolute, out uri)
                && (uri.Scheme == Uri.UriSchemeHttp || uri.Scheme == Uri.UriSchemeHttps);
        }
    }
}
