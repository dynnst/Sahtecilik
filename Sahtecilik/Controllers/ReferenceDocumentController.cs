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
        private string CurrentUserSicil    => User?.Identity?.Name ?? string.Empty;
        private string CurrentUserName     => CurrentUserSicil;  // geriye dönük uyumluluk
        private string CurrentUserFullName => (Session?["UserFullName"] ?? CurrentUserSicil ?? string.Empty).ToString();

        private bool CanEditDocument(ReferenceDocument doc)
        {
            if (doc == null) return false;
            if (IsAdmin) return true;
            if (!IsTeacher) return false;

            return string.Equals(doc.CreatedBy, CurrentUserFullName, StringComparison.OrdinalIgnoreCase)
                || string.Equals(doc.CreatedBy, CurrentUserSicil, StringComparison.OrdinalIgnoreCase);
        }

        // GET: ReferenceDocument
        public ActionResult Index()
        {
            var documents = _service.GetAll();
            ViewBag.UserRole = Session["UserRole"];
            ViewBag.IsAdmin = IsAdmin;
            ViewBag.IsTeacher = IsTeacher;
            ViewBag.IsStudent = IsStudent;
            ViewBag.CurrentUserFullName = CurrentUserFullName;
            ViewBag.CurrentUserName = CurrentUserName;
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
        public ActionResult OfflinePackageImage(string packageKey, string file)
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
            var bytes = ProtectedReferenceImageService.BuildWatermarkedJpeg(
                path,
                GetWatermarkUserLabel(),
                "Offline Paket",
                file);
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
                return RedirectToAction("Index");

            var doc = _service.GetByIdWithRegions(id.Value);
            if (doc == null) return HttpNotFound();

            RepairOfflineImportImages(doc);

            var vm = new ReferenceDocumentDetailsViewModel
            {
                Document = doc,
                Regions = doc.Regions,
                CanEdit = CanEditDocument(doc),
                IsStudent = IsStudent
            };
            ViewBag.OfflinePackageImages = LoadOfflinePackageRoleImages(doc.Description);
            return View(vm);
        }

        [Authorize(Roles = "Admin,Teacher,Student")]
        public ActionResult Image(int? id, string layer, string path)
        {
            var doc = id.HasValue
                ? _service.GetById(id.Value)
                : FindReferenceDocumentByPath(path);
            if (doc == null)
                return HttpNotFound();

            var resolvedLayer = ResolveReferenceLayer(layer, path, doc);
            var virtualPath = GetReferenceImagePath(doc, resolvedLayer);
            var physicalPath = ResolveReferenceImagePath(virtualPath);
            if (string.IsNullOrWhiteSpace(physicalPath) || !System.IO.File.Exists(physicalPath))
                return HttpNotFound();

            var documentLabel = doc.DocumentType + " - " + doc.Country + " #" + doc.Id;
            var layerLabel = GetReferenceLayerLabel(resolvedLayer);

            ApplyProtectedImageHeaders();
            ProtectedReferenceImageService.LogAccess(GetWatermarkUserLabel(), documentLabel, layerLabel, physicalPath);

            var bytes = ProtectedReferenceImageService.BuildWatermarkedJpeg(
                physicalPath,
                GetWatermarkUserLabel(),
                documentLabel,
                layerLabel);

            return File(bytes, "image/jpeg");
        }

        // GET: ReferenceDocument/Create
        [Authorize(Roles = "Admin,Teacher")]
        public ActionResult Create()
        {
            return View(new ReferenceDocumentCreateViewModel { CountryList = GetCountryList() });
        }

        // POST: ReferenceDocument/Create
        [HttpPost]
        [ValidateAntiForgeryToken]
        [Authorize(Roles = "Admin,Teacher")]
        public ActionResult Create(ReferenceDocumentCreateViewModel vm)
        {
            vm = vm ?? new ReferenceDocumentCreateViewModel();
            if (!ModelState.IsValid)
            {
                vm.CountryList = GetCountryList();
                return View(vm);
            }

            string currentUser = CurrentUserFullName;

            var doc = new ReferenceDocument
            {
                DocumentType = vm.DocumentType,
                Country = vm.Country,
                Description = vm.Description,
                CreatedBy = currentUser,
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
                return View(vm);
            }

            if (doc.VisibleImagePath == null && doc.UvImagePath == null && doc.IrImagePath == null
                && doc.WatermarkImagePath == null && doc.MicroPrintImagePath == null)
            {
                ModelState.AddModelError(string.Empty, "En az bir görsel veya PDF URL'si yüklenmelidir.");

                if (urlErrors.Any())
                    ModelState.AddModelError(string.Empty, "URL hataları: " + string.Join(" | ", urlErrors));

                vm.CountryList = GetCountryList();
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

        // GET: ReferenceDocument/Edit/5
        [Authorize(Roles = "Admin,Teacher")]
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
                ExistingVisibleImagePath = doc.VisibleImagePath,
                ExistingUvImagePath = doc.UvImagePath,
                ExistingIrImagePath = doc.IrImagePath,
                ExistingWatermarkImagePath = doc.WatermarkImagePath,
                ExistingMicroPrintImagePath = doc.MicroPrintImagePath,
                CountryList = GetCountryList(),
                DocumentTypeList = GetDocumentTypeList()
            };
            return View(vm);
        }

        // POST: ReferenceDocument/Edit/5
        [HttpPost]
        [ValidateAntiForgeryToken]
        [Authorize(Roles = "Admin,Teacher")]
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

            if (vm.VisibleImage != null && vm.VisibleImage.ContentLength > 0)
                doc.VisibleImagePath = SaveUploadedFile(vm.VisibleImage, "visible");
            else if (!string.IsNullOrWhiteSpace(vm.VisibleImageUrl))
                doc.VisibleImagePath = SaveFileFromUrl(vm.VisibleImageUrl, "visible");

            if (vm.UvImage != null && vm.UvImage.ContentLength > 0)
                doc.UvImagePath = SaveUploadedFile(vm.UvImage, "uv");
            else if (!string.IsNullOrWhiteSpace(vm.UvImageUrl))
                doc.UvImagePath = SaveFileFromUrl(vm.UvImageUrl, "uv");

            if (vm.IrImage != null && vm.IrImage.ContentLength > 0)
                doc.IrImagePath = SaveUploadedFile(vm.IrImage, "ir");
            else if (!string.IsNullOrWhiteSpace(vm.IrImageUrl))
                doc.IrImagePath = SaveFileFromUrl(vm.IrImageUrl, "ir");

            if (vm.WatermarkImage != null && vm.WatermarkImage.ContentLength > 0)
                doc.WatermarkImagePath = SaveUploadedFile(vm.WatermarkImage, "watermark");
            else if (!string.IsNullOrWhiteSpace(vm.WatermarkImageBase64))
                doc.WatermarkImagePath = SaveBase64Image(vm.WatermarkImageBase64, "watermark");
            else if (!string.IsNullOrWhiteSpace(vm.WatermarkImageUrl))
                doc.WatermarkImagePath = SaveFileFromUrl(vm.WatermarkImageUrl, "watermark");

            if (vm.MicroPrintImage != null && vm.MicroPrintImage.ContentLength > 0)
                doc.MicroPrintImagePath = SaveUploadedFile(vm.MicroPrintImage, "microprint");
            else if (!string.IsNullOrWhiteSpace(vm.MicroPrintImageBase64))
                doc.MicroPrintImagePath = SaveBase64Image(vm.MicroPrintImageBase64, "microprint");
            else if (!string.IsNullOrWhiteSpace(vm.MicroPrintImageUrl))
                doc.MicroPrintImagePath = SaveFileFromUrl(vm.MicroPrintImageUrl, "microprint");

            _service.Update(doc);
            return RedirectToAction("Details", new { id = doc.Id });
        }

        // POST: ReferenceDocument/Delete/5
        [HttpPost]
        [ValidateAntiForgeryToken]
        [Authorize(Roles = "Admin,Teacher")]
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
        [Authorize(Roles = "Admin,Teacher")]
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
                CustomRegionName = vm.RegionType == RegionType.Custom ? vm.CustomRegionName?.Trim() : null,
                X = vm.X,
                Y = vm.Y,
                Width = vm.Width,
                Height = vm.Height
            };
            _service.AddRegion(region);
            return RedirectToAction("Details", new { id = vm.ReferenceDocumentId });
        }

        // POST: ReferenceDocument/DeleteRegion/5
        [HttpPost]
        [ValidateAntiForgeryToken]
        [Authorize(Roles = "Admin,Teacher")]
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

            if (doc == null || string.IsNullOrWhiteSpace(path))
                return "vis";

            if (string.Equals(doc.UvImagePath, path, StringComparison.OrdinalIgnoreCase)) return "uv";
            if (string.Equals(doc.IrImagePath, path, StringComparison.OrdinalIgnoreCase)) return "ir";
            if (string.Equals(doc.WatermarkImagePath, path, StringComparison.OrdinalIgnoreCase)) return "watermark";
            if (string.Equals(doc.MicroPrintImagePath, path, StringComparison.OrdinalIgnoreCase)) return "micro";
            return "vis";
        }

        private static string GetReferenceImagePath(ReferenceDocument doc, string layer)
        {
            if (doc == null) return null;

            switch ((layer ?? string.Empty).ToLowerInvariant())
            {
                case "uv": return doc.UvImagePath;
                case "ir": return doc.IrImagePath;
                case "watermark": return doc.WatermarkImagePath;
                case "micro": return doc.MicroPrintImagePath;
                case "vis":
                default: return doc.VisibleImagePath;
            }
        }

        private static string GetReferenceLayerLabel(string layer)
        {
            switch ((layer ?? string.Empty).ToLowerInvariant())
            {
                case "uv": return "UV";
                case "ir": return "IR";
                case "watermark": return "Filigran";
                case "micro": return "Mikrobaski";
                case "vis":
                default: return "VIS";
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

        private static string SaveOfflinePackageUpload(string packageDir, HttpPostedFileBase file, string baseName)
        {
            if (file == null || file.ContentLength == 0) return null;

            var ext = Path.GetExtension(file.FileName).ToLowerInvariant();
            if (!IsAllowedImageExtension(ext))
                throw new InvalidOperationException("Offline paket için sadece .jpg, .jpeg, .png, .bmp, .tif veya .tiff görseller kabul edilir.");

            var fileName = baseName + ext;
            var path = Path.Combine(packageDir, fileName);
            file.SaveAs(path);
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

                using (var img = System.Drawing.Image.FromStream(file.InputStream))
                {
                    items.Add(new AutoImageCandidate
                    {
                        File = file,
                        OriginalFileName = file.FileName,
                        Extension = ext,
                        Width = img.Width,
                        Height = img.Height,
                        Area = img.Width * img.Height,
                        Brightness = EstimateBrightness(img),
                        GreenDominance = EstimateGreenDominance(img)
                    });
                }
                file.InputStream.Position = 0;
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
            candidate.File.SaveAs(path);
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

            System.IO.File.WriteAllText(
                Path.Combine(packageDir, "manifest.json"),
                manifest.ToString(Newtonsoft.Json.Formatting.Indented),
                System.Text.Encoding.UTF8);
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

            var uploadDir = UploadStorage.GetUploadDirectory("References");

            var extension = Path.GetExtension(file.FileName).ToLowerInvariant();
            if (!IsAllowedUploadExtension(extension))
                throw new InvalidOperationException("Sadece .jpg, .jpeg, .png, .bmp, .tif, .tiff veya .pdf dosyaları yüklenebilir.");

            if (extension == ".pdf")
            {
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

                        int pageIndex = Math.Max(0, pdfPageNumber - 1);

                        if (pageIndex >= pageCount)
                            throw new Exception($"Seçilen sayfa bulunamadı. PDF toplam {pageCount} sayfa.");

                        var finalName = $"{prefix}_{Guid.NewGuid()}.jpg";
                        var finalPath = Path.Combine(uploadDir, finalName);

                        using (var img = (System.Drawing.Image)pdfDocType
                            .GetMethod("Render", new[] { typeof(int), typeof(int), typeof(int), typeof(bool) })
                            .Invoke(pdfDoc, new object[] { pageIndex, 300, 300, true }))
                        {
                            img.Save(finalPath, System.Drawing.Imaging.ImageFormat.Jpeg);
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

            return UploadStorage.ToUploadsVirtualPath("References", fileName);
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

            try
            {
                var uploadDir = UploadStorage.GetUploadDirectory("References");

                // .NET Framework için bazı sunucularda TLS sürümü zorunluluğu olabiliyor.
                ServicePointManager.SecurityProtocol = SecurityProtocolType.Tls
                    | SecurityProtocolType.Tls11
                    | SecurityProtocolType.Tls12;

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

                string extFromPath = Path.GetExtension(uri.AbsolutePath ?? string.Empty)?.ToLowerInvariant();
                string contentType = null;

                // URL'den dosyayı indir.
                string tempPath = Path.Combine(uploadDir, $"{prefix}_{Guid.NewGuid()}_temp.bin");
                var request = (HttpWebRequest)WebRequest.Create(uri);
                request.AllowAutoRedirect = true;
                request.Timeout = 60000;
                request.UserAgent = "Mozilla/5.0";

                using (var response = (HttpWebResponse)request.GetResponse())
                using (var rs = response.GetResponseStream())
                using (var fs = System.IO.File.Create(tempPath))
                {
                    contentType = (response.ContentType ?? string.Empty).ToLowerInvariant();
                    if (rs == null) throw new Exception("URL yanıt akışı boş.");
                    rs.CopyTo(fs);
                }

                bool isPdf = extFromPath == ".pdf" || contentType.Contains("application/pdf");

                if (isPdf)
                {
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
                            using (var img = (System.Drawing.Image)pdfDocType
     .GetMethod("Render", new[] { typeof(int), typeof(int), typeof(int), typeof(bool) })
     .Invoke(pdfDoc, new object[] { Math.Max(0, pdfPageNumber - 1), 300, 300, true }))
                            {
                                img.Save(finalPath, System.Drawing.Imaging.ImageFormat.Jpeg);
                            }

                            var disposeMethod = pdfDocType.GetMethod("Dispose");
                            if (disposeMethod != null) disposeMethod.Invoke(pdfDoc, null);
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
                            var candidateUrls = ExtractImageUrlsFromHtml(htmlStr, uri);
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

                    string finalName = $"{prefix}_{Guid.NewGuid()}{finalExt}";
                    string finalPath = Path.Combine(uploadDir, finalName);
                    System.IO.File.Move(tempPath, finalPath);
                    return UploadStorage.ToUploadsVirtualPath("References", finalName);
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
            if (string.IsNullOrWhiteSpace(mediaUrl))
            {
                return JsonLarge(new
                {
                    success = false,
                    message = "URL adresi boş olamaz."
                });
            }

            string tempPath = null;

            try
            {
                var uploadDir = UploadStorage.GetUploadDirectory("References");

                ServicePointManager.SecurityProtocol =
                    SecurityProtocolType.Tls |
                    SecurityProtocolType.Tls11 |
                    SecurityProtocolType.Tls12 |
                    (SecurityProtocolType)12288; // TLS 1.3

                var normalizedUrl = mediaUrl.Trim();
                if (!normalizedUrl.StartsWith("http://", StringComparison.OrdinalIgnoreCase) &&
                    !normalizedUrl.StartsWith("https://", StringComparison.OrdinalIgnoreCase))
                {
                    normalizedUrl = "http://" + normalizedUrl;
                }

                Uri uri;
                if (!Uri.TryCreate(normalizedUrl, UriKind.Absolute, out uri))
                {
                    return JsonLarge(new
                    {
                        success = false,
                        message = "Geçersiz URL formatı."
                    });
                }

                // EdisonTD Entegrasyonu (edisontd.nl)
                if (uri.Host.IndexOf("edisontd.nl", StringComparison.OrdinalIgnoreCase) >= 0 &&
                    !uri.AbsolutePath.EndsWith(".jpg", StringComparison.OrdinalIgnoreCase) &&
                    !uri.AbsolutePath.EndsWith(".jpeg", StringComparison.OrdinalIgnoreCase) &&
                    !uri.AbsolutePath.EndsWith(".png", StringComparison.OrdinalIgnoreCase))
                {
                    return HandleEdisonTdUrl(uri, normalizedUrl);
                }

                var request = (HttpWebRequest)WebRequest.Create(uri);
                request.AllowAutoRedirect = true;
                request.Timeout = 25000;
                request.UserAgent = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/128.0.0.0 Safari/537.36";
                request.Accept = "text/html,application/xhtml+xml,application/xml;q=0.9,image/avif,image/webp,image/apng,*/*;q=0.8";
                request.Headers.Add("Accept-Language", "tr-TR,tr;q=0.9,en-US;q=0.8,en;q=0.7");
                request.Headers.Add("Upgrade-Insecure-Requests", "1");
                request.AutomaticDecompression = DecompressionMethods.GZip | DecompressionMethods.Deflate;

                string contentType = string.Empty;
                byte[] responseBytes;

                using (var response = (HttpWebResponse)request.GetResponse())
                {
                    contentType = (response.ContentType ?? string.Empty).ToLowerInvariant();
                    using (var rs = response.GetResponseStream())
                    using (var ms = new MemoryStream())
                    {
                        if (rs == null) throw new Exception("URL yanıt akışı boş.");
                        rs.CopyTo(ms);
                        responseBytes = ms.ToArray();
                    }
                }

                var extFromPath = Path.GetExtension(uri.AbsolutePath ?? string.Empty)?.ToLowerInvariant();
                var isPdf = extFromPath == ".pdf" || contentType.Contains("application/pdf");
                var isDirectImage = contentType.StartsWith("image/") ||
                                    extFromPath == ".jpg" || extFromPath == ".jpeg" ||
                                    extFromPath == ".png" || extFromPath == ".webp" ||
                                    extFromPath == ".bmp" || extFromPath == ".gif" ||
                                    extFromPath == ".tif" || extFromPath == ".tiff";

                // 1) PDF Dosyası ise sayfaları render et
                if (isPdf)
                {
                    tempPath = Path.Combine(uploadDir, $"preview_{Guid.NewGuid()}_temp.pdf");
                    System.IO.File.WriteAllBytes(tempPath, responseBytes);

                    var pages = RenderPdfPagesToBase64(tempPath, 100);

                    return JsonLarge(new
                    {
                        success = true,
                        mediaType = "pdf",
                        count = pages.Count,
                        pages = pages,
                        message = $"{pages.Count} adet PDF sayfası hazırlandı."
                    });
                }

                // 2) Doğrudan resim bağlantısı ise
                if (isDirectImage)
                {
                    string mimeType = contentType.StartsWith("image/") ? contentType.Split(';')[0].Trim() : "image/jpeg";
                    string b64 = Convert.ToBase64String(responseBytes);
                    string dataUrl = $"data:{mimeType};base64,{b64}";
                    string fileName = Path.GetFileName(uri.LocalPath);
                    if (string.IsNullOrWhiteSpace(fileName)) fileName = "Orijinal_Görsel.jpg";

                    var pages = new System.Collections.Generic.List<object>
                    {
                        new
                        {
                            pageNumber = 1,
                            title = fileName,
                            imageBase64 = dataUrl,
                            url = normalizedUrl
                        }
                    };

                    return JsonLarge(new
                    {
                        success = true,
                        mediaType = "image",
                        count = 1,
                        pages = pages,
                        message = "Görsel başarıyla getirildi."
                    });
                }

                // 3) HTML Web Sayfası ise sayfadaki <img> etiketlerini ve görselleri tara
                string htmlContent;
                try
                {
                    htmlContent = System.Text.Encoding.UTF8.GetString(responseBytes);
                }
                catch
                {
                    htmlContent = System.Text.Encoding.Default.GetString(responseBytes);
                }

                var candidateUrls = ExtractImageUrlsFromHtml(htmlContent, uri);

                if (candidateUrls.Count == 0)
                {
                    return JsonLarge(new
                    {
                        success = false,
                        message = "Belirtilen web sayfasında uygun görsel bulunamadı."
                    });
                }

                var extractedPages = new System.Collections.Generic.List<object>();
                int imgIndex = 1;

                foreach (var imgUrl in System.Linq.Enumerable.Take(candidateUrls, 15))
                {
                    try
                    {
                        string b64Image = DownloadCandidateImageAsBase64(imgUrl);
                        if (!string.IsNullOrWhiteSpace(b64Image))
                        {
                            string imgTitle = Path.GetFileName(new Uri(imgUrl).LocalPath);
                            if (string.IsNullOrWhiteSpace(imgTitle) || imgTitle.Length > 30)
                            {
                                imgTitle = $"Web Görseli #{imgIndex}";
                            }

                            extractedPages.Add(new
                            {
                                pageNumber = imgIndex,
                                title = imgTitle,
                                imageBase64 = b64Image,
                                url = imgUrl
                            });
                            imgIndex++;
                        }
                    }
                    catch
                    {
                    }
                }

                if (extractedPages.Count == 0)
                {
                    return JsonLarge(new
                    {
                        success = false,
                        message = "Web sayfasındaki görseller korumalı veya indirilemedi."
                    });
                }

                return JsonLarge(new
                {
                    success = true,
                    mediaType = "html",
                    count = extractedPages.Count,
                    pages = extractedPages,
                    message = $"Web sayfasından {extractedPages.Count} adet görsel başarıyla çıkarıldı."
                });
            }
            catch (WebException webEx)
            {
                bool is403 = false;
                if (webEx.Response is HttpWebResponse webResp)
                {
                    is403 = (webResp.StatusCode == HttpStatusCode.Forbidden || webResp.StatusCode == HttpStatusCode.Unauthorized);
                }
                else if ((webEx.Message ?? "").IndexOf("403", StringComparison.OrdinalIgnoreCase) >= 0 ||
                         (webEx.Message ?? "").IndexOf("Yasak", StringComparison.OrdinalIgnoreCase) >= 0 ||
                         (webEx.Message ?? "").IndexOf("Forbidden", StringComparison.OrdinalIgnoreCase) >= 0)
                {
                    is403 = true;
                }

                bool isPrado = (mediaUrl ?? "").IndexOf("consilium.europa.eu", StringComparison.OrdinalIgnoreCase) >= 0 ||
                               (mediaUrl ?? "").IndexOf("/prado/", StringComparison.OrdinalIgnoreCase) >= 0;

                string detectedCountry = null;
                string detectedDocType = null;
                string detectedCode = null;
                string detectedImgId = null;

                if (isPrado)
                {
                    ParsePradoMetadata(mediaUrl, out detectedCountry, out detectedDocType, out detectedCode, out detectedImgId);
                }

                if (is403 || isPrado)
                {
                    string siteLabel = isPrado ? "Avrupa Birliği PRADO (consilium.europa.eu)" : "Hedef web sitesi";
                    return JsonLarge(new
                    {
                        success = false,
                        isCloudflare = true,
                        isPrado = isPrado,
                        detectedCountry = detectedCountry,
                        detectedDocType = detectedDocType,
                        detectedCode = detectedCode,
                        detectedImgId = detectedImgId,
                        message = $"{siteLabel} Cloudflare bot koruması kullandığı için sunucu üzerinden doğrudan web sayfası indirilemiyor (403 Yasak)." +
                                  (!string.IsNullOrEmpty(detectedCountry) ? $" Belge bilgileri ({detectedCountry} - {detectedDocType}) otomatik tanımlandı." : ""),
                        actionTip = "Açık olan PRADO sekmesindeki görsele sağ tıklayıp 'Resmi Kopyala' (Copy Image) seçin ve bu ekranda Ctrl+V tuşlarına basın veya 'Panodan Yapıştır' butonunu kullanın."
                    });
                }

                return JsonLarge(new
                {
                    success = false,
                    message = "Görsel / Sayfa URL'si çözümlenemedi: " + webEx.Message
                });
            }
            catch (Exception ex)
            {
                return JsonLarge(new
                {
                    success = false,
                    message = "Görsel / Sayfa URL'si çözümlenemedi: " + ex.Message
                });
            }
            finally
            {
                if (!string.IsNullOrWhiteSpace(tempPath) && System.IO.File.Exists(tempPath))
                {
                    try { System.IO.File.Delete(tempPath); } catch { }
                }
            }
        }

        private static System.Collections.Generic.HashSet<string> ExtractImageUrlsFromHtml(string html, Uri baseUri)
        {
            var results = new System.Collections.Generic.HashSet<string>(StringComparer.OrdinalIgnoreCase);
            if (string.IsNullOrWhiteSpace(html)) return results;

            var imgMatches = System.Text.RegularExpressions.Regex.Matches(
                html,
                @"<img[^>]+(?:src|data-src|data-original)=[""']([^""'\s>]+)[""']",
                System.Text.RegularExpressions.RegexOptions.IgnoreCase);

            foreach (System.Text.RegularExpressions.Match m in imgMatches)
            {
                AddValidCandidateUrl(m.Groups[1].Value, baseUri, results);
            }

            var ogMatches = System.Text.RegularExpressions.Regex.Matches(
                html,
                @"<meta[^>]+(?:property|name)=[""']og:image[""'][^>]+content=[""']([^""'\s>]+)[""']",
                System.Text.RegularExpressions.RegexOptions.IgnoreCase);

            foreach (System.Text.RegularExpressions.Match m in ogMatches)
            {
                AddValidCandidateUrl(m.Groups[1].Value, baseUri, results);
            }

            var ogRevMatches = System.Text.RegularExpressions.Regex.Matches(
                html,
                @"<meta[^>]+content=[""']([^""'\s>]+)[""'][^>]+(?:property|name)=[""']og:image[""']",
                System.Text.RegularExpressions.RegexOptions.IgnoreCase);

            foreach (System.Text.RegularExpressions.Match m in ogRevMatches)
            {
                AddValidCandidateUrl(m.Groups[1].Value, baseUri, results);
            }

            var linkMatches = System.Text.RegularExpressions.Regex.Matches(
                html,
                @"<link[^>]+rel=[""']image_src[""'][^>]+href=[""']([^""'\s>]+)[""']",
                System.Text.RegularExpressions.RegexOptions.IgnoreCase);

            foreach (System.Text.RegularExpressions.Match m in linkMatches)
            {
                AddValidCandidateUrl(m.Groups[1].Value, baseUri, results);
            }

            return results;
        }

        private static void AddValidCandidateUrl(string rawUrl, Uri baseUri, System.Collections.Generic.HashSet<string> results)
        {
            if (string.IsNullOrWhiteSpace(rawUrl)) return;
            string clean = rawUrl.Trim();

            if (clean.StartsWith("data:image/svg", StringComparison.OrdinalIgnoreCase)) return;
            if (clean.IndexOf("1x1", StringComparison.OrdinalIgnoreCase) >= 0) return;
            if (clean.IndexOf("pixel", StringComparison.OrdinalIgnoreCase) >= 0) return;
            if (clean.IndexOf("analytics", StringComparison.OrdinalIgnoreCase) >= 0) return;

            if (clean.StartsWith("data:image/", StringComparison.OrdinalIgnoreCase))
            {
                if (clean.Length > 1000) results.Add(clean);
                return;
            }

            Uri resolvedUri;
            if (Uri.TryCreate(baseUri, clean, out resolvedUri))
            {
                if (resolvedUri.Scheme == Uri.UriSchemeHttp || resolvedUri.Scheme == Uri.UriSchemeHttps)
                {
                    results.Add(resolvedUri.AbsoluteUri);
                }
            }
        }

        private static string DownloadCandidateImageAsBase64(string imageUrl)
        {
            if (imageUrl.StartsWith("data:image/", StringComparison.OrdinalIgnoreCase))
            {
                return imageUrl;
            }

            var req = (HttpWebRequest)WebRequest.Create(imageUrl);
            req.Timeout = 6000;
            req.UserAgent = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36";
            req.AllowAutoRedirect = true;

            using (var resp = (HttpWebResponse)req.GetResponse())
            {
                string ct = (resp.ContentType ?? "").ToLowerInvariant();
                using (var s = resp.GetResponseStream())
                using (var ms = new MemoryStream())
                {
                    if (s == null) return null;
                    s.CopyTo(ms);
                    byte[] data = ms.ToArray();
                    if (data.Length < 600) return null;

                    string mime = ct.StartsWith("image/") ? ct.Split(';')[0] : "image/jpeg";
                    return $"data:{mime};base64,{Convert.ToBase64String(data)}";
                }
            }
        }

        private static void ParsePradoMetadata(string url, out string country, out string docType, out string docCode, out string imgId)
        {
            country = null;
            docType = null;
            docCode = null;
            imgId = null;

            if (string.IsNullOrWhiteSpace(url)) return;

            // Örnek URL: https://www.consilium.europa.eu/prado/en/DNK-AO-06001/image-358952.html
            var m = System.Text.RegularExpressions.Regex.Match(url, @"([A-Z]{3})-([A-Z0-9]{2,4})-([0-9]{4,6})", System.Text.RegularExpressions.RegexOptions.IgnoreCase);
            if (m.Success)
            {
                docCode = m.Value.ToUpperInvariant();
                string cCode = m.Groups[1].Value.ToUpperInvariant();
                country = MapCountryCodeToName(cCode);

                string cat = m.Groups[2].Value.ToUpperInvariant();
                if (cat.StartsWith("AO")) docType = "Umuma Mahsus Pasaport";
                else if (cat.StartsWith("AD")) docType = "Diplomatik Pasaport";
                else if (cat.StartsWith("AS")) docType = "Servis Pasaportu";
                else if (cat.StartsWith("AP")) docType = "Hususi Pasaport";
                else if (cat.StartsWith("A")) docType = "Umuma Mahsus Pasaport";
                else if (cat.StartsWith("BO") || cat.StartsWith("B") || cat.StartsWith("I")) docType = "Kimlik Kartı";
                else if (cat.StartsWith("HO") || cat.StartsWith("H")) docType = "Oturum İzin Kartı";
                else if (cat.StartsWith("VO") || cat.StartsWith("V")) docType = "Vize";
                else if (cat.StartsWith("D")) docType = "Gemi Adamı Cüzdanı";
                else docType = "Umuma Mahsus Pasaport";
            }

            var imgM = System.Text.RegularExpressions.Regex.Match(url, @"image-?([0-9]+)", System.Text.RegularExpressions.RegexOptions.IgnoreCase);
            if (imgM.Success)
            {
                imgId = imgM.Groups[1].Value;
            }
        }

        private static string MapCountryCodeToName(string alpha3)
        {
            if (string.IsNullOrWhiteSpace(alpha3)) return null;
            alpha3 = alpha3.Trim().ToUpperInvariant();
            switch (alpha3)
            {
                case "TUR": return "Türkiye";
                case "DNK": return "Danimarka";
                case "DEU": return "Almanya";
                case "FRA": return "Fransa";
                case "GBR": return "Birleşik Krallık";
                case "USA": return "Amerika Birleşik Devletleri";
                case "ITA": return "İtalya";
                case "ESP": return "İspanya";
                case "NLD": return "Hollanda";
                case "BEL": return "Belçika";
                case "AUT": return "Avusturya";
                case "SWE": return "İsveç";
                case "NOR": return "Norveç";
                case "FIN": return "Finlandiya";
                case "CHE": return "İsviçre";
                case "POL": return "Polonya";
                case "GRC": return "Yunanistan";
                case "BGR": return "Bulgaristan";
                case "ROU": return "Romanya";
                case "AZE": return "Azerbaycan";
                case "RUS": return "Rusya";
                case "UKR": return "Ukrayna";
                case "IRN": return "İran";
                case "IRQ": return "Irak";
                case "SYR": return "Suriye";
                case "AFG": return "Afganistan";
                case "GEO": return "Gürcistan";
                case "KAZ": return "Kazakistan";
                case "UZB": return "Özbekistan";
                case "TKM": return "Türkmenistan";
                case "KGZ": return "Kırgızistan";
                case "PRT": return "Portekiz";
                case "IRL": return "İrlanda";
                case "CZE": return "Çek Cumhuriyeti";
                case "HUN": return "Macaristan";
                case "SVK": return "Slovakya";
                case "SVN": return "Slovenya";
                case "HRV": return "Hırvatistan";
                case "EST": return "Estonya";
                case "LVA": return "Letonya";
                case "LTU": return "Litvanya";
                case "CYP": return "Kıbrıs";
                case "MLT": return "Malta";
                case "BLR":
                case "BELARUS": return "Belarus";
                default: return alpha3;
            }
        }

        private JsonResult HandleEdisonTdUrl(Uri uri, string originalUrl)
        {
            try
            {
                var cookies = new CookieContainer();
                ServicePointManager.SecurityProtocol =
                    SecurityProtocolType.Tls |
                    SecurityProtocolType.Tls11 |
                    SecurityProtocolType.Tls12 |
                    (SecurityProtocolType)12288;

                // 1. GET /about to establish session and get csrf token
                var req1 = (HttpWebRequest)WebRequest.Create("https://www.edisontd.nl/about");
                req1.CookieContainer = cookies;
                req1.UserAgent = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/128.0.0.0 Safari/537.36";
                req1.Accept = "text/html,application/xhtml+xml,application/xml;q=0.9,image/avif,image/webp,*/*;q=0.8";
                req1.Timeout = 15000;

                string htmlAbout;
                using (var res1 = (HttpWebResponse)req1.GetResponse())
                using (var r = new StreamReader(res1.GetResponseStream(), System.Text.Encoding.UTF8))
                {
                    htmlAbout = r.ReadToEnd();
                }

                var csrfMatch = System.Text.RegularExpressions.Regex.Match(htmlAbout, @"name=""csrfmiddlewaretoken""\s+value=""([^""]+)""");
                if (csrfMatch.Success)
                {
                    string csrf = csrfMatch.Groups[1].Value;

                    // 2. POST /about to accept disclaimer
                    var req2 = (HttpWebRequest)WebRequest.Create("https://www.edisontd.nl/about");
                    req2.Method = "POST";
                    req2.CookieContainer = cookies;
                    req2.ContentType = "application/x-www-form-urlencoded";
                    req2.Referer = "https://www.edisontd.nl/about";
                    req2.UserAgent = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36";
                    req2.Timeout = 15000;

                    string postData = "csrfmiddlewaretoken=" + WebUtility.UrlEncode(csrf);
                    byte[] bytes = System.Text.Encoding.UTF8.GetBytes(postData);
                    req2.ContentLength = bytes.Length;
                    using (var os = req2.GetRequestStream())
                    {
                        os.Write(bytes, 0, bytes.Length);
                    }
                    using (var res2 = req2.GetResponse()) { }
                }

                // 3. GET target document page
                var reqDoc = (HttpWebRequest)WebRequest.Create(uri);
                reqDoc.CookieContainer = cookies;
                reqDoc.UserAgent = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36";
                reqDoc.Timeout = 20000;

                string htmlDoc;
                using (var resDoc = (HttpWebResponse)reqDoc.GetResponse())
                using (var r = new StreamReader(resDoc.GetResponseStream(), System.Text.Encoding.UTF8))
                {
                    htmlDoc = r.ReadToEnd();
                }

                // Extract Country
                string detectedCountry = null;
                var countryMatch = System.Text.RegularExpressions.Regex.Match(htmlDoc, @"data-testid=""sidebar-country"">\s*([^<]+?)\s*<", System.Text.RegularExpressions.RegexOptions.Singleline);
                if (countryMatch.Success)
                {
                    detectedCountry = countryMatch.Groups[1].Value.Trim();
                }

                // Extract Document Type
                string detectedDocType = null;
                var docTypeMatch = System.Text.RegularExpressions.Regex.Match(htmlDoc, @"class=""breadcrumb-item active\s*""[^>]*>\s*([^<]+?)\s*<", System.Text.RegularExpressions.RegexOptions.Singleline);
                if (docTypeMatch.Success)
                {
                    string rawType = docTypeMatch.Groups[1].Value.Trim();
                    if (rawType.IndexOf("passport", StringComparison.OrdinalIgnoreCase) >= 0)
                        detectedDocType = "Umuma Mahsus Pasaport";
                    else if (rawType.IndexOf("identity", StringComparison.OrdinalIgnoreCase) >= 0 || rawType.IndexOf("id card", StringComparison.OrdinalIgnoreCase) >= 0)
                        detectedDocType = "Kimlik Kartı";
                    else if (rawType.IndexOf("residence", StringComparison.OrdinalIgnoreCase) >= 0)
                        detectedDocType = "Oturum İzin Kartı";
                    else if (rawType.IndexOf("visa", StringComparison.OrdinalIgnoreCase) >= 0)
                        detectedDocType = "Vize";
                    else
                        detectedDocType = rawType;
                }
                else
                {
                    detectedDocType = "Umuma Mahsus Pasaport";
                }

                // Extract Document ID from URL
                string docId = Path.GetFileName(uri.AbsolutePath.TrimEnd('/'));

                // Extract Images with their part titles
                var extractedPages = new System.Collections.Generic.List<object>();
                var partMatches = System.Text.RegularExpressions.Regex.Matches(htmlDoc,
                    @"data-testid=""part-detail-url-[^""]*"".*?<img[^>]+src=""([^""]+)"".*?<span class=""font-small"">([^<]+)</span>",
                    System.Text.RegularExpressions.RegexOptions.Singleline);

                var seenUrls = new System.Collections.Generic.HashSet<string>(StringComparer.OrdinalIgnoreCase);
                int imgIndex = 1;

                foreach (System.Text.RegularExpressions.Match pm in partMatches)
                {
                    string imgRelUrl = pm.Groups[1].Value.Trim();
                    string partTitle = pm.Groups[2].Value.Trim();
                    string fullImgUrl = new Uri(new Uri("https://www.edisontd.nl"), imgRelUrl).AbsoluteUri;

                    if (seenUrls.Add(fullImgUrl))
                    {
                        string b64 = DownloadCandidateImageAsBase64(fullImgUrl);
                        if (!string.IsNullOrEmpty(b64))
                        {
                            string suggestedLayer = "vis";
                            string titleLower = partTitle.ToLowerInvariant();
                            if (titleLower.Contains("uv") || titleLower.Contains("ultraviolet"))
                                suggestedLayer = "uv";
                            else if (titleLower.Contains("ir") || titleLower.Contains("infrared"))
                                suggestedLayer = "ir";
                            else if (titleLower.Contains("bearer") || titleLower.Contains("photo"))
                                suggestedLayer = "photo";
                            else if (titleLower.Contains("watermark"))
                                suggestedLayer = "watermark";
                            else if (titleLower.Contains("micro"))
                                suggestedLayer = "micro";
                            else if (titleLower.Contains("personalisation") || titleLower.Contains("bio-data") || titleLower.Contains("identity page"))
                                suggestedLayer = "vis";

                            string turkishTitle = MapEdisonPartTitle(partTitle);

                            extractedPages.Add(new
                            {
                                pageNumber = imgIndex,
                                title = turkishTitle,
                                originalTitle = partTitle,
                                suggestedLayer = suggestedLayer,
                                imageBase64 = b64,
                                url = fullImgUrl
                            });
                            imgIndex++;
                        }
                    }
                }

                // If partMatches was empty, fallback to scanning all /media/documents images in html
                if (extractedPages.Count == 0)
                {
                    var fallbackMatches = System.Text.RegularExpressions.Regex.Matches(htmlDoc, @"(/media/documents/[^""'\s>]+)");
                    foreach (System.Text.RegularExpressions.Match fm in fallbackMatches)
                    {
                        string fullImgUrl = new Uri(new Uri("https://www.edisontd.nl"), fm.Groups[1].Value).AbsoluteUri;
                        if (seenUrls.Add(fullImgUrl))
                        {
                            string b64 = DownloadCandidateImageAsBase64(fullImgUrl);
                            if (!string.IsNullOrEmpty(b64))
                            {
                                extractedPages.Add(new
                                {
                                    pageNumber = imgIndex,
                                    title = $"EdisonTD Görseli #{imgIndex}",
                                    originalTitle = $"Image #{imgIndex}",
                                    suggestedLayer = (imgIndex == 1 ? "vis" : (imgIndex == 2 ? "uv" : "ir")),
                                    imageBase64 = b64,
                                    url = fullImgUrl
                                });
                                imgIndex++;
                            }
                        }
                    }
                }

                if (extractedPages.Count == 0)
                {
                    return JsonLarge(new
                    {
                        success = false,
                        message = "EdisonTD belgesinde uygun görsel bulunamadı."
                    });
                }

                return JsonLarge(new
                {
                    success = true,
                    isEdison = true,
                    mediaType = "edisontd",
                    detectedCountry = detectedCountry,
                    detectedDocType = detectedDocType,
                    detectedCode = docId,
                    count = extractedPages.Count,
                    pages = extractedPages,
                    message = $"EdisonTD veritabanından {detectedCountry} belgesine ait {extractedPages.Count} adet yüksek çözünürlüklü adli görsel başarıyla aktarıldı."
                });
            }
            catch (Exception ex)
            {
                return JsonLarge(new
                {
                    success = false,
                    message = "EdisonTD sayfası çözümlenemedi: " + ex.Message
                });
            }
        }

        private static string MapEdisonPartTitle(string raw)
        {
            if (string.IsNullOrWhiteSpace(raw)) return "Görsel";
            string t = raw.Trim();
            string tl = t.ToLowerInvariant();

            if (tl.Contains("uv reaction") || (tl.Contains("uv") && tl.Contains("identity")))
                return "Morötesi (UV 365 nm)";
            if (tl.Contains("personalisation"))
                return "Biyometrik Kimlik Sayfası (VIS)";
            if (tl.Contains("cover"))
                return "Ön Kapak (Cover)";
            if (tl.Contains("front endpaper"))
                return "Kapak İçi / Sayfa 1";
            if (tl.Contains("image of bearer"))
                return "Belge Sahibi Fotoğrafı";
            if (tl.Contains("laminate"))
                return "Koruyucu Laminat / Hologram";
            if (tl.Contains("binding"))
                return "Dikiş & Ciltleme Detayı";
            if (tl.Contains("substrate"))
                return "Kağıt / Polimer Malzeme Tabanı";
            if (tl.Contains("back endpaper"))
                return "Arka Kapak İçi";

            return t;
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

        private static List<object> RenderPdfPagesToBase64(string pdfPath, int dpi)
        {
            var result = new List<object>();

            Type pdfDocType = Type.GetType("PdfiumViewer.PdfDocument, PdfiumViewer");

            if (pdfDocType == null)
                throw new Exception("PdfiumViewer kütüphanesi bulunamadı.");

            object pdfDoc = null;

            try
            {
                pdfDoc = pdfDocType
                    .GetMethod("Load", new[] { typeof(string) })
                    .Invoke(null, new object[] { pdfPath });

                var pageCountProperty = pdfDocType.GetProperty("PageCount");
                int pageCount = Convert.ToInt32(pageCountProperty.GetValue(pdfDoc, null));

                for (int i = 0; i < pageCount; i++)
                {
                    using (var img = (System.Drawing.Image)pdfDocType
                        .GetMethod("Render", new[] { typeof(int), typeof(int), typeof(int), typeof(bool) })
                        .Invoke(pdfDoc, new object[] { i, dpi, dpi, true }))
                    using (var ms = new MemoryStream())
                    {
                        img.Save(ms, System.Drawing.Imaging.ImageFormat.Jpeg);

                        result.Add(new
                        {
                            pageNumber = i + 1,
                            imageBase64 = "data:image/jpeg;base64," + Convert.ToBase64String(ms.ToArray())
                        });
                    }
                }

                return result;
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
        public JsonResult ProcessOpticalScan(string rawData)
        {
            return Json(OpticalDeviceManager.ProcessScan(rawData, _dbContext));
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
                    string res = ForensicFeatureExtractor.ExtractWatermarkBase64(visBase64, irBase64);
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
            return Json(OpticalDeviceManager.ScanWithImages(_dbContext, deviceType));
        }

        private string SaveBase64Image(string base64Data, string prefix)
        {
            if (string.IsNullOrWhiteSpace(base64Data)) return null;
            try
            {
                string cleanBase64 = base64Data;
                int commaIdx = cleanBase64.IndexOf(',');
                if (commaIdx >= 0)
                {
                    cleanBase64 = cleanBase64.Substring(commaIdx + 1);
                }
                byte[] bytes = Convert.FromBase64String(cleanBase64);
                string uploadDir = UploadStorage.GetUploadDirectory("References");
                string fileName = $"ref_{prefix}_{Guid.NewGuid():N}.jpg";
                string fullPath = Path.Combine(uploadDir, fileName);
                System.IO.File.WriteAllBytes(fullPath, bytes);
                return $"~/Uploads/References/{fileName}";
            }
            catch (Exception ex)
            {
                System.Diagnostics.Trace.WriteLine("Base64 save error: " + ex.Message);
                return null;
            }
        }

                #region CEZAM Reference Package Transfer (Export / Import .refpkg / .zip)

        [HttpGet]
        [Authorize(Roles = "Admin,Teacher,Student")]
        public ActionResult ExportPackage(int id)
        {
            var result = ReferencePackageTransferService.ExportPackage(id, _dbContext);
            if (result.bytes == null || result.bytes.Length == 0)
            {
                return HttpNotFound("Referans belge paketi oluşturulamadı veya belge bulunamadı.");
            }

            return File(result.bytes, "application/octet-stream", result.fileName);
        }

        [HttpGet]
        [Authorize(Roles = "Admin,Teacher")]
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
        [ValidateAntiForgeryToken]
        public ActionResult ImportPackage(HttpPostedFileBase packageFile)
        {
            if (packageFile == null || packageFile.ContentLength == 0)
            {
                TempData["ErrorMessage"] = "Lütfen geçerli bir .refpkg veya .zip paketi seçiniz.";
                return RedirectToAction("Index");
            }

            try
            {
                string currentUser = CurrentUserFullName;
                var importedDoc = ReferencePackageTransferService.ImportPackage(packageFile.InputStream, currentUser, _dbContext);
                TempData["SuccessMessage"] = $"Paket başarıyla içe aktarıldı: {importedDoc.Country} – {importedDoc.DocumentType}";
                return RedirectToAction("Details", new { id = importedDoc.Id });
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


        #endregion
    }
}
