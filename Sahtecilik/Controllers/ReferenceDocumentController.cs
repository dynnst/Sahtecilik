using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Net;
using System.Web;
using System.Web.Mvc;
using Newtonsoft.Json.Linq;
using Sahtecilik.Data;
using Sahtecilik.Models;
using Sahtecilik.Services;
using Sahtecilik.ViewModels;
using Sahtecilik.Helpers;
using Sahtecilik.Infrastructure;

namespace Sahtecilik.Controllers
{
    [Authorize]
    public class ReferenceDocumentController : Controller
    {
        private readonly IReferenceDocumentService _service;
        private readonly AppDbContext _dbContext;

        public ReferenceDocumentController()
        {
            _dbContext = new AppDbContext();
            _service = ServiceFactory.CreateReferenceDocumentService(_dbContext);
        }

        // DI container için
        public ReferenceDocumentController(IReferenceDocumentService service, AppDbContext dbContext)
        {
            _dbContext = dbContext ?? new AppDbContext();
            _service   = service ?? ServiceFactory.CreateReferenceDocumentService(_dbContext);
        }

        protected override void Dispose(bool disposing)
        {
            if (disposing)
                _dbContext?.Dispose();
            base.Dispose(disposing);
        }

        private bool IsAdmin   => User.IsInRole(AppRoles.Admin);
        private bool IsTeacher => User.IsInRole(AppRoles.Teacher);
        private bool IsStudent => User.IsInRole(AppRoles.Student);

        // Sicil: FormsAuth ticket'tan gelir (User.Identity.Name)
        private string CurrentUserSicil    => User?.Identity?.Name ?? (Session?["UserSicil"] as string) ?? string.Empty;
        private string CurrentUserName     => CurrentUserSicil;  // geriye dönük uyumluluk
        private string CurrentUserFullName => (Session?["UserFullName"] ?? CurrentUserSicil ?? string.Empty).ToString();

        private string CurrentUserGate
        {
            get
            {
                var gate = Session?["UserGate"] as string;
                if (string.IsNullOrWhiteSpace(gate) && !string.IsNullOrWhiteSpace(CurrentUserSicil))
                {
                    gate = UserRoleHelper.GetUserGateBySicil(CurrentUserSicil);
                    if (Session != null && !string.IsNullOrWhiteSpace(gate))
                    {
                        Session["UserGate"] = gate;
                    }
                }
                return gate ?? string.Empty;
            }
        }

        private bool CanViewDocument(ReferenceDocument doc) =>
            ReferenceDocumentAccessHelper.CanUserViewDocument(doc, User, CurrentUserFullName, CurrentUserSicil, CurrentUserGate);

        private bool CanEditDocument(ReferenceDocument doc) =>
            ReferenceDocumentAccessHelper.CanUserEditDocument(doc, User, CurrentUserFullName, CurrentUserSicil);

        [HttpPost]
        [ValidateAntiForgeryToken]
        public JsonResult TrackNavigation(int? fromDocumentId, int toDocumentId, string pagePath = null)
        {
            var toDocument = _service.GetById(toDocumentId);
            if (toDocument == null || !CanViewDocument(toDocument))
                return Json(new { success = false });

            ReferenceDocument fromDocument = null;
            if (fromDocumentId.HasValue && fromDocumentId.Value > 0)
            {
                fromDocument = _service.GetById(fromDocumentId.Value);
                if (fromDocument == null || !CanViewDocument(fromDocument))
                    fromDocument = null;
            }

            _dbContext.DocumentNavigationLogs.Add(new DocumentNavigationLog
            {
                UserSicil = CurrentUserSicil,
                UserName = CurrentUserFullName,
                FromDocumentId = fromDocument == null ? (int?)null : fromDocument.Id,
                FromDocumentTitle = fromDocument == null ? null : fromDocument.DocumentType + " - " + fromDocument.Country,
                ToDocumentId = toDocument.Id,
                ToDocumentTitle = toDocument.DocumentType + " - " + toDocument.Country,
                EventType = fromDocument == null ? "Belge Görüntüleme" : "Belge Geçişi",
                OccurredAtUtc = DateTime.UtcNow,
                PagePath = string.IsNullOrWhiteSpace(pagePath) ? "" : pagePath.Substring(0, Math.Min(300, pagePath.Length))
            });
            _dbContext.SaveChanges();

            return Json(new { success = true });
        }

        private void SaveDocumentNavigation(ReferenceDocument fromDocument, ReferenceDocument toDocument, string pagePath)
        {
            _dbContext.DocumentNavigationLogs.Add(new DocumentNavigationLog
            {
                UserSicil = CurrentUserSicil,
                UserName = CurrentUserFullName,
                FromDocumentId = fromDocument == null ? (int?)null : fromDocument.Id,
                FromDocumentTitle = fromDocument == null ? null : fromDocument.DocumentType + " - " + fromDocument.Country,
                ToDocumentId = toDocument.Id,
                ToDocumentTitle = toDocument.DocumentType + " - " + toDocument.Country,
                EventType = fromDocument == null ? "Belge Görüntüleme" : "Belge Geçişi",
                OccurredAtUtc = DateTime.UtcNow,
                PagePath = string.IsNullOrWhiteSpace(pagePath) ? "" : pagePath.Substring(0, Math.Min(300, pagePath.Length))
            });
            _dbContext.SaveChanges();
        }

        private void LogSahtecilikAktivite(string islemTipi, string ulke, int? belgeId, string belgeBaslik, string detay)
        {
            try
            {
                string sicil = CurrentUserSicil ?? "";
                string fullName = CurrentUserFullName ?? "";
                string gate = CurrentUserGate ?? "";
                string ip = Request.ServerVariables["HTTP_X_FORWARDED_FOR"] ?? Request.UserHostAddress ?? "127.0.0.1";
                string url = Request.RawUrl ?? "";

                using (var cezaDb = new CezaDbContext())
                {
                    var sql = @"
IF EXISTS (SELECT * FROM sys.tables WHERE name = 'E_SahtecilikLog')
BEGIN
    INSERT INTO E_SahtecilikLog (UserSicil, UserName, UserBorder, KaynakSayfa, IslemTipi, SecilenUlke, IncelenenBelgeId, IncelenenBelgeBaslik, IslemTarihi, IpAddress, HedefUrl, Detay)
    VALUES (@p0, @p1, @p2, 'Sahtecilik Portalı', @p3, @p4, @p5, @p6, GETDATE(), @p7, @p8, @p9)
END";
                    cezaDb.Database.ExecuteSqlCommand(sql,
                        sicil,
                        fullName,
                        gate,
                        islemTipi ?? "Belge İnceleme",
                        (object)ulke ?? DBNull.Value,
                        (object)belgeId ?? DBNull.Value,
                        (object)belgeBaslik ?? DBNull.Value,
                        ip,
                        url,
                        detay ?? ""
                    );
                }
            }
            catch { }
        }

        // GET: ReferenceDocument
        public ActionResult Index(string country = null, string q = null)
        {
            var documents = _service.GetAll().Where(CanViewDocument).ToList();
            ViewBag.SelectedCountry = country?.Trim();
            ViewBag.SearchQuery = q?.Trim();
            ViewBag.UserRole = Session["UserRole"];
            ViewBag.IsAdmin = IsAdmin;
            ViewBag.IsTeacher = IsTeacher;
            ViewBag.IsStudent = IsStudent;
            ViewBag.CurrentUserFullName = CurrentUserFullName;
            ViewBag.CurrentUserName = CurrentUserName;
            ViewBag.CurrentUserSicil = CurrentUserSicil;
            ViewBag.CurrentUserGate = CurrentUserGate;

            if (!string.IsNullOrWhiteSpace(country) || !string.IsNullOrWhiteSpace(q))
            {
                string searchDetail = "";
                if (!string.IsNullOrWhiteSpace(country)) searchDetail += $"Ülke: {country.Trim()} ";
                if (!string.IsNullOrWhiteSpace(q)) searchDetail += $"Arama: {q.Trim()}";
                LogSahtecilikAktivite("Arama & Filtreleme", country?.Trim(), null, null, searchDetail.Trim());
            }

            return View(documents);
        }

        [Authorize(Roles = "Admin,Teacher")]
        public ActionResult OfflinePackages()
        {
            ViewBag.OfflinePackageRoot = UploadStorage.GetAppDataDirectory("OfflineReferenceImages");

            var imported = _service.GetAll()
                .Where(d => !string.IsNullOrWhiteSpace(d.Description) && d.Description.Contains("Offline package:"))
                .Select(d => d.Description)
                .ToList();

            var packages = LoadOfflinePackages()
                .Select(p =>
                {
                    p.AlreadyImported = imported.Any(d => d.Contains("Offline package: " + p.PackageId));
                    return p;
                })
                .ToList();

            return View(packages);
        }

        [Authorize(Roles = "Admin,Teacher")]
        public ActionResult CreateOfflinePackage()
        {
            var vm = new OfflineReferencePackageCreateViewModel();
            vm.SourceDocumentDetailsId = GetNextOfflinePackageSourceId(vm.Source);
            return View(PrepareOfflinePackageCreateViewModel(vm));
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        [Authorize(Roles = "Admin,Teacher")]
        public ActionResult CreateOfflinePackage(OfflineReferencePackageCreateViewModel vm)
        {
            if (vm == null)
                vm = new OfflineReferencePackageCreateViewModel();

            if (string.IsNullOrWhiteSpace(vm.SourceDocumentDetailsId))
            {
                vm.SourceDocumentDetailsId = GetNextOfflinePackageSourceId(vm.Source);
                ModelState.Remove(nameof(vm.SourceDocumentDetailsId));
            }

            if (vm.AutoImages == null || !vm.AutoImages.Any(f => f != null && f.ContentLength > 0))
                vm.AutoImages = GetUploadedFiles("AutoImages").ToArray();

            var hasAutoImages = vm.AutoImages != null && vm.AutoImages.Any(f => f != null && f.ContentLength > 0);
            if (!hasAutoImages && (vm.VisibleFrontImage == null || vm.VisibleFrontImage.ContentLength == 0))
                ModelState.AddModelError(nameof(vm.AutoImages), "En az bir görsel seçin veya ön yüz VIS görselini manuel ekleyin.");

            if (!ModelState.IsValid)
            {
                PrepareOfflinePackageCreateViewModel(vm);
                return View(vm);
            }

            try
            {
                var packageId = BuildPackageId(vm.Source, vm.SourceDocumentDetailsId, vm.CountryTr, vm.DocumentTypeTr);
                var root = UploadStorage.GetAppDataDirectory("OfflineReferenceImages");
                var packageDir = Path.Combine(root, vm.Source.Trim(), packageId);
                Directory.CreateDirectory(packageDir);

                var auto = ClassifyAndSaveAutoImages(packageDir, vm.AutoImages, vm.AutoImageAssignmentsJson);

                var visibleFront = SaveOfflinePackageUpload(packageDir, vm.VisibleFrontImage, "vis_front") ?? auto.VisibleFront;
                var visibleBack = SaveOfflinePackageUpload(packageDir, vm.VisibleBackImage, "vis_back_mrz_barcode") ?? auto.VisibleBack;
                var uvFront = SaveOfflinePackageUpload(packageDir, vm.UvFrontImage, "uv_front") ?? auto.UvFront;
                var ir = SaveOfflinePackageUpload(packageDir, vm.IrImage, "ir") ?? auto.Ir;
                var watermark = SaveOfflinePackageUpload(packageDir, vm.WatermarkImage, "watermark") ?? auto.Watermark;
                var micro = SaveOfflinePackageUpload(packageDir, vm.MicroPrintImage, "microprint") ?? auto.MicroPrint;
                var detailData = SaveOfflinePackageUpload(packageDir, vm.DetailDataAreaImage, "detail_data_area") ?? auto.DetailData;
                var detailPortrait = SaveOfflinePackageUpload(packageDir, vm.DetailPortraitImage, "detail_portrait_security_pattern") ?? auto.DetailPortrait;

                if (string.IsNullOrWhiteSpace(micro) && !string.IsNullOrWhiteSpace(detailData))
                    micro = detailData;

                if (string.IsNullOrWhiteSpace(visibleFront))
                    throw new InvalidOperationException("Sistem ön yüz VIS görselini otomatik belirleyemedi. Lütfen ön yüz VIS alanını manuel doldurun.");

                WriteOfflineManifest(packageDir, packageId, vm, visibleFront, visibleBack, uvFront, ir, watermark, micro, detailData, detailPortrait);

                TempData["SuccessMessage"] = "Offline paket oluşturuldu. Artık referans belgeye aktarabilirsiniz.";
                return RedirectToAction("OfflinePackages");
            }
            catch (Exception ex)
            {
                ModelState.AddModelError(string.Empty, "Paket oluşturulamadı: " + ex.Message);
                PrepareOfflinePackageCreateViewModel(vm);
                return View(vm);
            }
        }

        [Authorize(Roles = "Admin,Teacher")]
        public JsonResult NextOfflinePackageSourceId(string source)
        {
            return Json(new { nextId = GetNextOfflinePackageSourceId(source) }, JsonRequestBehavior.AllowGet);
        }

        [Authorize(Roles = "Admin,Teacher")]
        public ActionResult OfflinePackageImage(string packageKey, string file, bool? watermark = null)
        {
            var packageDir = ResolveOfflinePackageDir(packageKey);
            if (packageDir == null || string.IsNullOrWhiteSpace(file))
                return HttpNotFound();

            var path = Path.GetFullPath(Path.Combine(packageDir, file));
            if (!path.StartsWith(Path.GetFullPath(packageDir), StringComparison.OrdinalIgnoreCase)
                || !System.IO.File.Exists(path))
                return HttpNotFound();

            var ext = Path.GetExtension(path).ToLowerInvariant();
            if (!IsAllowedImageExtension(ext))
                return HttpNotFound();

            ApplyProtectedImageHeaders();
            ProtectedReferenceImageService.LogAccess(GetWatermarkUserLabel(), "Offline Paket", file, path);

            bool canUseWatermark = IsAdmin || IsTeacher;
            bool applyWatermark = false;
            if (canUseWatermark)
            {
                if (watermark.HasValue) applyWatermark = watermark.Value;
                else if (Session != null && Session["ShowWatermarkOnImages"] != null) applyWatermark = (bool)Session["ShowWatermarkOnImages"];
            }

            var bytes = applyWatermark
                ? ProtectedReferenceImageService.BuildWatermarkedJpeg(
                    path,
                    GetWatermarkUserLabel(),
                    "Offline Paket",
                    file)
                : ProtectedReferenceImageService.BuildCleanJpeg(path);

            return File(bytes, "image/jpeg");
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        [Authorize(Roles = "Admin,Teacher")]
        public ActionResult ImportOfflinePackage(string packageKey)
        {
            var packageDir = ResolveOfflinePackageDir(packageKey);
            if (packageDir == null)
            {
                TempData["ErrorMessage"] = "Offline paket bulunamadı veya güvenli klasör dışında.";
                return RedirectToAction("OfflinePackages");
            }

            var manifestPath = Path.Combine(packageDir, "manifest.json");
            if (!System.IO.File.Exists(manifestPath))
            {
                TempData["ErrorMessage"] = "Manifest dosyası bulunamadı.";
                return RedirectToAction("OfflinePackages");
            }

            var json = JObject.Parse(System.IO.File.ReadAllText(manifestPath, System.Text.Encoding.UTF8));
            var packageId = (string)json["packageId"] ?? packageKey;
            var doc = new ReferenceDocument
            {
                DocumentType = (string)json["documentTypeTr"] ?? (string)json["documentType"] ?? "Offline Referans Belge",
                Country = (string)json["countryTr"] ?? (string)json["country"] ?? "Bilinmiyor",
                Description = BuildOfflineDescription(json),
                CreatedBy = CurrentUserFullName,
                CreatedAt = DateTime.Now,
                VisibleImagePath = CopyOfflinePackageImage(packageDir, ResolveManifestImage(json, "visibleImage", "visible_front"), "visible"),
                UvImagePath = CopyOfflinePackageImage(packageDir, ResolveManifestImage(json, "uvImage", "uv_front"), "uv"),
                IrImagePath = CopyOfflinePackageImage(packageDir, ResolveManifestImage(json, "irImage", "ir"), "ir"),
                WatermarkImagePath = CopyOfflinePackageImage(packageDir, ResolveManifestImage(json, "watermarkImage", "watermark"), "watermark"),
                MicroPrintImagePath = CopyOfflinePackageImage(packageDir, ResolveManifestImage(json, "microPrintImage", "microprint"), "microprint")
            };

            if (doc.VisibleImagePath == null && doc.UvImagePath == null && doc.IrImagePath == null
                && doc.WatermarkImagePath == null && doc.MicroPrintImagePath == null)
            {
                TempData["ErrorMessage"] = "Pakette referans belgeye aktarılacak görsel bulunamadı.";
                return RedirectToAction("OfflinePackages");
            }

            _service.Create(doc);

            ImportOfflineManifestRegions(json, doc.Id);
            ImportOfflineManifestAdditionalImages(json, packageDir, doc.Id);
            TempData["SuccessMessage"] = $"Offline paket referans belgeye aktarıldı: {packageId}";
            return RedirectToAction("Details", new { id = doc.Id });
        }

        [Authorize(Roles = "Admin,Teacher")]
        public ActionResult EditOfflinePackage(string packageKey)
        {
            var vm = LoadOfflinePackageEditViewModel(packageKey);
            if (vm == null)
                return HttpNotFound();

            return View(PrepareOfflinePackageEditViewModel(vm));
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        [Authorize(Roles = "Admin,Teacher")]
        public ActionResult EditOfflinePackage(OfflineReferencePackageEditViewModel vm)
        {
            if (vm == null || string.IsNullOrWhiteSpace(vm.PackageKey))
                return HttpNotFound();

            var packageDir = ResolveOfflinePackageDir(vm.PackageKey);
            if (packageDir == null)
                return HttpNotFound();

            if (!ModelState.IsValid)
                return View(PrepareOfflinePackageEditViewModel(ReloadOfflinePackageEditViewModel(vm)));

            try
            {
                var current = LoadOfflinePackageEditViewModel(vm.PackageKey);
                if (current == null)
                    return HttpNotFound();

                var visibleFront = SaveOfflinePackageUpload(packageDir, vm.VisibleFrontImage, "vis_front") ?? current.VisibleFrontFile;
                var visibleBack = SaveOfflinePackageUpload(packageDir, vm.VisibleBackImage, "vis_back_mrz_barcode") ?? current.VisibleBackFile;
                var uvFront = SaveOfflinePackageUpload(packageDir, vm.UvFrontImage, "uv_front") ?? current.UvFrontFile;
                var ir = SaveOfflinePackageUpload(packageDir, vm.IrImage, "ir") ?? current.IrFile;
                var watermark = SaveOfflinePackageUpload(packageDir, vm.WatermarkImage, "watermark") ?? current.WatermarkFile;
                var micro = SaveOfflinePackageUpload(packageDir, vm.MicroPrintImage, "microprint") ?? current.MicroPrintFile;
                var detailData = SaveOfflinePackageUpload(packageDir, vm.DetailDataAreaImage, "detail_data_area");
                var detailPortrait = SaveOfflinePackageUpload(packageDir, vm.DetailPortraitImage, "detail_portrait_security_pattern");

                if (string.IsNullOrWhiteSpace(micro) && !string.IsNullOrWhiteSpace(detailData))
                    micro = detailData;

                if (string.IsNullOrWhiteSpace(visibleFront))
                {
                    ModelState.AddModelError(string.Empty, "Ön yüz VIS görseli olmadan paket kaydedilemez.");
                    return View(PrepareOfflinePackageEditViewModel(ReloadOfflinePackageEditViewModel(vm)));
                }

                WriteOfflineManifest(
                    packageDir,
                    string.IsNullOrWhiteSpace(vm.PackageId) ? current.PackageId : vm.PackageId,
                    new OfflineReferencePackageCreateViewModel
                    {
                        Source = vm.Source,
                        SourceDocumentDetailsId = vm.SourceDocumentDetailsId,
                        CountryTr = vm.CountryTr,
                        DocumentTypeTr = vm.DocumentTypeTr,
                        Note = vm.Note
                    },
                    visibleFront,
                    visibleBack,
                    uvFront,
                    ir,
                    watermark,
                    micro,
                    detailData,
                    detailPortrait);

                TempData["SuccessMessage"] = "Offline paket güncellendi.";
                return RedirectToAction("OfflinePackages");
            }
            catch (Exception ex)
            {
                ModelState.AddModelError(string.Empty, "Paket güncellenemedi: " + ex.Message);
                return View(PrepareOfflinePackageEditViewModel(ReloadOfflinePackageEditViewModel(vm)));
            }
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        [Authorize(Roles = "Admin,Teacher")]
        public ActionResult DeleteOfflinePackage(string packageKey)
        {
            var packageDir = ResolveOfflinePackageDir(packageKey);
            if (packageDir == null)
            {
                TempData["ErrorMessage"] = "Silinecek offline paket bulunamadı.";
                return RedirectToAction("OfflinePackages");
            }

            try
            {
                Directory.Delete(packageDir, true);
                TempData["SuccessMessage"] = "Offline paket silindi.";
            }
            catch (Exception ex)
            {
                TempData["ErrorMessage"] = "Offline paket silinemedi: " + ex.Message;
            }

            return RedirectToAction("OfflinePackages");
        }

        // GET: ReferenceDocument/Details/5
        [Authorize(Roles = "Admin,Teacher,Student")]
        public ActionResult Details(int? id)
        {
            if (!id.HasValue || id.Value <= 0)
            {
                var latest = _service.GetAll().Where(CanViewDocument).OrderByDescending(d => d.Id).FirstOrDefault();
                if (latest != null)
                    return RedirectToAction("Details", new { id = latest.Id });

                return RedirectToAction("Index");
            }

            var doc = _service.GetByIdWithRegions(id.Value);
            if (doc == null) return HttpNotFound();

            if (!CanViewDocument(doc))
            {
                TempData["ErrorMessage"] = "Bu referans belgeyi görüntüleme yetkiniz bulunmamaktadır.";
                return RedirectToAction("Index");
            }

            RepairOfflineImportImages(doc);

            // Belge listesinden Detay, Önceki/Sonraki veya doğrudan detay bağlantısıyla gelindiğinde kaydet.
            var previousNavigation = _dbContext.DocumentNavigationLogs
                .Where(x => x.UserSicil == CurrentUserSicil)
                .OrderByDescending(x => x.OccurredAtUtc)
                .FirstOrDefault();
            ReferenceDocument previousDocument = null;
            if (previousNavigation != null && previousNavigation.ToDocumentId != doc.Id)
            {
                var candidate = _service.GetById(previousNavigation.ToDocumentId);
                if (candidate != null && CanViewDocument(candidate)) previousDocument = candidate;
            }
            SaveDocumentNavigation(previousDocument, doc, Request.Url != null ? Request.Url.AbsolutePath : "");

            // Güvenlik & Denetim Logu
            string docTitle = $"{doc.Country} - {doc.DocumentType}" + (!string.IsNullOrWhiteSpace(doc.Description) ? $" ({doc.Description})" : "");
            LogSahtecilikAktivite("Belge İnceleme", doc.Country, doc.Id, docTitle, $"{doc.Country} {doc.DocumentType} referans belgesi incelendi.");

            var allDocs = _service.GetAll().Where(CanViewDocument).OrderBy(d => d.Id).ToList();
            var prevDoc = allDocs.LastOrDefault(d => d.Id < doc.Id);
            var nextDoc = allDocs.FirstOrDefault(d => d.Id > doc.Id);
            ViewBag.PrevDocId = prevDoc != null ? (int?)prevDoc.Id : null;
            ViewBag.NextDocId = nextDoc != null ? (int?)nextDoc.Id : null;
            ViewBag.PrevDocTitle = prevDoc != null ? ($"{prevDoc.Country} - {prevDoc.DocumentType}") : null;
            ViewBag.NextDocTitle = nextDoc != null ? ($"{nextDoc.Country} - {nextDoc.DocumentType}") : null;

            var vm = new ReferenceDocumentDetailsViewModel
            {
                Document = doc,
                Regions = doc.Regions,
                CanEdit = CanEditDocument(doc),
                IsStudent = IsStudent,
                SharingScopeDisplay = ReferenceDocumentAccessHelper.GetSharingScopeDisplay(doc.SharingScope, doc.CreatedGate),
                SharingScopeBadgeClass = ReferenceDocumentAccessHelper.GetSharingScopeBadgeClass(doc.SharingScope),
                SharingScopeIcon = ReferenceDocumentAccessHelper.GetSharingScopeIcon(doc.SharingScope)
            };
            ViewBag.OfflinePackageImages = LoadOfflinePackageRoleImages(doc.Description);
            return View(vm);
        }

        [Authorize(Roles = "Admin,Teacher,Student")]
        public ActionResult Image(int? id, string layer, string path, bool? watermark = null)
        {
            var doc = id.HasValue
                ? _service.GetByIdWithRegions(id.Value)
                : FindReferenceDocumentByPath(path);
            if (doc == null)
                return HttpNotFound();

            if (!CanViewDocument(doc))
                return new HttpStatusCodeResult(403, "Bu referans belgeye erişim yetkiniz yok.");

            var resolvedLayer = ResolveReferenceLayer(layer, path, doc);
            var virtualPath = GetReferenceImagePath(doc, resolvedLayer);
            var physicalPath = ResolveReferenceImagePath(virtualPath);
            if (string.IsNullOrWhiteSpace(physicalPath) || !System.IO.File.Exists(physicalPath))
                return HttpNotFound();

            var documentLabel = doc.DocumentType + " - " + doc.Country + " #" + doc.Id;
            var layerLabel = GetReferenceLayerLabel(resolvedLayer, doc);

            ApplyProtectedImageHeaders();
            ProtectedReferenceImageService.LogAccess(GetWatermarkUserLabel(), documentLabel, layerLabel, physicalPath);

            bool canUseWatermark = IsAdmin || IsTeacher;
            bool applyWatermark = false;
            if (canUseWatermark)
            {
                if (watermark.HasValue)
                {
                    applyWatermark = watermark.Value;
                }
                else if (Session != null && Session["ShowWatermarkOnImages"] != null)
                {
                    applyWatermark = (bool)Session["ShowWatermarkOnImages"];
                }
            }

            var bytes = applyWatermark
                ? ProtectedReferenceImageService.BuildWatermarkedJpeg(
                    physicalPath,
                    GetWatermarkUserLabel(),
                    documentLabel,
                    layerLabel)
                : ProtectedReferenceImageService.BuildCleanJpeg(physicalPath);

            return File(bytes, "image/jpeg");
        }

        [HttpPost]
        [Authorize(Roles = "Admin,Teacher")]
        public JsonResult ToggleWatermark(bool? enabled = null)
        {
            bool current = Session != null && Session["ShowWatermarkOnImages"] != null && (bool)Session["ShowWatermarkOnImages"];
            bool next = enabled.HasValue ? enabled.Value : !current;
            if (Session != null)
            {
                Session["ShowWatermarkOnImages"] = next;
            }
            return Json(new
            {
                success = true,
                watermarkEnabled = next,
                message = next
                    ? "Güvenlik filigranı aktif edildi. Resimlerin üzerine kullanıcı ve adli sicil bilgisi yansıtılıyor."
                    : "Güvenlik filigranı kapatıldı. Orijinal temiz referans görselleri gösteriliyor."
            });
        }

        [HttpGet]
        public JsonResult GetWatermarkStatus()
        {
            bool canUse = IsAdmin || IsTeacher;
            bool current = canUse && Session != null && Session["ShowWatermarkOnImages"] != null && (bool)Session["ShowWatermarkOnImages"];
            return Json(new { canToggle = canUse, watermarkEnabled = current }, JsonRequestBehavior.AllowGet);
        }

        // GET: ReferenceDocument/Create
        [Authorize]
        public ActionResult Create()
        {
            ViewBag.CurrentUserGate = CurrentUserGate;
            return View(new ReferenceDocumentCreateViewModel 
            { 
                CountryList = GetCountryList(),
                CreatedGate = CurrentUserGate,
                SharingScope = "GateOnly",
                SharingScopeList = ReferenceDocumentAccessHelper.GetSharingScopeList("GateOnly")
            });
        }

        // POST: ReferenceDocument/Create
        [HttpPost]
        [ValidateAntiForgeryToken]
        [Authorize]
        public ActionResult Create(ReferenceDocumentCreateViewModel vm)
        {
            vm = vm ?? new ReferenceDocumentCreateViewModel();
            if (!ModelState.IsValid)
            {
                vm.CountryList = GetCountryList();
                vm.SharingScopeList = ReferenceDocumentAccessHelper.GetSharingScopeList(vm.SharingScope);
                ViewBag.CurrentUserGate = CurrentUserGate;
                return View(vm);
            }

            string currentUser = CurrentUserFullName;
            string gate = !string.IsNullOrWhiteSpace(CurrentUserGate) ? CurrentUserGate : (vm.CreatedGate ?? string.Empty);
            string scope = !string.IsNullOrWhiteSpace(vm.SharingScope) ? vm.SharingScope : "GateOnly";

            var doc = new ReferenceDocument
            {
                DocumentType = vm.DocumentType,
                Country = vm.Country,
                Description = vm.Description,
                CreatedBy = currentUser,
                CreatedBySicil = CurrentUserSicil,
                CreatedGate = gate,
                SharingScope = scope,
                CreatedAt = DateTime.Now
            };

            var urlErrors = new List<string>();
            string err;
            int selectedPage = Math.Max(1, vm.PdfSelectedPage);

            try
            {
                doc.VisibleImagePath = SaveUploadedFile(vm.VisibleImage, "visible", selectedPage);
                if (doc.VisibleImagePath == null && !string.IsNullOrWhiteSpace(vm.VisibleImageBase64))
                {
                    doc.VisibleImagePath = SaveBase64Image(vm.VisibleImageBase64, "visible");
                }
                if (doc.VisibleImagePath == null && !string.IsNullOrWhiteSpace(vm.VisibleImageUrl))
                {
                    doc.VisibleImagePath = SaveFileFromUrl(vm.VisibleImageUrl, "visible", out err, selectedPage);
                    if (doc.VisibleImagePath == null && !string.IsNullOrWhiteSpace(err)) urlErrors.Add("VIS: " + err);
                }

                doc.UvImagePath = SaveUploadedFile(vm.UvImage, "uv", selectedPage);
                if (doc.UvImagePath == null && !string.IsNullOrWhiteSpace(vm.UvImageBase64))
                {
                    doc.UvImagePath = SaveBase64Image(vm.UvImageBase64, "uv");
                }
                if (doc.UvImagePath == null && !string.IsNullOrWhiteSpace(vm.UvImageUrl))
                {
                    doc.UvImagePath = SaveFileFromUrl(vm.UvImageUrl, "uv", out err, selectedPage);
                    if (doc.UvImagePath == null && !string.IsNullOrWhiteSpace(err)) urlErrors.Add("UV: " + err);
                }

                doc.IrImagePath = SaveUploadedFile(vm.IrImage, "ir", selectedPage);
                if (doc.IrImagePath == null && !string.IsNullOrWhiteSpace(vm.IrImageBase64))
                {
                    doc.IrImagePath = SaveBase64Image(vm.IrImageBase64, "ir");
                }
                if (doc.IrImagePath == null && !string.IsNullOrWhiteSpace(vm.IrImageUrl))
                {
                    doc.IrImagePath = SaveFileFromUrl(vm.IrImageUrl, "ir", out err, selectedPage);
                    if (doc.IrImagePath == null && !string.IsNullOrWhiteSpace(err)) urlErrors.Add("IR: " + err);
                }

                doc.WatermarkImagePath = SaveUploadedFile(vm.WatermarkImage, "watermark", selectedPage);
                if (doc.WatermarkImagePath == null && !string.IsNullOrWhiteSpace(vm.WatermarkImageBase64))
                {
                    doc.WatermarkImagePath = SaveBase64Image(vm.WatermarkImageBase64, "watermark");
                }
                if (doc.WatermarkImagePath == null && !string.IsNullOrWhiteSpace(vm.WatermarkImageUrl))
                {
                    doc.WatermarkImagePath = SaveFileFromUrl(vm.WatermarkImageUrl, "watermark", out err, selectedPage);
                    if (doc.WatermarkImagePath == null && !string.IsNullOrWhiteSpace(err)) urlErrors.Add("Filigran: " + err);
                }

                doc.MicroPrintImagePath = SaveUploadedFile(vm.MicroPrintImage, "microprint", selectedPage);
                if (doc.MicroPrintImagePath == null && !string.IsNullOrWhiteSpace(vm.MicroPrintImageBase64))
                {
                    doc.MicroPrintImagePath = SaveBase64Image(vm.MicroPrintImageBase64, "microprint");
                }
                if (doc.MicroPrintImagePath == null && !string.IsNullOrWhiteSpace(vm.MicroPrintImageUrl))
                {
                    doc.MicroPrintImagePath = SaveFileFromUrl(vm.MicroPrintImageUrl, "microprint", out err, selectedPage);
                    if (doc.MicroPrintImagePath == null && !string.IsNullOrWhiteSpace(err)) urlErrors.Add("Mikrobaskı: " + err);
                }
            }
            catch (Exception ex)
            {
                ModelState.AddModelError(string.Empty, "Görsel/PDF işlenirken hata oluştu: " + ex.Message);
                vm.CountryList = GetCountryList();
                vm.SharingScopeList = ReferenceDocumentAccessHelper.GetSharingScopeList(vm.SharingScope);
                ViewBag.CurrentUserGate = CurrentUserGate;
                return View(vm);
            }

            if (doc.VisibleImagePath == null && doc.UvImagePath == null && doc.IrImagePath == null
                && doc.WatermarkImagePath == null && doc.MicroPrintImagePath == null)
            {
                ModelState.AddModelError(string.Empty, "En az bir görsel veya PDF URL'si yüklenmelidir.");

                if (urlErrors.Any())
                    ModelState.AddModelError(string.Empty, "URL hataları: " + string.Join(" | ", urlErrors));

                vm.CountryList = GetCountryList();
                vm.SharingScopeList = ReferenceDocumentAccessHelper.GetSharingScopeList(vm.SharingScope);
                ViewBag.CurrentUserGate = CurrentUserGate;
                return View(vm);
            }

            _service.Create(doc);

            // Eğer paketten gelen adli güvenlik unsurları (DocumentRegions) varsa geri yükle
            if (!string.IsNullOrWhiteSpace(vm.PackageRegionsJson))
            {
                try
                {
                    var regionsArray = Newtonsoft.Json.Linq.JArray.Parse(vm.PackageRegionsJson);
                    foreach (var rObj in regionsArray)
                    {
                        var reg = new DocumentRegion
                        {
                            ReferenceDocumentId = doc.Id,
                            RegionType = (RegionType)(int)rObj["regionType"],
                            CustomRegionName = (string)rObj["customRegionName"],
                            X = (int)rObj["x"],
                            Y = (int)rObj["y"],
                            Width = (int)rObj["width"],
                            Height = (int)rObj["height"]
                        };
                        _dbContext.DocumentRegions.Add(reg);
                    }
                    _dbContext.SaveChanges();
                }

                catch { }
            }

            return RedirectToAction("Details", new { id = doc.Id });
        }

        private void ImportOfflineManifestAdditionalImages(JObject manifest, string packageDir, int documentId)
        {
            var images = manifest?["additionalImages"] as JArray;
            if (images == null) return;

            foreach (var token in images.OfType<JObject>())
            {
                var file = (string)token["archiveFileName"] ?? (string)token["file"];
                if (string.IsNullOrWhiteSpace(file)) continue;
                var savedPath = CopyOfflinePackageImage(packageDir, file, "extra");
                if (string.IsNullOrWhiteSpace(savedPath)) continue;

                var channelValue = (int?)token["channelType"] ?? (int)SpectralChannelType.Other;
                if (!Enum.IsDefined(typeof(SpectralChannelType), channelValue))
                    channelValue = (int)SpectralChannelType.Other;

                var title = (string)token["title"] ?? "Özel adli katman";
                _dbContext.ReferenceDocumentImages.Add(new ReferenceDocumentImage
                {
                    ReferenceDocumentId = documentId,
                    ChannelType = (SpectralChannelType)channelValue,
                    Title = title.Substring(0, Math.Min(150, title.Length)),
                    ImagePath = savedPath,
                    Description = (string)token["description"],
                    SortOrder = (int?)token["sortOrder"] ?? 0,
                    CreatedAt = DateTime.Now
                });
            }

            _dbContext.SaveChanges();
        }

        // GET: ReferenceDocument/Edit/5
        [Authorize]
        public ActionResult Edit(int? id)
        {
            if (!id.HasValue || id.Value <= 0)
                return RedirectToAction("Index");

            var doc = _service.GetById(id.Value);
            if (doc == null) return HttpNotFound();

            if (!CanEditDocument(doc))
            {
                TempData["ErrorMessage"] = "Bu belgeyi düzenleme yetkiniz yok.";
                return RedirectToAction("Details", new { id = id });
            }

            var vm = new ReferenceDocumentEditViewModel
            {
                Id = doc.Id,
                DocumentType = doc.DocumentType,
                Country = doc.Country,
                Description = doc.Description,
                CreatedGate = doc.CreatedGate ?? CurrentUserGate,
                SharingScope = doc.SharingScope ?? "GateOnly",
                SharingScopeList = ReferenceDocumentAccessHelper.GetSharingScopeList(doc.SharingScope ?? "GateOnly"),
                ExistingVisibleImagePath = doc.VisibleImagePath,
                ExistingUvImagePath = doc.UvImagePath,
                ExistingIrImagePath = doc.IrImagePath,
                ExistingWatermarkImagePath = doc.WatermarkImagePath,
                ExistingMicroPrintImagePath = doc.MicroPrintImagePath,
                CountryList = GetCountryList(),
                DocumentTypeList = GetDocumentTypeList()
            };
            ViewBag.CurrentUserGate = CurrentUserGate;
            return View(vm);
        }

        // POST: ReferenceDocument/Edit/5
        [HttpPost]
        [ValidateAntiForgeryToken]
        [Authorize]
        public ActionResult Edit(ReferenceDocumentEditViewModel vm)
        {
            if (vm == null || vm.Id <= 0)
                return RedirectToAction("Index");

            if (!ModelState.IsValid)
            {
                PopulateEditLists(vm);
                return View(vm);
            }

            var doc = _service.GetById(vm.Id);
            if (doc == null) return HttpNotFound();

            if (!CanEditDocument(doc))
            {
                TempData["ErrorMessage"] = "Bu belgeyi düzenleme yetkiniz yok.";
                return RedirectToAction("Details", new { id = vm.Id });
            }

            doc.DocumentType = vm.DocumentType;
            doc.Country = vm.Country;
            doc.Description = vm.Description;
            if (!string.IsNullOrWhiteSpace(vm.SharingScope))
            {
                doc.SharingScope = vm.SharingScope;
            }
            if (string.IsNullOrWhiteSpace(doc.CreatedGate) && !string.IsNullOrWhiteSpace(CurrentUserGate))
            {
                doc.CreatedGate = CurrentUserGate;
            }
            if (string.IsNullOrWhiteSpace(doc.CreatedBySicil) && !string.IsNullOrWhiteSpace(CurrentUserSicil))
            {
                doc.CreatedBySicil = CurrentUserSicil;
            }

            int selectedPage = Math.Max(1, vm.PdfSelectedPage);
            string err;

            // VIS (Visible)
            if (vm.VisibleImage != null && vm.VisibleImage.ContentLength > 0)
                doc.VisibleImagePath = SaveUploadedFile(vm.VisibleImage, "visible", selectedPage);
            else if (!string.IsNullOrWhiteSpace(vm.VisibleImageBase64))
                doc.VisibleImagePath = SaveBase64Image(vm.VisibleImageBase64, "visible");
            else if (!string.IsNullOrWhiteSpace(vm.VisibleImageUrl))
                doc.VisibleImagePath = SaveFileFromUrl(vm.VisibleImageUrl, "visible", out err, selectedPage);
            else if (vm.RemoveVisibleImage)
                doc.VisibleImagePath = null;

            // UV (Ultraviolet)
            if (vm.UvImage != null && vm.UvImage.ContentLength > 0)
                doc.UvImagePath = SaveUploadedFile(vm.UvImage, "uv", selectedPage);
            else if (!string.IsNullOrWhiteSpace(vm.UvImageBase64))
                doc.UvImagePath = SaveBase64Image(vm.UvImageBase64, "uv");
            else if (!string.IsNullOrWhiteSpace(vm.UvImageUrl))
                doc.UvImagePath = SaveFileFromUrl(vm.UvImageUrl, "uv", out err, selectedPage);
            else if (vm.RemoveUvImage)
                doc.UvImagePath = null;

            // IR (Infrared)
            if (vm.IrImage != null && vm.IrImage.ContentLength > 0)
                doc.IrImagePath = SaveUploadedFile(vm.IrImage, "ir", selectedPage);
            else if (!string.IsNullOrWhiteSpace(vm.IrImageBase64))
                doc.IrImagePath = SaveBase64Image(vm.IrImageBase64, "ir");
            else if (!string.IsNullOrWhiteSpace(vm.IrImageUrl))
                doc.IrImagePath = SaveFileFromUrl(vm.IrImageUrl, "ir", out err, selectedPage);
            else if (vm.RemoveIrImage)
                doc.IrImagePath = null;

            // Watermark (Filigran)
            if (vm.WatermarkImage != null && vm.WatermarkImage.ContentLength > 0)
                doc.WatermarkImagePath = SaveUploadedFile(vm.WatermarkImage, "watermark", selectedPage);
            else if (!string.IsNullOrWhiteSpace(vm.WatermarkImageBase64))
                doc.WatermarkImagePath = SaveBase64Image(vm.WatermarkImageBase64, "watermark");
            else if (!string.IsNullOrWhiteSpace(vm.WatermarkImageUrl))
                doc.WatermarkImagePath = SaveFileFromUrl(vm.WatermarkImageUrl, "watermark", out err, selectedPage);
            else if (vm.RemoveWatermarkImage)
                doc.WatermarkImagePath = null;

            // MicroPrint (Mikrobaskı)
            if (vm.MicroPrintImage != null && vm.MicroPrintImage.ContentLength > 0)
                doc.MicroPrintImagePath = SaveUploadedFile(vm.MicroPrintImage, "microprint", selectedPage);
            else if (!string.IsNullOrWhiteSpace(vm.MicroPrintImageBase64))
                doc.MicroPrintImagePath = SaveBase64Image(vm.MicroPrintImageBase64, "microprint");
            else if (!string.IsNullOrWhiteSpace(vm.MicroPrintImageUrl))
                doc.MicroPrintImagePath = SaveFileFromUrl(vm.MicroPrintImageUrl, "microprint", out err, selectedPage);
            else if (vm.RemoveMicroPrintImage)
                doc.MicroPrintImagePath = null;

            // Eğer paketten yüklenen bölgeler varsa
            if (!string.IsNullOrWhiteSpace(vm.PackageRegionsJson))
            {
                try
                {
                    var regionsArray = Newtonsoft.Json.Linq.JArray.Parse(vm.PackageRegionsJson);
                    foreach (var rObj in regionsArray)
                    {
                        var reg = new DocumentRegion
                        {
                            ReferenceDocumentId = doc.Id,
                            RegionType = (RegionType)(int)rObj["regionType"],
                            CustomRegionName = (string)rObj["customRegionName"],
                            X = (int)rObj["x"],
                            Y = (int)rObj["y"],
                            Width = (int)rObj["width"],
                            Height = (int)rObj["height"]
                        };
                        _dbContext.DocumentRegions.Add(reg);
                    }
                    _dbContext.SaveChanges();
                }
                catch { }
            }

            _service.Update(doc);
            TempData["SuccessMessage"] = "Referans belge başarıyla güncellendi.";
            return RedirectToAction("Details", new { id = doc.Id });
        }

        // POST: ReferenceDocument/Delete/5
        [HttpPost]
        [ValidateAntiForgeryToken]
        [Authorize]
        public ActionResult Delete(int? id)
        {
            if (!id.HasValue || id.Value <= 0)
                return RedirectToAction("Index");

            var doc = _service.GetById(id.Value);
            if (doc == null) return HttpNotFound();

            if (!CanEditDocument(doc))
            {
                TempData["ErrorMessage"] = "Bu belgeyi silme yetkiniz yok.";
                return RedirectToAction("Details", new { id = id.Value });
            }

            _service.Delete(id.Value);
            return RedirectToAction("Index");
        }

        // POST: ReferenceDocument/AddRegion
        [HttpPost]
        [ValidateAntiForgeryToken]
        [Authorize]
        public ActionResult AddRegion(DocumentRegionViewModel vm)
        {
            if (!ModelState.IsValid)
                return RedirectToAction("Details", new { id = vm.ReferenceDocumentId });

            if (vm.RegionType == RegionType.Custom && string.IsNullOrWhiteSpace(vm.CustomRegionName))
            {
                TempData["ErrorMessage"] = "Manuel bölge tipi seçildiğinde bölge adı yazılmalıdır.";
                return RedirectToAction("Details", new { id = vm.ReferenceDocumentId });
            }

            var doc = _service.GetById(vm.ReferenceDocumentId);
            if (doc == null) return HttpNotFound();

            if (!CanEditDocument(doc))
            {
                TempData["ErrorMessage"] = "Bu belgeye bölge ekleme yetkiniz yok.";
                return RedirectToAction("Details", new { id = vm.ReferenceDocumentId });
            }

            var region = new DocumentRegion
            {
                ReferenceDocumentId = vm.ReferenceDocumentId,
                RegionType = vm.RegionType,
                CustomRegionName = BuildRegionDisplayName(vm),
                X = vm.X,
                Y = vm.Y,
                Width = vm.Width,
                Height = vm.Height
            };
            _service.AddRegion(region);
            return RedirectToAction("Details", new { id = vm.ReferenceDocumentId });
        }

        private static string BuildRegionDisplayName(DocumentRegionViewModel vm)
        {
            var layer = (vm.ImageType ?? "VIS").Trim().ToUpperInvariant();
            var name = vm.RegionType == RegionType.Custom
                ? vm.CustomRegionName?.Trim()
                : null;

            if (layer == "VIS") return name;

            var prefix = "[" + layer + "] ";
            if (!string.IsNullOrWhiteSpace(name) && name.StartsWith(prefix, StringComparison.OrdinalIgnoreCase))
                return name;

            return prefix + (string.IsNullOrWhiteSpace(name) ? vm.RegionType.ToString() : name.TrimStart());
        }

        // POST: ReferenceDocument/DeleteRegion/5
        [HttpPost]
        [ValidateAntiForgeryToken]
        [Authorize]
        public ActionResult DeleteRegion(int regionId, int referenceDocumentId)
        {
            var doc = _service.GetById(referenceDocumentId);
            if (doc == null) return HttpNotFound();

            if (!CanEditDocument(doc))
            {
                TempData["ErrorMessage"] = "Bu bölgeyi silme yetkiniz yok.";
                return RedirectToAction("Details", new { id = referenceDocumentId });
            }

            _service.DeleteRegion(regionId);
            return RedirectToAction("Details", new { id = referenceDocumentId });
        }

        // POST: ReferenceDocument/EditRegion
        [HttpPost]
        [ValidateAntiForgeryToken]
        [Authorize]
        public ActionResult EditRegion(DocumentRegionViewModel vm)
        {
            if (vm == null || vm.Id <= 0 || vm.ReferenceDocumentId <= 0)
                return RedirectToAction("Index");

            if (!ModelState.IsValid)
            {
                TempData["ErrorMessage"] = "Geçersiz bölge koordinatları veya veri girişi.";
                return RedirectToAction("Details", new { id = vm.ReferenceDocumentId });
            }

            if (vm.RegionType == RegionType.Custom && string.IsNullOrWhiteSpace(vm.CustomRegionName))
            {
                TempData["ErrorMessage"] = "Manuel bölge tipi seçildiğinde bölge adı yazılmalıdır.";
                return RedirectToAction("Details", new { id = vm.ReferenceDocumentId });
            }

            var doc = _service.GetById(vm.ReferenceDocumentId);
            if (doc == null) return HttpNotFound();

            if (!CanEditDocument(doc))
            {
                TempData["ErrorMessage"] = "Bu belgenin bölgelerini güncelleme yetkiniz yok.";
                return RedirectToAction("Details", new { id = vm.ReferenceDocumentId });
            }

            var region = _service.GetRegionById(vm.Id);
            if (region == null || region.ReferenceDocumentId != vm.ReferenceDocumentId)
            {
                TempData["ErrorMessage"] = "Güncellenecek bölge bulunamadı.";
                return RedirectToAction("Details", new { id = vm.ReferenceDocumentId });
            }

            region.RegionType = vm.RegionType;
            region.CustomRegionName = vm.RegionType == RegionType.Custom ? vm.CustomRegionName?.Trim() : null;
            region.X = Math.Max(0, vm.X);
            region.Y = Math.Max(0, vm.Y);
            region.Width = Math.Max(1, vm.Width);
            region.Height = Math.Max(1, vm.Height);

            _service.UpdateRegion(region);
            TempData["SuccessMessage"] = $"{region.DisplayName} bölgesi başarıyla güncellendi.";
            return RedirectToAction("Details", new { id = vm.ReferenceDocumentId });
        }

        // POST: ReferenceDocument/UpdateRegionAjax
        [HttpPost]
        [Authorize]
        public JsonResult UpdateRegionAjax(int id, int referenceDocumentId, int x, int y, int width, int height, int? regionType = null, string customName = null)
        {
            var doc = _service.GetById(referenceDocumentId);
            if (doc == null || !CanEditDocument(doc))
                return Json(new { success = false, message = "Yetkisiz işlem veya belge bulunamadı." });

            var region = _service.GetRegionById(id);
            if (region == null || region.ReferenceDocumentId != referenceDocumentId)
                return Json(new { success = false, message = "Bölge bulunamadı." });

            region.X = Math.Max(0, x);
            region.Y = Math.Max(0, y);
            region.Width = Math.Max(1, width);
            region.Height = Math.Max(1, height);
            if (regionType.HasValue) region.RegionType = (RegionType)regionType.Value;
            if (customName != null) region.CustomRegionName = customName.Trim();

            _service.UpdateRegion(region);
            return Json(new { 
                success = true, 
                regionId = id, 
                x = region.X, 
                y = region.Y, 
                width = region.Width, 
                height = region.Height, 
                name = region.DisplayName,
                type = region.RegionType.ToString()
            });
        }

        private List<OfflineReferencePackageViewModel> LoadOfflinePackages()
        {
            var roots = GetOfflinePackageRoots();
            var packages = new List<OfflineReferencePackageViewModel>();

            foreach (var root in roots.Where(Directory.Exists))
            {
                foreach (var manifestPath in Directory.GetFiles(root, "manifest.json", SearchOption.AllDirectories))
                {
                    try
                    {
                        var packageDir = Path.GetDirectoryName(manifestPath);
                        var json = JObject.Parse(System.IO.File.ReadAllText(manifestPath, System.Text.Encoding.UTF8));
                        var mapping = json["primaryReferenceMapping"] as JObject;
                        var relDir = MakeRelativePackageKey(root, packageDir);
                        var visible = (string)mapping?["visibleImage"];

                        packages.Add(new OfflineReferencePackageViewModel
                        {
                            PackageKey = relDir,
                            PackageId = (string)json["packageId"] ?? relDir,
                            Source = (string)json["source"],
                            SourceDocumentDetailsId = Convert.ToString(json["sourceDocumentDetailsId"]),
                            CountryTr = (string)json["countryTr"] ?? (string)json["country"],
                            DocumentTypeTr = (string)json["documentTypeTr"] ?? (string)json["documentType"],
                            Note = (string)json["offlineImportNote"],
                            VisibleImageFile = visible,
                            UvImageFile = (string)mapping?["uvImage"],
                            IrImageFile = (string)mapping?["irImage"],
                            WatermarkImageFile = (string)mapping?["watermarkImage"],
                            MicroPrintImageFile = (string)mapping?["microPrintImage"],
                            ImageCount = (json["images"] as JArray)?.Count ?? 0,
                            PreviewUrl = BuildOfflinePreviewUrl(relDir, visible)
                        });
                    }
                    catch
                    {
                        // Invalid manifest files are ignored; they can be fixed manually.
                    }
                }
            }

            return packages
                .GroupBy(p => p.PackageKey, StringComparer.OrdinalIgnoreCase)
                .Select(g => g.First())
                .OrderBy(p => p.Source)
                .ThenBy(p => p.CountryTr)
                .ThenBy(p => p.DocumentTypeTr)
                .ToList();
        }

        private string ResolveOfflinePackageDir(string packageKey)
        {
            if (string.IsNullOrWhiteSpace(packageKey)) return null;

            foreach (var root in GetOfflinePackageRoots())
            {
                var fullRoot = Path.GetFullPath(root);
                var combined = Path.GetFullPath(Path.Combine(fullRoot, packageKey.Replace('/', Path.DirectorySeparatorChar)));
                if (!combined.StartsWith(fullRoot, StringComparison.OrdinalIgnoreCase))
                    continue;
                if (Directory.Exists(combined))
                    return combined;
            }

            return null;
        }

        private IEnumerable<string> GetOfflinePackageRoots()
        {
            yield return Path.GetFullPath(UploadStorage.GetAppDataDirectory("OfflineReferenceImages"));
            if (Server != null)
            {
                string srvPath = null;
                try { srvPath = Server.MapPath("~/App_Data/OfflineReferenceImages"); } catch { }
                if (!string.IsNullOrWhiteSpace(srvPath))
                    yield return Path.GetFullPath(srvPath);
            }
            var desktopFallback = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.DesktopDirectory), "sahte", "App_Data", "OfflineReferenceImages");
            if (Directory.Exists(desktopFallback))
                yield return Path.GetFullPath(desktopFallback);
        }

        private OfflineReferencePackageEditViewModel LoadOfflinePackageEditViewModel(string packageKey)
        {
            var packageDir = ResolveOfflinePackageDir(packageKey);
            if (packageDir == null) return null;

            var manifestPath = Path.Combine(packageDir, "manifest.json");
            if (!System.IO.File.Exists(manifestPath)) return null;

            var json = JObject.Parse(System.IO.File.ReadAllText(manifestPath, System.Text.Encoding.UTF8));
            var mapping = json["primaryReferenceMapping"] as JObject;
            var images = json["images"] as JArray;

            return new OfflineReferencePackageEditViewModel
            {
                PackageKey = packageKey,
                PackageId = (string)json["packageId"] ?? packageKey,
                Source = (string)json["source"],
                SourceDocumentDetailsId = Convert.ToString(json["sourceDocumentDetailsId"]),
                CountryTr = (string)json["countryTr"] ?? (string)json["country"],
                DocumentTypeTr = (string)json["documentTypeTr"] ?? (string)json["documentType"],
                Note = (string)json["offlineImportNote"],
                VisibleFrontFile = (string)mapping?["visibleImage"] ?? FindManifestImage(images, "visible_front"),
                VisibleBackFile = FindManifestImage(images, "visible_back"),
                UvFrontFile = (string)mapping?["uvImage"] ?? FindManifestImage(images, "uv_front"),
                IrFile = (string)mapping?["irImage"] ?? FindManifestImage(images, "ir"),
                WatermarkFile = (string)mapping?["watermarkImage"] ?? FindManifestImage(images, "watermark"),
                MicroPrintFile = (string)mapping?["microPrintImage"] ?? FindManifestImage(images, "microprint")
            };
        }

        private static string FindManifestImage(JArray images, string role)
        {
            return images?
                .OfType<JObject>()
                .Where(i => string.Equals((string)i["role"], role, StringComparison.OrdinalIgnoreCase))
                .Select(i => (string)i["file"])
                .FirstOrDefault();
        }

        private static string ResolveManifestImage(JObject manifest, string mappingKey, string role)
        {
            var mapping = manifest["primaryReferenceMapping"] as JObject;
            var mapped = (string)mapping?[mappingKey];
            if (!string.IsNullOrWhiteSpace(mapped))
                return mapped;

            return FindManifestImage(manifest["images"] as JArray, role);
        }

        private void RepairOfflineImportImages(ReferenceDocument doc)
        {
            if (doc == null || string.IsNullOrWhiteSpace(doc.Description))
                return;

            if (ReferenceImageExists(doc.VisibleImagePath)
                || ReferenceImageExists(doc.UvImagePath)
                || ReferenceImageExists(doc.IrImagePath)
                || ReferenceImageExists(doc.WatermarkImagePath)
                || ReferenceImageExists(doc.MicroPrintImagePath))
                return;

            var marker = "Offline package:";
            var markerIndex = doc.Description.IndexOf(marker, StringComparison.OrdinalIgnoreCase);
            if (markerIndex < 0)
                return;

            var afterMarker = doc.Description.Substring(markerIndex + marker.Length).Trim();
            var packageId = afterMarker.Split(new[] { '.', ' ' }, StringSplitOptions.RemoveEmptyEntries).FirstOrDefault();
            if (string.IsNullOrWhiteSpace(packageId))
                return;

            var packageDir = ResolveOfflinePackageDirById(packageId);
            if (packageDir == null)
                return;

            var manifestPath = Path.Combine(packageDir, "manifest.json");
            if (!System.IO.File.Exists(manifestPath))
                return;

            var json = JObject.Parse(System.IO.File.ReadAllText(manifestPath, System.Text.Encoding.UTF8));
            doc.VisibleImagePath = CopyOfflinePackageImage(packageDir, ResolveManifestImage(json, "visibleImage", "visible_front"), "visible");
            doc.UvImagePath = CopyOfflinePackageImage(packageDir, ResolveManifestImage(json, "uvImage", "uv_front"), "uv");
            doc.IrImagePath = CopyOfflinePackageImage(packageDir, ResolveManifestImage(json, "irImage", "ir"), "ir");
            doc.WatermarkImagePath = CopyOfflinePackageImage(packageDir, ResolveManifestImage(json, "watermarkImage", "watermark"), "watermark");
            doc.MicroPrintImagePath = CopyOfflinePackageImage(packageDir, ResolveManifestImage(json, "microPrintImage", "microprint"), "microprint");

            if (!string.IsNullOrWhiteSpace(doc.VisibleImagePath)
                || !string.IsNullOrWhiteSpace(doc.UvImagePath)
                || !string.IsNullOrWhiteSpace(doc.IrImagePath)
                || !string.IsNullOrWhiteSpace(doc.WatermarkImagePath)
                || !string.IsNullOrWhiteSpace(doc.MicroPrintImagePath))
            {
                _service.Update(doc);
            }
        }

        private string ResolveOfflinePackageDirById(string packageId)
        {
            foreach (var root in GetOfflinePackageRoots().Where(Directory.Exists))
            {
                foreach (var manifestPath in Directory.GetFiles(root, "manifest.json", SearchOption.AllDirectories))
                {
                    try
                    {
                        var json = JObject.Parse(System.IO.File.ReadAllText(manifestPath, System.Text.Encoding.UTF8));
                        if (string.Equals((string)json["packageId"], packageId, StringComparison.OrdinalIgnoreCase))
                            return Path.GetDirectoryName(manifestPath);
                    }
                    catch
                    {
                        // Invalid manifest files are ignored; they can be fixed manually.
                    }
                }
            }

            return null;
        }

        private List<Tuple<string, string, string, string>> LoadOfflinePackageRoleImages(string description)
        {
            var result = new List<Tuple<string, string, string, string>>();
            var packageId = ExtractOfflinePackageId(description);
            if (string.IsNullOrWhiteSpace(packageId))
                return result;

            var packageDir = ResolveOfflinePackageDirById(packageId);
            if (packageDir == null)
                return result;

            var manifestPath = Path.Combine(packageDir, "manifest.json");
            if (!System.IO.File.Exists(manifestPath))
                return result;

            var root = GetOfflinePackageRoots()
                .Where(Directory.Exists)
                .Select(Path.GetFullPath)
                .FirstOrDefault(r => Path.GetFullPath(packageDir).StartsWith(r, StringComparison.OrdinalIgnoreCase));
            var packageKey = root == null ? null : MakeRelativePackageKey(root, packageDir);
            var json = JObject.Parse(System.IO.File.ReadAllText(manifestPath, System.Text.Encoding.UTF8));
            var images = json["images"] as JArray;
            if (images == null)
                return result;

            foreach (var image in images.OfType<JObject>())
            {
                var role = (string)image["role"];
                var file = (string)image["file"];
                if (string.IsNullOrWhiteSpace(role) || string.IsNullOrWhiteSpace(file))
                    continue;

                result.Add(Tuple.Create(role, TargetForManifestRole(role), file,
                    string.IsNullOrWhiteSpace(packageKey) ? null : BuildOfflinePreviewUrl(packageKey, file)));
            }

            return result;
        }

        private static string ExtractOfflinePackageId(string description)
        {
            if (string.IsNullOrWhiteSpace(description))
                return null;

            var marker = "Offline package:";
            var markerIndex = description.IndexOf(marker, StringComparison.OrdinalIgnoreCase);
            if (markerIndex < 0)
                return null;

            var afterMarker = description.Substring(markerIndex + marker.Length).Trim();
            return afterMarker.Split(new[] { '.', ' ' }, StringSplitOptions.RemoveEmptyEntries).FirstOrDefault();
        }

        private static string TargetForManifestRole(string role)
        {
            switch ((role ?? string.Empty).ToLowerInvariant())
            {
                case "visible_front": return "VIS Görünür Işık";
                case "uv_front": return "UV Görsel";
                case "ir": return "IR Görsel";
                case "watermark": return "FİLİGRAN Filigran";
                case "microprint": return "MİKROBASKI Mikrobaskı";
                default: return "Ek görsel";
            }
        }

        private bool ReferenceImageExists(string virtualPath)
        {
            var physicalPath = ResolveReferenceImagePath(virtualPath);
            return !string.IsNullOrWhiteSpace(physicalPath) && System.IO.File.Exists(physicalPath);
        }

        private string ResolveReferenceImagePath(string virtualPath)
        {
            if (string.IsNullOrWhiteSpace(virtualPath))
                return null;

            var normalized = virtualPath.Trim();
            if (!normalized.StartsWith("/Uploads/References/", StringComparison.OrdinalIgnoreCase)
                && !normalized.StartsWith("~/Uploads/References/", StringComparison.OrdinalIgnoreCase))
                return null;

            return UploadStorage.TryMapUploadsVirtualPath(
                normalized,
                vp => Server.MapPath("~" + (vp.StartsWith("/") ? vp : "/" + vp)));
        }

        private ReferenceDocument FindReferenceDocumentByPath(string path)
        {
            if (string.IsNullOrWhiteSpace(path)) return null;

            return _service.GetAll().FirstOrDefault(d =>
                string.Equals(d.VisibleImagePath, path, StringComparison.OrdinalIgnoreCase)
                || string.Equals(d.UvImagePath, path, StringComparison.OrdinalIgnoreCase)
                || string.Equals(d.IrImagePath, path, StringComparison.OrdinalIgnoreCase)
                || string.Equals(d.WatermarkImagePath, path, StringComparison.OrdinalIgnoreCase)
                || string.Equals(d.MicroPrintImagePath, path, StringComparison.OrdinalIgnoreCase));
        }

        private static string ResolveReferenceLayer(string layer, string path, ReferenceDocument doc)
        {
            var normalizedLayer = (layer ?? string.Empty).Trim().ToLowerInvariant();
            switch (normalizedLayer)
            {
                case "vis":
                case "visible":
                    return "vis";
                case "uv":
                    return "uv";
                case "ir":
                    return "ir";
                case "watermark":
                    return "watermark";
                case "micro":
                case "microprint":
                    return "micro";
            }

            if (normalizedLayer.StartsWith("extra_"))
            {
                return normalizedLayer;
            }

            if (doc == null || string.IsNullOrWhiteSpace(path))
                return "vis";

            if (string.Equals(doc.UvImagePath, path, StringComparison.OrdinalIgnoreCase)) return "uv";
            if (string.Equals(doc.IrImagePath, path, StringComparison.OrdinalIgnoreCase)) return "ir";
            if (string.Equals(doc.WatermarkImagePath, path, StringComparison.OrdinalIgnoreCase)) return "watermark";
            if (string.Equals(doc.MicroPrintImagePath, path, StringComparison.OrdinalIgnoreCase)) return "micro";

            if (doc.AdditionalImages != null)
            {
                var extra = doc.AdditionalImages.FirstOrDefault(x => string.Equals(x.ImagePath, path, StringComparison.OrdinalIgnoreCase));
                if (extra != null) return "extra_" + extra.Id;
            }

            return "vis";
        }

        private static string GetReferenceImagePath(ReferenceDocument doc, string layer)
        {
            if (doc == null) return null;

            var norm = (layer ?? string.Empty).Trim().ToLowerInvariant();
            switch (norm)
            {
                case "uv": return doc.UvImagePath;
                case "ir": return doc.IrImagePath;
                case "watermark": return doc.WatermarkImagePath;
                case "micro": return doc.MicroPrintImagePath;
                case "vis": return doc.VisibleImagePath;
                default:
                    if (norm.StartsWith("extra_"))
                    {
                        var idStr = norm.Substring("extra_".Length);
                        int imgId;
                        if (int.TryParse(idStr, out imgId) && doc.AdditionalImages != null)
                        {
                            var extra = doc.AdditionalImages.FirstOrDefault(x => x.Id == imgId);
                            if (extra != null) return extra.ImagePath;
                        }
                    }
                    return doc.VisibleImagePath;
            }
        }

        private static string GetReferenceLayerLabel(string layer, ReferenceDocument doc = null)
        {
            var norm = (layer ?? string.Empty).Trim().ToLowerInvariant();
            switch (norm)
            {
                case "uv": return "UV";
                case "ir": return "IR";
                case "watermark": return "Filigran";
                case "micro": return "Mikrobaski";
                case "vis": return "VIS";
                default:
                    if (norm.StartsWith("extra_") && doc != null && doc.AdditionalImages != null)
                    {
                        var idStr = norm.Substring("extra_".Length);
                        int imgId;
                        if (int.TryParse(idStr, out imgId))
                        {
                            var extra = doc.AdditionalImages.FirstOrDefault(x => x.Id == imgId);
                            if (extra != null && !string.IsNullOrWhiteSpace(extra.Title))
                                return extra.Title;
                        }
                    }
                    return "Ek Katman";
            }
        }

        private string GetWatermarkUserLabel()
        {
            var fullName = CurrentUserFullName;
            var userName = CurrentUserName;

            if (!string.IsNullOrWhiteSpace(fullName) && !string.Equals(fullName, userName, StringComparison.OrdinalIgnoreCase))
                return fullName + " (" + userName + ")";

            return string.IsNullOrWhiteSpace(userName) ? "Bilinmeyen kullanici" : userName;
        }

        private void ApplyProtectedImageHeaders()
        {
            Response.Cache.SetCacheability(HttpCacheability.NoCache);
            Response.Cache.SetNoStore();
            Response.Cache.SetRevalidation(HttpCacheRevalidation.AllCaches);
            Response.Cache.SetExpires(DateTime.UtcNow.AddMinutes(-1));
            Response.AppendHeader("Pragma", "no-cache");
            Response.AppendHeader("X-Content-Type-Options", "nosniff");
            Response.AppendHeader("Content-Disposition", "inline");
        }

        private OfflineReferencePackageEditViewModel ReloadOfflinePackageEditViewModel(OfflineReferencePackageEditViewModel posted)
        {
            var current = LoadOfflinePackageEditViewModel(posted.PackageKey);
            if (current == null) return posted;

            posted.PackageId = string.IsNullOrWhiteSpace(posted.PackageId) ? current.PackageId : posted.PackageId;
            posted.VisibleFrontFile = current.VisibleFrontFile;
            posted.VisibleBackFile = current.VisibleBackFile;
            posted.UvFrontFile = current.UvFrontFile;
            posted.IrFile = current.IrFile;
            posted.WatermarkFile = current.WatermarkFile;
            posted.MicroPrintFile = current.MicroPrintFile;
            return posted;
        }

        private static string MakeRelativePackageKey(string root, string packageDir)
        {
            var rel = packageDir.Substring(root.TrimEnd(Path.DirectorySeparatorChar).Length).TrimStart(Path.DirectorySeparatorChar);
            return rel.Replace(Path.DirectorySeparatorChar, '/');
        }

        private string BuildOfflinePreviewUrl(string packageKey, string fileName)
        {
            if (string.IsNullOrWhiteSpace(packageKey) || string.IsNullOrWhiteSpace(fileName))
                return null;
            return Url.Action("OfflinePackageImage", "ReferenceDocument", new { packageKey = packageKey, file = fileName });
        }

        private string CopyOfflinePackageImage(string packageDir, string fileName, string prefix)
        {
            if (string.IsNullOrWhiteSpace(fileName)) return null;

            var sourcePath = Path.GetFullPath(Path.Combine(packageDir, fileName));
            if (!sourcePath.StartsWith(Path.GetFullPath(packageDir), StringComparison.OrdinalIgnoreCase)
                || !System.IO.File.Exists(sourcePath))
                return null;

            var ext = Path.GetExtension(sourcePath).ToLowerInvariant();
            if (!IsAllowedImageExtension(ext)) return null;

            var uploadDir = UploadStorage.GetUploadDirectory("References");

            var finalName = $"{prefix}_{Guid.NewGuid()}{ext}";
            var finalPath = Path.Combine(uploadDir, finalName);
            System.IO.File.Copy(sourcePath, finalPath, true);
            return UploadStorage.ToUploadsVirtualPath("References", finalName);
        }

        private static string BuildOfflineDescription(JObject json)
        {
            var packageId = (string)json["packageId"] ?? "";
            var source = (string)json["source"] ?? "Offline";
            var sourceId = Convert.ToString(json["sourceDocumentDetailsId"]);
            var note = (string)json["offlineImportNote"] ?? "";
            return $"{note} Offline package: {packageId}. Source: {source} {sourceId}".Trim();
        }

        private void ImportOfflineManifestRegions(JObject manifest, int documentId)
        {
            var regions = manifest?["regions"] as JArray;
            if (regions == null || !regions.Any()) return;

            foreach (var token in regions.OfType<JObject>())
            {
                try
                {
                    var typeValue = (int?)token["regionType"] ?? (int?)token["type"];
                    var x = Math.Max(0, (int?)token["x"] ?? 0);
                    var y = Math.Max(0, (int?)token["y"] ?? 0);
                    var width = Math.Max(1, (int?)token["width"] ?? (int?)token["w"] ?? 1);
                    var height = Math.Max(1, (int?)token["height"] ?? (int?)token["h"] ?? 1);

                    if (!typeValue.HasValue || !Enum.IsDefined(typeof(RegionType), typeValue.Value))
                        continue;

                    var customName = (string)token["customRegionName"] ?? (string)token["name"];
                    if (customName != null && customName.Length > 100)
                        customName = customName.Substring(0, 100);

                    _dbContext.DocumentRegions.Add(new DocumentRegion
                    {
                        ReferenceDocumentId = documentId,
                        RegionType = (RegionType)typeValue.Value,
                        CustomRegionName = customName,
                        X = x,
                        Y = y,
                        Width = width,
                        Height = height
                    });
                }
                catch { }
            }

            _dbContext.SaveChanges();
        }

        private static string BuildPackageId(string source, string sourceId, string country, string documentType)
        {
            var raw = $"{source}-{sourceId}-{country}-{documentType}";
            var chars = raw.ToLowerInvariant()
                .Select(ch => char.IsLetterOrDigit(ch) ? ch : '-')
                .ToArray();
            var slug = new string(chars);
            while (slug.Contains("--")) slug = slug.Replace("--", "-");
            return slug.Trim('-');
        }

        private string GetNextOfflinePackageSourceId(string source)
        {
            var normalizedSource = string.IsNullOrWhiteSpace(source) ? "EdisonTD" : source.Trim();
            var max = LoadOfflinePackages()
                .Where(p => string.Equals(p.Source, normalizedSource, StringComparison.OrdinalIgnoreCase))
                .Select(p =>
                {
                    int id;
                    return int.TryParse(p.SourceDocumentDetailsId, out id) ? id : 0;
                })
                .DefaultIfEmpty(0)
                .Max();

            return (max + 1).ToString();
        }

        private static byte[] ReadUploadedBytes(HttpPostedFileBase file, int maxBytes)
        {
            if (file == null || file.InputStream == null)
                throw new InvalidOperationException("Yüklenen dosya okunamadı.");
            if (file.ContentLength <= 0 || file.ContentLength > maxBytes)
                throw new InvalidOperationException("Görsel boyutu izin verilen sınırı aşıyor.");

            if (file.InputStream.CanSeek) file.InputStream.Position = 0;
            using (var ms = new MemoryStream())
            {
                byte[] buffer = new byte[81920];
                long total = 0;
                int read;
                while ((read = file.InputStream.Read(buffer, 0, buffer.Length)) > 0)
                {
                    total += read;
                    if (total > maxBytes)
                        throw new InvalidOperationException("Yüklenen dosya boyutu sınırı aşıyor.");
                    ms.Write(buffer, 0, read);
                }
                if (file.InputStream.CanSeek) file.InputStream.Position = 0;
                return ms.ToArray();
            }
        }

        private static string SaveOfflinePackageUpload(string packageDir, HttpPostedFileBase file, string baseName)
        {
            if (file == null || file.ContentLength == 0) return null;

            var ext = Path.GetExtension(file.FileName).ToLowerInvariant();
            if (!IsAllowedImageExtension(ext))
                throw new InvalidOperationException("Offline paket için sadece .jpg, .jpeg, .png, .bmp, .tif veya .tiff görseller kabul edilir.");

            var bytes = ReadUploadedBytes(file, 20 * 1024 * 1024);
            using (var image = ProtectedReferenceImageService.LoadBitmapSafe(bytes))
            {
                if (image == null)
                    throw new InvalidOperationException("Offline paket görseli geçerli veya güvenli değil.");
            }

            var fileName = baseName + ext;
            var path = Path.Combine(packageDir, fileName);
            System.IO.File.WriteAllBytes(path, bytes);
            return fileName;
        }

        private IEnumerable<HttpPostedFileBase> GetUploadedFiles(string fieldName)
        {
            for (int i = 0; i < Request.Files.Count; i++)
            {
                var key = Request.Files.AllKeys[i];
                if (!string.Equals(key, fieldName, StringComparison.OrdinalIgnoreCase))
                    continue;

                var file = Request.Files[i];
                if (file != null && file.ContentLength > 0)
                    yield return file;
            }
        }

        private static AutoPackageImageRoles ClassifyAndSaveAutoImages(string packageDir, HttpPostedFileBase[] files, string assignmentsJson)
        {
            var roles = new AutoPackageImageRoles();
            var items = new List<AutoImageCandidate>();
            if (files == null) return roles;

            foreach (var file in files.Where(f => f != null && f.ContentLength > 0))
            {
                var ext = Path.GetExtension(file.FileName).ToLowerInvariant();
                if (!IsAllowedImageExtension(ext))
                    throw new InvalidOperationException("Offline paket için sadece .jpg, .jpeg, .png, .bmp, .tif veya .tiff görseller kabul edilir.");

                var imageBytes = ReadUploadedBytes(file, 20 * 1024 * 1024);
                using (var img = ProtectedReferenceImageService.LoadBitmapSafe(imageBytes))
                {
                    if (img == null)
                        throw new InvalidOperationException("Offline paket görseli geçerli veya güvenli değil.");
                    items.Add(new AutoImageCandidate
                    {
                        File = file,
                        OriginalFileName = file.FileName,
                        Extension = ext,
                        Width = img.Width,
                        Height = img.Height,
                        Area = checked(img.Width * img.Height),
                        Brightness = EstimateBrightness(img),
                        GreenDominance = EstimateGreenDominance(img)
                    });
                }
            }

            if (!items.Any()) return roles;

            ApplyUserAssignments(packageDir, roles, items, assignmentsJson);

            var usable = items.Where(i => i.Area > 40000).OrderByDescending(i => i.Area).ToList();
            if (!usable.Any()) return roles;

            var uv = !string.IsNullOrWhiteSpace(roles.UvFront) ? null : usable
                .Where(i => i.Brightness < 115 && i.GreenDominance > 18)
                .OrderByDescending(i => i.GreenDominance)
                .FirstOrDefault();
            if (uv != null)
            {
                roles.UvFront = SaveCandidate(packageDir, uv, "uv_front");
                usable.Remove(uv);
            }

            var portrait = !string.IsNullOrWhiteSpace(roles.DetailPortrait) ? null : usable
                .Where(i => i.Height > i.Width * 1.15)
                .OrderByDescending(i => i.Area)
                .FirstOrDefault();
            if (portrait != null)
            {
                roles.DetailPortrait = SaveCandidate(packageDir, portrait, "detail_portrait_security_pattern");
                usable.Remove(portrait);
            }

            var back = !string.IsNullOrWhiteSpace(roles.VisibleBack) ? null : usable
                .Where(i => i.Width > i.Height * 1.25 && LooksLikeBackOrCode(i.OriginalFileName))
                .OrderByDescending(i => i.Area)
                .FirstOrDefault()
                ?? (!string.IsNullOrWhiteSpace(roles.VisibleBack) ? null : usable.Where(i => i.Width > i.Height * 1.25).Skip(1).FirstOrDefault());
            if (back != null)
            {
                roles.VisibleBack = SaveCandidate(packageDir, back, "vis_back_mrz_barcode");
                usable.Remove(back);
            }

            var front = !string.IsNullOrWhiteSpace(roles.VisibleFront) ? null : usable
                .Where(i => i.Width > i.Height * 1.15)
                .OrderByDescending(i => i.Area)
                .FirstOrDefault();
            if (front != null)
            {
                roles.VisibleFront = SaveCandidate(packageDir, front, "vis_front");
                usable.Remove(front);
            }

            var detail = !string.IsNullOrWhiteSpace(roles.DetailData) ? null : usable.OrderByDescending(i => i.Area).FirstOrDefault();
            if (detail != null)
            {
                roles.DetailData = SaveCandidate(packageDir, detail, "detail_data_area");
                usable.Remove(detail);
            }

            if (string.IsNullOrWhiteSpace(roles.MicroPrint))
                roles.MicroPrint = roles.DetailData;
            return roles;
        }

        private static void ApplyUserAssignments(string packageDir, AutoPackageImageRoles roles, List<AutoImageCandidate> items, string assignmentsJson)
        {
            if (string.IsNullOrWhiteSpace(assignmentsJson)) return;

            JArray arr;
            try { arr = JArray.Parse(assignmentsJson); }
            catch { return; }

            foreach (var row in arr.OfType<JObject>())
            {
                var name = (string)row["name"];
                var size = (long?)row["size"] ?? -1;
                var role = ((string)row["role"] ?? "").Trim();
                if (string.IsNullOrWhiteSpace(role) || role == "auto") continue;

                var item = items.FirstOrDefault(i =>
                    string.Equals(i.OriginalFileName, name, StringComparison.OrdinalIgnoreCase)
                    && (size < 0 || i.File.ContentLength == size));
                if (item == null) continue;

                if (role == "ignore")
                {
                    items.Remove(item);
                    continue;
                }

                var saved = SaveCandidate(packageDir, item, BaseNameForRole(role));
                AssignRole(roles, role, saved);
                items.Remove(item);
            }
        }

        private static string BaseNameForRole(string role)
        {
            switch (role)
            {
                case "visible_front": return "vis_front";
                case "visible_back": return "vis_back_mrz_barcode";
                case "uv_front": return "uv_front";
                case "ir": return "ir";
                case "watermark": return "watermark";
                case "microprint": return "microprint";
                case "detail_data_area": return "detail_data_area";
                case "detail_portrait": return "detail_portrait_security_pattern";
                default: return "extra";
            }
        }

        private static void AssignRole(AutoPackageImageRoles roles, string role, string fileName)
        {
            switch (role)
            {
                case "visible_front": roles.VisibleFront = fileName; break;
                case "visible_back": roles.VisibleBack = fileName; break;
                case "uv_front": roles.UvFront = fileName; break;
                case "ir": roles.Ir = fileName; break;
                case "watermark": roles.Watermark = fileName; break;
                case "microprint": roles.MicroPrint = fileName; break;
                case "detail_data_area": roles.DetailData = fileName; break;
                case "detail_portrait": roles.DetailPortrait = fileName; break;
            }
        }

        private static bool LooksLikeBackOrCode(string fileName)
        {
            var s = (fileName ?? string.Empty).ToLowerInvariant();
            return s.Contains("back") || s.Contains("mrz") || s.Contains("barcode") || s.Contains("code");
        }

        private static string SaveCandidate(string packageDir, AutoImageCandidate candidate, string baseName)
        {
            var fileName = baseName + candidate.Extension;
            var path = Path.Combine(packageDir, fileName);
            var bytes = ReadUploadedBytes(candidate.File, 20 * 1024 * 1024);
            System.IO.File.WriteAllBytes(path, bytes);
            return fileName;
        }

        private static double EstimateBrightness(System.Drawing.Image image)
        {
            using (var bmp = new System.Drawing.Bitmap(image, new System.Drawing.Size(80, 80)))
            {
                double sum = 0;
                int count = 0;
                for (int y = 0; y < bmp.Height; y += 4)
                {
                    for (int x = 0; x < bmp.Width; x += 4)
                    {
                        var c = bmp.GetPixel(x, y);
                        sum += c.R * 0.299 + c.G * 0.587 + c.B * 0.114;
                        count++;
                    }
                }
                return count > 0 ? sum / count : 0;
            }
        }

        private static double EstimateGreenDominance(System.Drawing.Image image)
        {
            using (var bmp = new System.Drawing.Bitmap(image, new System.Drawing.Size(80, 80)))
            {
                double sum = 0;
                int count = 0;
                for (int y = 0; y < bmp.Height; y += 4)
                {
                    for (int x = 0; x < bmp.Width; x += 4)
                    {
                        var c = bmp.GetPixel(x, y);
                        sum += c.G - ((c.R + c.B) / 2.0);
                        count++;
                    }
                }
                return count > 0 ? sum / count : 0;
            }
        }

        private static void WriteOfflineManifest(
            string packageDir,
            string packageId,
            OfflineReferencePackageCreateViewModel vm,
            string visibleFront,
            string visibleBack,
            string uvFront,
            string ir,
            string watermark,
            string micro,
            string detailData,
            string detailPortrait)
        {
            var images = new JArray();
            AddManifestImage(images, visibleFront, "visible_front", "vis", "Ön yüz görünür ışık referans görseli.");
            AddManifestImage(images, visibleBack, "visible_back", "vis", "Arka yüz, barkod veya MRZ alanı.");
            AddManifestImage(images, uvFront, "uv_front", "uv", "Ön yüz UV referans görseli.");
            AddManifestImage(images, ir, "ir", "ir", "IR referans görseli.");
            AddManifestImage(images, watermark, "watermark", "watermark", "Filigran referans görseli.");
            AddManifestImage(images, micro, "microprint", "micro", "Mikrobaskı veya ince detay referans görseli.");
            AddManifestImage(images, detailData, "detail_data_area", "micro", "Kişisel veri alanı yakın detay görseli.");
            AddManifestImage(images, detailPortrait, "detail_portrait", "vis", "Portre ve güvenlik arka planı yakın detay görseli.");

            var manifest = new JObject
            {
                ["source"] = vm.Source,
                ["sourceDocumentDetailsId"] = vm.SourceDocumentDetailsId,
                ["packageId"] = packageId,
                ["countryTr"] = vm.CountryTr,
                ["documentTypeTr"] = vm.DocumentTypeTr,
                ["offlineImportNote"] = string.IsNullOrWhiteSpace(vm.Note)
                    ? "Kullanıcı tarafından manuel indirilen görsellerden oluşturulan offline referans paketi."
                    : vm.Note,
                ["primaryReferenceMapping"] = new JObject
                {
                    ["visibleImage"] = visibleFront,
                    ["uvImage"] = uvFront,
                    ["irImage"] = ir,
                    ["watermarkImage"] = watermark,
                    ["microPrintImage"] = micro
                },
                ["images"] = images,
                ["suggestedSecurityTerms"] = new JArray(
                    "DOC_BACKGROUND_PATTERN",
                    "DOC_GUILLOCHE",
                    "DOC_HOLDER_PORTRAIT",
                    "DOC_BARCODE",
                    "DOC_MICROPRINT",
                    "DOC_LAMINATE",
                    "DOC_PERSONALIZATION",
                    "DOC_ANTI_COPY_PATTERN")
            };

            var regions = BuildOfflineDefaultRegions(packageDir, visibleFront, vm.DocumentTypeTr);
            if (regions.Any())
                manifest["regions"] = regions;

            System.IO.File.WriteAllText(
                Path.Combine(packageDir, "manifest.json"),
                manifest.ToString(Newtonsoft.Json.Formatting.Indented),
                System.Text.Encoding.UTF8);
        }

        private static JArray BuildOfflineDefaultRegions(string packageDir, string visibleFront, string documentType)
        {
            var regions = new JArray();
            if (string.IsNullOrWhiteSpace(visibleFront)) return regions;

            try
            {
                var imagePath = Path.Combine(packageDir, visibleFront);
                using (var image = System.Drawing.Image.FromFile(imagePath))
                {
                    int w = image.Width;
                    int h = image.Height;

                    regions.Add(CreateManifestRegion(RegionType.FullPage, "Belgenin tamamı", 0, 0, w, h));

                    var type = (documentType ?? string.Empty).ToLowerInvariant();
                    if (type.Contains("pasaport") || type.Contains("passport"))
                    {
                        regions.Add(CreateManifestRegion(RegionType.Photo, "Portre alanı", (int)(w * 0.05), (int)(h * 0.28), (int)(w * 0.34), (int)(h * 0.43)));
                        regions.Add(CreateManifestRegion(RegionType.PassportNumber, "Pasaport numarası", (int)(w * 0.45), (int)(h * 0.10), (int)(w * 0.48), (int)(h * 0.10)));
                        regions.Add(CreateManifestRegion(RegionType.MrzLine, "MRZ satırları", (int)(w * 0.04), (int)(h * 0.72), (int)(w * 0.92), (int)(h * 0.20)));
                    }
                }
            }
            catch { }

            return regions;
        }

        private static JObject CreateManifestRegion(RegionType type, string name, int x, int y, int width, int height)
        {
            return new JObject
            {
                ["regionType"] = (int)type,
                ["regionTypeName"] = type.ToString(),
                ["customRegionName"] = name,
                ["x"] = x,
                ["y"] = y,
                ["width"] = width,
                ["height"] = height
            };
        }

        private static void AddManifestImage(JArray images, string file, string role, string layer, string description)
        {
            if (string.IsNullOrWhiteSpace(file)) return;
            images.Add(new JObject
            {
                ["file"] = file,
                ["role"] = role,
                ["layer"] = layer,
                ["descriptionTr"] = description
            });
        }

        private static IEnumerable<SelectListItem> GetCountryList()
        {
            return Sahtecilik.Helpers.CountryList.GetAll();
        }

        private void PopulateEditLists(ReferenceDocumentEditViewModel vm)
        {
            if (vm == null) return;

            vm.CountryList = GetCountryList();
            vm.DocumentTypeList = GetDocumentTypeList();
            vm.SharingScopeList = ReferenceDocumentAccessHelper.GetSharingScopeList(vm.SharingScope ?? "GateOnly");

            var doc = _service.GetById(vm.Id);
            if (doc == null) return;

            vm.ExistingVisibleImagePath = doc.VisibleImagePath;
            vm.ExistingUvImagePath = doc.UvImagePath;
            vm.ExistingIrImagePath = doc.IrImagePath;
            vm.ExistingWatermarkImagePath = doc.WatermarkImagePath;
            vm.ExistingMicroPrintImagePath = doc.MicroPrintImagePath;
        }

        private static IEnumerable<SelectListItem> GetDocumentTypeList()
        {
            return new[]
            {
                new SelectListItem { Value = "Umuma Mahsus Pasaport", Text = "Umuma Mahsus Pasaport" },
                new SelectListItem { Value = "Diplomatik Pasaport", Text = "Diplomatik Pasaport" },
                new SelectListItem { Value = "Servis Pasaportu", Text = "Servis Pasaportu" },
                new SelectListItem { Value = "Hizmet Pasaportu", Text = "Hizmet Pasaportu" },
                new SelectListItem { Value = "Haymatlas", Text = "Haymatlas" },
                new SelectListItem { Value = "Gemi Adamı Cüzdanı", Text = "Gemi Adamı Cüzdanı" },
                new SelectListItem { Value = "Kimlik Kartı", Text = "Kimlik Kartı" },
                new SelectListItem { Value = "Oturum İzin Kartı", Text = "Oturum İzin Kartı" },
                new SelectListItem { Value = "Vize", Text = "Vize" }
            };
        }

        private static OfflineReferencePackageCreateViewModel PrepareOfflinePackageCreateViewModel(OfflineReferencePackageCreateViewModel vm)
        {
            vm.CountryList = GetCountryList();
            vm.DocumentTypeList = GetDocumentTypeList();
            return vm;
        }

        private static OfflineReferencePackageEditViewModel PrepareOfflinePackageEditViewModel(OfflineReferencePackageEditViewModel vm)
        {
            vm.CountryList = GetCountryList();
            vm.DocumentTypeList = GetDocumentTypeList();
            return vm;
        }

        private string SaveUploadedFile(HttpPostedFileBase file, string prefix, int pdfPageNumber = 1)
        {
            if (file == null || file.ContentLength == 0) return null;

            var extension = Path.GetExtension(file.FileName).ToLowerInvariant();
            long maxUploadBytes = extension == ".pdf" ? 50L * 1024 * 1024 : 20L * 1024 * 1024;
            if (file.ContentLength > maxUploadBytes)
                throw new InvalidOperationException("Yüklenen dosya boyutu izin verilen sınırı aşıyor.");

            var uploadDir = UploadStorage.GetUploadDirectory("References");
            if (!IsAllowedUploadExtension(extension))
                throw new InvalidOperationException("Sadece .jpg, .jpeg, .png, .bmp, .tif, .tiff veya .pdf dosyaları yüklenebilir.");

            if (extension == ".pdf")
            {
                var signature = new byte[5];
                file.InputStream.Position = 0;
                int signatureRead = file.InputStream.Read(signature, 0, signature.Length);
                file.InputStream.Position = 0;
                if (signatureRead != 5 || System.Text.Encoding.ASCII.GetString(signature) != "%PDF-")
                    throw new InvalidOperationException("PDF dosyasının içerik imzası geçersiz.");

                var tempName = $"{prefix}_{Guid.NewGuid()}_temp.pdf";
                var tempPath = Path.Combine(uploadDir, tempName);
                file.SaveAs(tempPath);

                try
                {
                    Type pdfDocType = Type.GetType("PdfiumViewer.PdfDocument, PdfiumViewer");
                    if (pdfDocType == null)
                        throw new Exception("PdfiumViewer kütüphanesi bulunamadı!");

                    object pdfDoc = null;

                    try
                    {
                        pdfDoc = pdfDocType
                            .GetMethod("Load", new[] { typeof(string) })
                            .Invoke(null, new object[] { tempPath });

                        var pageCountProperty = pdfDocType.GetProperty("PageCount");
                        int pageCount = Convert.ToInt32(pageCountProperty.GetValue(pdfDoc, null));
                        if (pageCount <= 0 || pageCount > 100)
                            throw new InvalidOperationException("PDF sayfa sayısı izin verilen sınırın dışında (1-100).");

                        int pageIndex = Math.Max(0, pdfPageNumber - 1);

                        if (pageIndex >= pageCount)
                            throw new Exception($"Seçilen sayfa bulunamadı. PDF toplam {pageCount} sayfa.");

                        var finalName = $"{prefix}_{Guid.NewGuid()}.jpg";
                        var finalPath = Path.Combine(uploadDir, finalName);

                        using (var img = (System.Drawing.Image)pdfDocType
                            .GetMethod("Render", new[] { typeof(int), typeof(int), typeof(int), typeof(bool) })
                            .Invoke(pdfDoc, new object[] { pageIndex, 300, 300, true }))
                        {
                            if (img.Width <= 0 || img.Height <= 0 || img.Width > 12000 || img.Height > 12000
                                || (long)img.Width * img.Height > 40000000L)
                                throw new InvalidOperationException("PDF sayfa boyutları güvenli işleme sınırını aşıyor.");
                            img.Save(finalPath, System.Drawing.Imaging.ImageFormat.Jpeg);
                        }
                        if (new FileInfo(finalPath).Length > 20L * 1024 * 1024)
                        {
                            System.IO.File.Delete(finalPath);
                            throw new InvalidDataException("PDF sayfa görseli 20 MB sınırını aşıyor.");
                        }

                        return UploadStorage.ToUploadsVirtualPath("References", finalName);
                    }
                    finally
                    {
                        if (pdfDoc != null)
                        {
                            var disposeMethod = pdfDocType.GetMethod("Dispose");
                            if (disposeMethod != null)
                                disposeMethod.Invoke(pdfDoc, null);
                        }
                    }
                }
                catch (Exception ex)
                {
                    throw new Exception("PDF görüntüye çevrilemedi: " + ex.Message);
                }
                finally
                {
                    if (System.IO.File.Exists(tempPath))
                        System.IO.File.Delete(tempPath);
                }
            }

            var fileName = $"{prefix}_{Guid.NewGuid()}{extension}";
            var filePath = Path.Combine(uploadDir, fileName);
            file.SaveAs(filePath);
            using (var validatedImage = ProtectedReferenceImageService.LoadBitmapSafe(filePath))
            {
                if (validatedImage == null)
                {
                    try { System.IO.File.Delete(filePath); } catch { }
                    throw new InvalidOperationException("Dosya içeriği geçerli veya güvenli bir görsel değil.");
                }
            }

            return UploadStorage.ToUploadsVirtualPath("References", fileName);
        }

        private static void CopyRemoteResponseBounded(Stream source, Stream destination, long maxBytes)
        {
            byte[] buffer = new byte[81920];
            long total = 0;
            int read;
            while ((read = source.Read(buffer, 0, buffer.Length)) > 0)
            {
                total += read;
                if (total > maxBytes)
                    throw new InvalidDataException("Uzak kaynaktan indirilen dosya boyutu sınırı aşıyor.");
                destination.Write(buffer, 0, read);
            }
        }

        private string SaveFileFromUrl(string url, string prefix)
        {
            string _;
            return SaveFileFromUrl(url, prefix, out _, 1);
        }

        private string SaveFileFromUrl(string url, string prefix, out string error, int pdfPageNumber = 1)
        {
            error = null;
            if (string.IsNullOrWhiteSpace(url))
            {
                error = "URL boş.";
                return null;
            }
            if (url.Length > 2048)
            {
                error = "URL uzunluğu izin verilen sınırı aşıyor.";
                return null;
            }

            try
            {
                var uploadDir = UploadStorage.GetUploadDirectory("References");

                // .NET Framework & Polnet güvenli iletişim protokolleri yapılandırması
                Services.ReferenceScraperService.ConfigureSecurityProtocols();

                var normalizedUrl = url.Trim();
                if (!normalizedUrl.StartsWith("http://", StringComparison.OrdinalIgnoreCase) &&
                    !normalizedUrl.StartsWith("https://", StringComparison.OrdinalIgnoreCase))
                {
                    normalizedUrl = "http://" + normalizedUrl;
                }

                Uri uri;
                if (!Uri.TryCreate(normalizedUrl, UriKind.Absolute, out uri))
                {
                    error = "Geçersiz URL formatı.";
                    return null;
                }
                if (!ReferenceScraperService.IsPublicHttpUri(uri))
                {
                    error = "Bu URL güvenli bir genel internet adresi değil.";
                    return null;
                }

                string extFromPath = Path.GetExtension(uri.AbsolutePath ?? string.Empty)?.ToLowerInvariant();
                string contentType = null;

                // URL'den dosyayı indir.
                string tempPath = Path.Combine(uploadDir, $"{prefix}_{Guid.NewGuid()}_temp.bin");
                var request = (HttpWebRequest)WebRequest.Create(uri);
                try
                {
                    request.Proxy = WebRequest.GetSystemWebProxy();
                    request.Proxy.Credentials = null;
                }
                catch { }
                request.AllowAutoRedirect = false;
                request.Timeout = 25000;
                request.UserAgent = "Mozilla/5.0";

                using (var response = (HttpWebResponse)request.GetResponse())
                using (var rs = response.GetResponseStream())
                using (var fs = System.IO.File.Create(tempPath))
                {
                    contentType = (response.ContentType ?? string.Empty).ToLowerInvariant();
                    if (response.ContentLength > 50L * 1024 * 1024)
                        throw new InvalidDataException("Uzak dosya 50 MB sınırını aşıyor.");
                    if (rs == null) throw new Exception("URL yanıt akışı boş.");
                    CopyRemoteResponseBounded(rs, fs, 50L * 1024 * 1024);
                }

                bool isPdf = extFromPath == ".pdf" || contentType.Contains("application/pdf");

                if (isPdf)
                {
                    var pdfHeader = new byte[5];
                    using (var headerStream = System.IO.File.OpenRead(tempPath))
                    {
                        if (headerStream.Read(pdfHeader, 0, pdfHeader.Length) != pdfHeader.Length
                            || System.Text.Encoding.ASCII.GetString(pdfHeader) != "%PDF-")
                        {
                            System.IO.File.Delete(tempPath);
                            error = "Uzak kaynak geçerli bir PDF dosyası döndürmedi.";
                            return null;
                        }
                    }

                    string finalName = $"{prefix}_{Guid.NewGuid()}.jpg";
                    string finalPath = Path.Combine(uploadDir, finalName);

                    try
                    {
                        Type pdfDocType = Type.GetType("PdfiumViewer.PdfDocument, PdfiumViewer");
                        if (pdfDocType == null)
                            throw new Exception("PdfiumViewer kütüphanesi bulunamadı! PDF yükleyebilmek için PdfiumViewer.dll ve pdfium.dll dosyalarını projenin bin klasörüne atın.");

                        object pdfDoc = pdfDocType.GetMethod("Load", new[] { typeof(string) }).Invoke(null, new object[] { tempPath });
                        if (pdfDoc != null)
                        {
                            int pageCount = Convert.ToInt32(pdfDocType.GetProperty("PageCount").GetValue(pdfDoc, null));
                            if (pageCount <= 0 || pageCount > 100 || pdfPageNumber < 1 || pdfPageNumber > pageCount)
                                throw new InvalidDataException("PDF sayfa sayısı veya seçilen sayfa güvenli sınırın dışında.");

                            using (var img = (System.Drawing.Image)pdfDocType
     .GetMethod("Render", new[] { typeof(int), typeof(int), typeof(int), typeof(bool) })
     .Invoke(pdfDoc, new object[] { Math.Max(0, pdfPageNumber - 1), 300, 300, true }))
                            {
                                if (img.Width <= 0 || img.Height <= 0 || img.Width > 12000 || img.Height > 12000
                                    || (long)img.Width * img.Height > 40000000L)
                                    throw new InvalidDataException("PDF sayfa boyutları güvenli işleme sınırını aşıyor.");
                                img.Save(finalPath, System.Drawing.Imaging.ImageFormat.Jpeg);
                            }

                            var disposeMethod = pdfDocType.GetMethod("Dispose");
                            if (disposeMethod != null) disposeMethod.Invoke(pdfDoc, null);
                        }
                        if (System.IO.File.Exists(finalPath) && new FileInfo(finalPath).Length > 20L * 1024 * 1024)
                        {
                            System.IO.File.Delete(finalPath);
                            throw new InvalidDataException("PDF sayfa görseli 20 MB sınırını aşıyor.");
                        }
                    }
                    catch (Exception ex)
                    {
                        if (System.IO.File.Exists(tempPath)) System.IO.File.Delete(tempPath);
                        throw new Exception("PDF görüntüye çevrilemedi: " + ex.Message);
                    }

                    if (System.IO.File.Exists(tempPath)) System.IO.File.Delete(tempPath);
                    return UploadStorage.ToUploadsVirtualPath("References", finalName);
                }
                else
                {
                    string finalExt = extFromPath;
                    if (string.IsNullOrWhiteSpace(finalExt) || finalExt.Length > 5)
                    {
                        if (contentType.Contains("png")) finalExt = ".png";
                        else if (contentType.Contains("jpeg") || contentType.Contains("jpg")) finalExt = ".jpg";
                        else if (contentType.Contains("bmp")) finalExt = ".bmp";
                        else if (contentType.Contains("tiff") || contentType.Contains("tif")) finalExt = ".tif";
                        else finalExt = ".jpg";
                    }

                    if (contentType.Contains("text/html") || extFromPath == ".html" || extFromPath == ".htm")
                    {
                        try
                        {
                            string htmlStr = System.IO.File.ReadAllText(tempPath);
                            var candidateUrls = ReferenceScraperService.ExtractImageUrlsFromHtml(htmlStr, uri);
                            if (candidateUrls.Count > 0)
                            {
                                string firstImgUrl = System.Linq.Enumerable.First(candidateUrls);
                                if (System.IO.File.Exists(tempPath)) System.IO.File.Delete(tempPath);
                                return SaveFileFromUrl(firstImgUrl, prefix, out error, pdfPageNumber);
                            }
                        }
                        catch { }
                    }

                    if (!IsAllowedImageExtension(finalExt))
                    {
                        if (System.IO.File.Exists(tempPath)) System.IO.File.Delete(tempPath);
                        error = "URL geçerli bir görsel veya PDF dosyası döndürmüyor.";
                        return null;
                    }

                    byte[] rawBytes = System.IO.File.ReadAllBytes(tempPath);
                    byte[] jpegBytes = ProtectedReferenceImageService.ConvertToJpegBytes(rawBytes, 92L);
                    if (jpegBytes == null || jpegBytes.Length == 0)
                    {
                        if (System.IO.File.Exists(tempPath)) System.IO.File.Delete(tempPath);
                        error = "Uzak kaynağın içeriği geçerli veya güvenli bir görsel değil.";
                        return null;
                    }

                    string finalNameJpg = $"{prefix}_{Guid.NewGuid()}.jpg";
                    string finalPathJpg = Path.Combine(uploadDir, finalNameJpg);
                    System.IO.File.WriteAllBytes(finalPathJpg, jpegBytes);
                    if (System.IO.File.Exists(tempPath)) System.IO.File.Delete(tempPath);
                    return UploadStorage.ToUploadsVirtualPath("References", finalNameJpg);
                }
            }
            catch (WebException wex)
            {
                error = wex.Status == WebExceptionStatus.Timeout 
                    ? "İşlem zaman aşımına uğradı (URL yanıt vermiyor veya dosya çok büyük)." 
                    : $"Ağ hatası: {wex.Message}";
                return null;
            }
            catch (Exception ex)
            {
                error = ex.Message;
                return null;
            }
        }
                [HttpPost]
        [Authorize(Roles = "Admin,Teacher")]
        public JsonResult PreviewPdfPagesFromUrl(string pdfUrl)
        {
            return PreviewMediaFromUrl(pdfUrl);
        }

        [HttpPost]
        [Authorize(Roles = "Admin,Teacher")]
        public JsonResult PreviewMediaFromUrl(string mediaUrl)
        {
            var uploadDir = UploadStorage.GetUploadDirectory("References");
            var result = ReferenceScraperService.ScrapeMediaUrl(mediaUrl, uploadDir);
            return JsonLarge(result);
        }

        private JsonResult JsonLarge(object data)
        {
            return new JsonResult
            {
                Data = data,
                JsonRequestBehavior = JsonRequestBehavior.DenyGet,
                MaxJsonLength = int.MaxValue,
                RecursionLimit = 100
            };
        }

        private static bool IsAllowedUploadExtension(string extension)
        {
            return string.Equals(extension, ".jpg", StringComparison.OrdinalIgnoreCase)
                || string.Equals(extension, ".jpeg", StringComparison.OrdinalIgnoreCase)
                || string.Equals(extension, ".png", StringComparison.OrdinalIgnoreCase)
                || string.Equals(extension, ".bmp", StringComparison.OrdinalIgnoreCase)
                || string.Equals(extension, ".tif", StringComparison.OrdinalIgnoreCase)
                || string.Equals(extension, ".tiff", StringComparison.OrdinalIgnoreCase)
                || string.Equals(extension, ".pdf", StringComparison.OrdinalIgnoreCase);
        }

        private static bool IsAllowedImageExtension(string extension)
        {
            return string.Equals(extension, ".jpg", StringComparison.OrdinalIgnoreCase)
                || string.Equals(extension, ".jpeg", StringComparison.OrdinalIgnoreCase)
                || string.Equals(extension, ".png", StringComparison.OrdinalIgnoreCase)
                || string.Equals(extension, ".webp", StringComparison.OrdinalIgnoreCase)
                || string.Equals(extension, ".bmp", StringComparison.OrdinalIgnoreCase)
                || string.Equals(extension, ".tif", StringComparison.OrdinalIgnoreCase)
                || string.Equals(extension, ".tiff", StringComparison.OrdinalIgnoreCase);
        }

        private sealed class AutoPackageImageRoles
        {
            public string VisibleFront { get; set; }
            public string VisibleBack { get; set; }
            public string UvFront { get; set; }
            public string Ir { get; set; }
            public string Watermark { get; set; }
            public string MicroPrint { get; set; }
            public string DetailData { get; set; }
            public string DetailPortrait { get; set; }
        }

        private sealed class AutoImageCandidate
        {
            public HttpPostedFileBase File { get; set; }
            public string OriginalFileName { get; set; }
            public string Extension { get; set; }
            public int Width { get; set; }
            public int Height { get; set; }
            public int Area { get; set; }
            public double Brightness { get; set; }
            public double GreenDominance { get; set; }
        }

        #region Optical Reader Endpoints (3M & Regula)

        [HttpPost]
        [Authorize]
        public JsonResult ConnectOpticalReader(string deviceType = "auto")
        {
            return Json(OpticalDeviceManager.ConnectDevice(deviceType));
        }

        [HttpGet]
        [Authorize]
        public JsonResult GetOpticalReaderStatus()
        {
            return Json(OpticalDeviceManager.GetStatus(), JsonRequestBehavior.AllowGet);
        }

        [HttpPost]
        [Authorize]
        public JsonResult ProcessOpticalScan(string rawData, string visBase64 = null)
        {
            return Json(OpticalDeviceManager.ProcessScan(rawData, _dbContext, visBase64));
        }

        [HttpPost]
        [Authorize]
        public JsonResult AutoDetectDocument(HttpPostedFileBase image, string rawMrz)
        {
            try
            {
                if (!string.IsNullOrWhiteSpace(rawMrz))
                {
                    return Json(OpticalDeviceManager.ProcessScan(rawMrz, _dbContext));
                }

                if (image != null && image.ContentLength > 0)
                {
                    var uploadDir = UploadStorage.GetUploadDirectory("TempMrz");
                    var tempFile = Path.Combine(uploadDir, $"mrz_ref_{Guid.NewGuid():N}.jpg");
                    image.SaveAs(tempFile);

                    try
                    {
                        var scanResult = DocumentMrzScannerService.ScanAndMatch(tempFile, _dbContext);
                        return Json(new
                        {
                            success = scanResult.Success,
                            summary = scanResult.Summary,
                            documentType = scanResult.DocumentType,
                            country = scanResult.IssuingCountry,
                            documentNumber = scanResult.DocumentNumber,
                            fullName = scanResult.FullName,
                            surname = scanResult.Surname,
                            givenNames = scanResult.GivenNames,
                            birthDate = scanResult.BirthDate,
                            expiryDate = scanResult.ExpiryDate,
                            personalNumber = scanResult.PersonalNumber,
                            sex = scanResult.Sex,
                            matchedRefId = scanResult.MatchedReferenceDocumentId,
                            matchedRefName = scanResult.MatchedReferenceDocumentName,
                            allChecksPassed = scanResult.AllChecksPassed,
                            findings = scanResult.Findings
                        });
                    }
                    finally
                    {
                        try { if (System.IO.File.Exists(tempFile)) System.IO.File.Delete(tempFile); } catch { }
                    }
                }

                return Json(new { success = false, message = "Görsel veya MRZ verisi gönderilmedi." });
            }
            catch (Exception ex)
            {
                return Json(new { success = false, message = "Otomatik analiz hatası: " + ex.Message });
            }
        }

        [HttpPost]
        [Authorize]
        public JsonResult ExtractForensicFeature(string visBase64, string irBase64, string featureType, int? x, int? y, int? width, int? height)
        {
            try
            {
                if (string.Equals(featureType, "watermark", StringComparison.OrdinalIgnoreCase))
                {
                    string res = ForensicFeatureExtractor.ExtractWatermarkBase64(visBase64, irBase64, null, x, y, width, height);
                    return Json(new { success = !string.IsNullOrWhiteSpace(res), imageBase64 = res });
                }
                else
                {
                    string res = ForensicFeatureExtractor.ExtractMicroprintBase64(visBase64, x, y, width, height);
                    return Json(new { success = !string.IsNullOrWhiteSpace(res), imageBase64 = res });
                }
            }
            catch (Exception ex)
            {
                return Json(new { success = false, message = ex.Message });
            }
        }

        [HttpPost]
        [Authorize]
        public JsonResult ScanOpticalReaderWithImages(string deviceType = "auto")
        {
            return JsonLarge(OpticalDeviceManager.ScanWithImages(_dbContext, deviceType));
        }

        [HttpGet]
        [Authorize(Roles = "Admin,Teacher")]
        public ActionResult DownloadBridgePackage()
        {
            try
            {
                var appData = Server.MapPath("~/App_Data");
                var bridgeExe = Path.Combine(appData, "EgmReaderBridge.exe");
                var bridgeBat = Path.Combine(appData, "KOPRU_KUR.bat");
                if (!System.IO.File.Exists(bridgeBat)) bridgeBat = Path.Combine(appData, "Masaustu_Kopru_Kur.bat");

                using (var ms = new MemoryStream())
                {
                    using (var archive = new System.IO.Compression.ZipArchive(ms, System.IO.Compression.ZipArchiveMode.Create, true))
                    {
                        if (System.IO.File.Exists(bridgeBat))
                        {
                            var entry = archive.CreateEntry("KOPRU_KUR.bat", System.IO.Compression.CompressionLevel.Optimal);
                            using (var entryStream = entry.Open())
                            using (var fileStream = System.IO.File.OpenRead(bridgeBat))
                            {
                                fileStream.CopyTo(entryStream);
                            }
                        }

                        if (System.IO.File.Exists(bridgeExe))
                        {
                            var entry = archive.CreateEntry("EgmReaderBridge.exe", System.IO.Compression.CompressionLevel.Optimal);
                            using (var entryStream = entry.Open())
                            using (var fileStream = System.IO.File.OpenRead(bridgeExe))
                            {
                                fileStream.CopyTo(entryStream);
                            }
                        }

                        var readmeEntry = archive.CreateEntry("KULLANIM_KILAVUZU.txt", System.IO.Compression.CompressionLevel.Optimal);
                        using (var entryStream = readmeEntry.Open())
                        using (var writer = new StreamWriter(entryStream, System.Text.Encoding.UTF8))
                        {
                            writer.WriteLine("====================================================================");
                            writer.WriteLine("  EGM ADLI BELGE VE PASAPORT INCELEME SISTEMI");
                            writer.WriteLine("  Masaustu Optik Okuyucu Donanim Koprusu (3M & Regula)");
                            writer.WriteLine("====================================================================");
                            writer.WriteLine();
                            writer.WriteLine("KURULUM COK BASITTIR (YALNIZCA 1 DEFA YAPILIR):");
                            writer.WriteLine();
                            writer.WriteLine("1. Bu klasordeki 'KOPRU_KUR.bat' dosyasina cift tiklayiniz.");
                            writer.WriteLine("   (Veya dogrudan EgmReaderBridge.exe dosyasina cift tiklayiniz)");
                            writer.WriteLine("2. Kurulum 2 saniyede tamamlanir ve kopru arka planda sessizce calisir.");
                            writer.WriteLine("3. Bilgisayar her acildiginda otomatik olarak devreye girer.");
                            writer.WriteLine();
                            writer.WriteLine("ONEMLI NOTLAR:");
                            writer.WriteLine("* Kesinlikle Yonetici (Admin) yetkisi gerekmez!");
                            writer.WriteLine("* Herhangi bir sifre veya onay sormaz.");
                            writer.WriteLine("* Kurulumdan sonra web sayfasina donup 'Optik Okuyucuya Baglan' ve");
                            writer.WriteLine("  'Belgeyi Oku & Tara' butonlarini kullanabilirsiniz.");
                            writer.WriteLine("====================================================================");
                        }
                    }

                    return File(ms.ToArray(), "application/zip", "EgmOptikOkuyucuKoprusu.zip");
                }
            }
            catch (Exception ex)
            {
                return Content("Köprü paketi oluşturulamadı: " + ex.Message);
            }
        }

        private string SaveBase64Image(string base64Data, string prefix)
        {
            if (string.IsNullOrWhiteSpace(base64Data)) return null;
            try
            {
                string cleanBase64 = base64Data;
                if (cleanBase64.Length > 28 * 1024 * 1024)
                    throw new InvalidOperationException("Base64 görsel boyutu izin verilen sınırı aşıyor.");
                int commaIdx = cleanBase64.IndexOf(',');
                if (commaIdx >= 0)
                {
                    cleanBase64 = cleanBase64.Substring(commaIdx + 1);
                }
                byte[] bytes = Convert.FromBase64String(cleanBase64);
                if (bytes == null || bytes.Length == 0 || bytes.Length > 20 * 1024 * 1024)
                    throw new InvalidOperationException("Base64 görsel boyutu izin verilen sınırı aşıyor.");
                using (var validatedImage = ProtectedReferenceImageService.LoadBitmapSafe(bytes))
                {
                    if (validatedImage == null)
                        throw new InvalidOperationException("Base64 içeriği geçerli veya güvenli bir görsel değil.");
                }

                // Auto-convert to standard JPEG (handles WebP, PNG, BMP, etc.)
                byte[] jpegBytes = ProtectedReferenceImageService.ConvertToJpegBytes(bytes, 92L) ?? bytes;

                string uploadDir = UploadStorage.GetUploadDirectory("References");
                string fileName = $"ref_{prefix}_{Guid.NewGuid():N}.jpg";
                string fullPath = Path.Combine(uploadDir, fileName);
                System.IO.File.WriteAllBytes(fullPath, jpegBytes);
                return $"~/Uploads/References/{fileName}";
            }
            catch (Exception ex)
            {
                System.Diagnostics.Trace.WriteLine("Base64 save error: " + ex.Message);
                throw new InvalidOperationException("Base64 referans görseli kaydedilemedi veya doğrulanamadı.", ex);
            }
        }

                #region CEZAM Reference Package Transfer (Export / Import .refpkg / .zip)

        [HttpGet]
        [Authorize(Roles = "Admin,Teacher,Student")]
        public ActionResult ExportPackage(int id)
        {
            var document = _service.GetById(id);
            if (document == null)
                return HttpNotFound("Referans belge bulunamadı.");
            if (!CanViewDocument(document))
                return new HttpStatusCodeResult(403, "Bu referans belgeyi dışa aktarma yetkiniz bulunmuyor.");

            var result = ReferencePackageTransferService.ExportPackage(id, _dbContext);
            if (result.bytes == null || result.bytes.Length == 0)
            {
                return HttpNotFound("Referans belge paketi oluşturulamadı veya belge bulunamadı.");
            }

            return File(result.bytes, "application/octet-stream", result.fileName);
        }

        [HttpGet]
        [Authorize(Roles = "Admin")]
        public ActionResult ExportAllPackages()
        {
            var result = ReferencePackageTransferService.ExportAllPackages(_dbContext);
            if (result.bytes == null || result.bytes.Length == 0)
            {
                TempData["ErrorMessage"] = "Dışa aktarılacak referans belge bulunamadı.";
                return RedirectToAction("Index");
            }

            return File(result.bytes, "application/zip", result.fileName);
        }

        [HttpPost]
        [Authorize(Roles = "Admin,Teacher")]
        public ActionResult ImportPackage(HttpPostedFileBase packageFile)
        {
            if (packageFile != null && packageFile.ContentLength > 50 * 1024 * 1024)
            {
                TempData["ErrorMessage"] = "Referans paketi 50 MB sınırını aşıyor.";
                return RedirectToAction("Create");
            }
            if (packageFile == null || packageFile.ContentLength == 0)
            {
                TempData["ErrorMessage"] = "Lütfen geçerli bir .refpkg veya .zip paketi seçiniz.";
                return RedirectToAction("Index");
            }

            try
            {
                string currentUser = CurrentUserFullName;
                var importedDoc = ReferencePackageTransferService.ImportPackage(packageFile.InputStream, currentUser, CurrentUserSicil, CurrentUserGate, _dbContext);
                TempData["SuccessMessage"] = $"Paket başarıyla içe aktarıldı: {importedDoc.Country} – {importedDoc.DocumentType}";
                return RedirectToAction("Details", new { id = importedDoc.Id });
            }
            catch (System.Data.Entity.Validation.DbEntityValidationException dbEx)
            {
                var errors = string.Join("; ", dbEx.EntityValidationErrors
                    .SelectMany(x => x.ValidationErrors)
                    .Select(x => $"{x.PropertyName}: {x.ErrorMessage}"));
                TempData["ErrorMessage"] = "Paket doğrulama hatası: " + errors;
                return RedirectToAction("Index");
            }
            catch (Exception ex)
            {
                TempData["ErrorMessage"] = "Paket içe aktarılırken hata oluştu: " + ex.Message;
                return RedirectToAction("Index");
            }
        }

        [HttpPost]
        [Authorize(Roles = "Admin,Teacher")]
        public JsonResult ExtractPackageForCreate()
        {
            try
            {
                if (Request.Files.Count == 0 || Request.Files[0] == null || Request.Files[0].ContentLength == 0)
                {
                    return Json(new { success = false, message = "Lütfen bir .refpkg dosyası seçiniz." });
                }

                var file = Request.Files[0];
                if (file.ContentLength > 50 * 1024 * 1024)
                    return Json(new { success = false, message = "Referans paketi 50 MB sınırını aşıyor." });
                var preview = ReferencePackageTransferService.ExtractPackageForPreview(file.InputStream);

                return JsonLarge(new
                {
                    success = true,
                    data = preview
                });
            }
            catch (Exception ex)
            {
                return Json(new { success = false, message = "Paket çözümlenirken hata oluştu: " + ex.Message });
            }
        }

        #endregion

        #region URL Tabanlı Paket Oluşturma (External Sources - EdisonTD vb.)

        [HttpGet]
        [Authorize(Roles = "Admin,Teacher")]
        public ActionResult ImportFromUrl(string url = null)
        {
            ViewBag.PreloadUrl = url ?? string.Empty;
            ViewBag.CountryList = GetCountryList();
            ViewBag.DocumentTypeList = GetDocumentTypeList();
            return View();
        }

        /// <summary>
        /// URL'den görsel önizlemesi — ReferenceScraperService pipeline'ını (HandleEdisonTdUrl dahil) kullanır.
        /// </summary>
        [HttpPost]
        [Authorize(Roles = "Admin,Teacher")]
        public JsonResult PreviewFromUrl(string sourceUrl)
        {
            if (string.IsNullOrWhiteSpace(sourceUrl))
            {
                return new JsonResult
                {
                    Data = new { success = false, message = "URL gereklidir." },
                    JsonRequestBehavior = JsonRequestBehavior.AllowGet,
                    MaxJsonLength = int.MaxValue
                };
            }

            var uploadDir = UploadStorage.GetUploadDirectory("References");
            var result = ReferenceScraperService.ScrapeMediaUrl(sourceUrl, uploadDir);
            return new JsonResult
            {
                Data = result,
                JsonRequestBehavior = JsonRequestBehavior.AllowGet,
                MaxJsonLength = int.MaxValue
            };
        }

        /// <summary>
        /// URL'den çekilen ve kullanıcının katman atadığı base64 görsellerden offline paket oluşturur.
        /// Payload JSON içinde: source, sourceDocumentDetailsId, countryTr, documentTypeTr, note,
        /// ve images dizisi [{layer, imageBase64}] beklenir.
        /// </summary>
        [HttpPost]
        [ValidateAntiForgeryToken]
        [Authorize(Roles = "Admin,Teacher")]
        public ActionResult CreatePackageFromUrl(string payloadJson)
        {
            if (string.IsNullOrWhiteSpace(payloadJson))
            {
                TempData["ErrorMessage"] = "Paket verisi eksik.";
                return RedirectToAction("ImportFromUrl");
            }

            JObject payload;
            try { payload = JObject.Parse(payloadJson); }
            catch
            {
                TempData["ErrorMessage"] = "Paket verisi geçersiz JSON.";
                return RedirectToAction("ImportFromUrl");
            }

            var source      = ((string)payload["source"]   ?? "EdisonTD").Trim();
            var sourceId    = ((string)payload["sourceDocumentDetailsId"] ?? GetNextOfflinePackageSourceId(source)).Trim();
            var countryTr   = ((string)payload["countryTr"] ?? "").Trim();
            var docTypeTr   = ((string)payload["documentTypeTr"] ?? "").Trim();
            var note        = ((string)payload["note"] ?? "").Trim();
            var images      = payload["images"] as JArray ?? new JArray();

            if (string.IsNullOrWhiteSpace(countryTr) || string.IsNullOrWhiteSpace(docTypeTr))
            {
                TempData["ErrorMessage"] = "Ülke ve belge tipi zorunludur.";
                return RedirectToAction("ImportFromUrl");
            }

            if (!images.Any())
            {
                TempData["ErrorMessage"] = "En az bir görsel seçilmelidir.";
                return RedirectToAction("ImportFromUrl");
            }

            try
            {
                var packageId  = BuildPackageId(source, sourceId, countryTr, docTypeTr);
                var root       = UploadStorage.GetAppDataDirectory("OfflineReferenceImages");
                var packageDir = Path.Combine(root, source, packageId);
                Directory.CreateDirectory(packageDir);

                // Layer → dosya adı eşlemesi
                var layerFileMap = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase)
                {
                    { "vis_front",                   null },
                    { "vis_back_mrz_barcode",         null },
                    { "uv_front",                    null },
                    { "uv254",                       null },
                    { "uv313",                       null },
                    { "ir",                          null },
                    { "ir_luminescence",             null },
                    { "watermark",                   null },
                    { "microprint",                  null },
                    { "coaxial",                      null },
                    { "oblique",                      null },
                    { "anti_stokes",                  null },
                    { "ovd_angle",                    null },
                    { "cover",                        null },
                    { "binding",                      null },
                    { "other",                        null },
                    { "detail_data_area",             null },
                    { "detail_portrait_security_pattern", null },
                };

                int extraIdx = 1;
                foreach (var imgToken in images.OfType<JObject>())
                {
                    var layer  = ((string)imgToken["layer"]  ?? "").Trim();
                    var b64Raw = ((string)imgToken["imageBase64"] ?? "").Trim();

                    if (string.IsNullOrWhiteSpace(b64Raw)) continue;

                    // "data:image/jpeg;base64,..." → sadece base64 kısmını al
                    string b64Data = b64Raw;
                    int commaIdx = b64Raw.IndexOf(',');
                    if (commaIdx >= 0) b64Data = b64Raw.Substring(commaIdx + 1);

                    byte[] imgBytes;
                    try { imgBytes = Convert.FromBase64String(b64Data); }
                    catch { continue; }

                    // Dosya adını belirle
                    string baseName = layer == "other" ? $"extra_{extraIdx++}" :
                        (layerFileMap.ContainsKey(layer) ? layer : $"extra_{extraIdx++}");
                    string fileName = baseName + ".jpg";
                    string filePath = Path.Combine(packageDir, fileName);

                    // JPEG'e dönüştür ve kaydet
                    byte[] jpegBytes = ProtectedReferenceImageService.ConvertToJpegBytes(imgBytes, 98L) ?? imgBytes;
                    System.IO.File.WriteAllBytes(filePath, jpegBytes);

                    if (layerFileMap.ContainsKey(layer) && layerFileMap[layer] == null)
                        layerFileMap[layer] = fileName;
                }

                string visibleFront = layerFileMap["vis_front"];
                if (string.IsNullOrWhiteSpace(visibleFront))
                {
                    // İlk kayıt edilen görseli vis_front olarak kullan
                    visibleFront = Directory.GetFiles(packageDir, "*.jpg")
                        .Select(Path.GetFileName)
                        .FirstOrDefault();
                }

                if (string.IsNullOrWhiteSpace(visibleFront))
                {
                    TempData["ErrorMessage"] = "Paket klasörüne hiç görsel kaydedilemedi.";
                    return RedirectToAction("ImportFromUrl");
                }

                var vmCreate = new OfflineReferencePackageCreateViewModel
                {
                    Source = source,
                    SourceDocumentDetailsId = sourceId,
                    CountryTr = countryTr,
                    DocumentTypeTr = docTypeTr,
                    Note = string.IsNullOrWhiteSpace(note)
                        ? $"URL'den aktarılan offline referans paketi. Kaynak: {source} #{sourceId}"
                        : note
                };

                WriteOfflineManifest(
                    packageDir, packageId, vmCreate,
                    visibleFront,
                    layerFileMap["vis_back_mrz_barcode"],
                    layerFileMap["uv_front"],
                    layerFileMap["ir"],
                    layerFileMap["watermark"],
                    layerFileMap["microprint"],
                    layerFileMap["detail_data_area"],
                    layerFileMap["detail_portrait_security_pattern"]);

                AppendUrlAdditionalImagesToManifest(packageDir, layerFileMap, images);

                LogSahtecilikAktivite("URL Paket Oluşturma", countryTr, null, docTypeTr,
                    $"URL'den offline paket oluşturuldu: {packageId}");

                TempData["SuccessMessage"] = $"Offline paket oluşturuldu: {packageId}. Artık referans belgeye aktarabilirsiniz.";
                return RedirectToAction("OfflinePackages");
            }

            catch (Exception ex)
            {
                TempData["ErrorMessage"] = "Paket oluşturulamadı: " + ex.Message;
                return RedirectToAction("ImportFromUrl");
            }
        }

        private static void AppendUrlAdditionalImagesToManifest(string packageDir, IDictionary<string, string> files, JArray sourceImages)
        {
            var manifestPath = Path.Combine(packageDir, "manifest.json");
            if (!System.IO.File.Exists(manifestPath)) return;
            var manifest = JObject.Parse(System.IO.File.ReadAllText(manifestPath, System.Text.Encoding.UTF8));
            var additional = manifest["additionalImages"] as JArray ?? new JArray();
            var standard = new HashSet<string>(StringComparer.OrdinalIgnoreCase)
            {
                "vis_front", "vis_back_mrz_barcode", "uv_front", "ir", "watermark", "microprint",
                "detail_data_area", "detail_portrait_security_pattern"
            };
            int index = 1;
            foreach (var item in files)
            {
                if (standard.Contains(item.Key) || string.IsNullOrWhiteSpace(item.Value)) continue;
                var source = sourceImages.OfType<JObject>().FirstOrDefault(x =>
                    string.Equals((string)x["layer"], item.Key, StringComparison.OrdinalIgnoreCase));
                var title = (string)source?["layerName"];
                if (string.IsNullOrWhiteSpace(title)) title = item.Key;
                additional.Add(new JObject
                {
                    ["channelType"] = (int)MapUrlLayerChannel(item.Key),
                    ["channelTypeName"] = MapUrlLayerChannel(item.Key).ToString(),
                    ["title"] = title,
                    ["archiveFileName"] = item.Value,
                    ["description"] = "URL içe aktarma özel adli katmanı",
                    ["sortOrder"] = index++
                });
            }
            if (additional.Any()) manifest["additionalImages"] = additional;
            System.IO.File.WriteAllText(manifestPath, manifest.ToString(Newtonsoft.Json.Formatting.Indented), System.Text.Encoding.UTF8);
        }

        private static SpectralChannelType MapUrlLayerChannel(string layer)
        {
            switch ((layer ?? "").ToLowerInvariant())
            {
                case "uv254": return SpectralChannelType.Uv254;
                case "uv313": return SpectralChannelType.Uv313;
                case "coaxial": return SpectralChannelType.Coaxial;
                case "oblique": return SpectralChannelType.Oblique;
                case "ir_luminescence": return SpectralChannelType.IrLuminescence;
                case "anti_stokes": return SpectralChannelType.AntiStokes;
                case "ovd_angle": return SpectralChannelType.OvdAngle;
                case "cover": return SpectralChannelType.Cover;
                case "binding": return SpectralChannelType.Binding;
                default: return SpectralChannelType.Other;
            }
        }

        #endregion


        #endregion
    }
}
