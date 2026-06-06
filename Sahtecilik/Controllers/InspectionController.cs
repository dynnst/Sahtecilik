using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Imaging;
using System.IO;
using System.Linq;
using System.Threading.Tasks;
using System.Web.Mvc;
using Newtonsoft.Json;
using Sahtecilik.Data;
using Sahtecilik.Models;
using Sahtecilik.Services;
using Sahtecilik.ViewModels;

namespace Sahtecilik.Controllers
{
    [Authorize]
    public class InspectionController : Controller
    {
        private readonly IInspectionService _inspectionService;
        private readonly IReferenceDocumentService _referenceDocumentService;

        // TODO: Dependency injection ile değiştirilecek
        public InspectionController()
        {
            _inspectionService = new InspectionService(new AppDbContext());
            _referenceDocumentService = new ReferenceDocumentService(new AppDbContext());
        }

        private string CurrentUserName => User?.Identity?.Name ?? string.Empty;
        private string CurrentUserFullName => (Session["UserFullName"] ?? CurrentUserName ?? "Sistem").ToString();

        private bool CanAccessInspection(InspectionCase inspection)
        {
            if (inspection == null) return false;
            if (User.IsInRole("Admin")) return true;

            return string.Equals(inspection.OperatorName, CurrentUserFullName, StringComparison.OrdinalIgnoreCase)
                || string.Equals(inspection.OperatorName, CurrentUserName, StringComparison.OrdinalIgnoreCase);
        }

        // GET: Inspection/Create
        public ActionResult Create()
        {
            return View(new InspectionCreateViewModel
            {
                AvailableDocuments = _referenceDocumentService.GetAll()
            });
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Create(InspectionCreateViewModel vm)
        {
            vm = vm ?? new InspectionCreateViewModel();
            vm.AvailableDocuments = _referenceDocumentService.GetAll();

            if (vm.AvailableDocuments == null || !vm.AvailableDocuments.Any())
            {
                TempData["Error"] = "İnceleme başlatabilmek için önce en az bir referans belge eklenmelidir.";
                return View(vm);
            }

            if (vm.ReferenceDocumentId <= 0)
                ModelState.AddModelError(nameof(vm.ReferenceDocumentId), "Lütfen bir referans belge seçin.");

            bool hasVis = vm.SubmittedImage != null && vm.SubmittedImage.ContentLength > 0;
            if (!hasVis)
                ModelState.AddModelError(nameof(vm.SubmittedImage),
                    "Görünür (VIS) görseli zorunludur. Farklı boyutlarda yüklenebilir; analizde referansa göre hizalanır.");

            if (!ModelState.IsValid)
                return View(vm);

            var refDocForValidation = _referenceDocumentService.GetById(vm.ReferenceDocumentId);
            if (refDocForValidation == null)
            {
                ModelState.AddModelError(nameof(vm.ReferenceDocumentId), "Referans belge bulunamadı.");
                return View(vm);
            }

            var geometry = DocumentPairGeometryValidator.ValidateUploads(
                refDocForValidation,
                MapVirtualToPhysical,
                vm.SubmittedImage,
                vm.SubmittedUvImage,
                vm.SubmittedIrImage,
                vm.SubmittedWatermarkImage,
                vm.SubmittedMicroPrintImage);

            if (!geometry.IsValid)
            {
                foreach (var err in geometry.Errors)
                    ModelState.AddModelError(string.Empty, err);
                return View(vm);
            }

            var currentUser = CurrentUserFullName;

            var inspection = new InspectionCase
            {
                ReferenceDocumentId = vm.ReferenceDocumentId,
                ImageSource = vm.ImageSource ?? "upload",
                OperatorName = currentUser,
                InspectedAt = DateTime.Now,
                SubmittedImagePath = SaveUploadedFile(vm.SubmittedImage, "vis"),
                SubmittedUvImagePath = SaveUploadedFile(vm.SubmittedUvImage, "uv"),
                SubmittedIrImagePath = SaveUploadedFile(vm.SubmittedIrImage, "ir"),
                SubmittedWatermarkImagePath = SaveUploadedFile(vm.SubmittedWatermarkImage, "watermark"),
                SubmittedMicroPrintImagePath = SaveUploadedFile(vm.SubmittedMicroPrintImage, "micro")
            };

            _inspectionService.Create(inspection);
            TempData["SuccessMessage"] = "Yeni inceleme oluşturuldu.";
            return RedirectToAction("ForensicWorkstation", new { id = inspection.Id });
        }

        // GET: Inspection/ForensicWorkstation/{id}
        public ActionResult ForensicWorkstation(int? id)
        {
            if (!id.HasValue) return RedirectToAction("History");

            if (User == null || !User.Identity.IsAuthenticated)
            {
                Response.StatusCode = 401;
                return View("~/Views/Shared/Unauthorized.cshtml");
            }

            var inspection = _inspectionService.GetById(id.Value);
            if (inspection == null) return HttpNotFound();

            if (!CanAccessInspection(inspection))
            {
                Response.StatusCode = 403;
                return View("~/Views/Shared/Unauthorized.cshtml");
            }

            ViewBag.InspectionId = id.Value;
            return View(inspection);
        }

        // GET: Inspection/History
        public ActionResult History()
        {
            var cases = _inspectionService.GetHistory()
                .Where(CanAccessInspection);
            return View(new InspectionHistoryViewModel { Cases = cases.ToList() });
        }

        [Authorize]
        public ActionResult AnalysisValidation(double authenticThreshold = 80, double suspiciousThreshold = 55)
        {
            authenticThreshold = Math.Max(1, Math.Min(100, authenticThreshold));
            suspiciousThreshold = Math.Max(0, Math.Min(99, suspiciousThreshold));
            if (suspiciousThreshold >= authenticThreshold)
                suspiciousThreshold = Math.Max(0, authenticThreshold - 1);

            var cases = _inspectionService.GetHistory()
                .Where(CanAccessInspection)
                .ToList();

            var svc = new AnalysisValidationService();
            var vm = svc.Evaluate(cases, MapVirtualToPhysical, authenticThreshold, suspiciousThreshold);
            return View(vm);
        }

        // GET: Inspection/Details/{id}
        public ActionResult Details(int id)
        {
            var inspection = _inspectionService.GetById(id);
            if (inspection == null) return HttpNotFound();
            if (!CanAccessInspection(inspection))
            {
                Response.StatusCode = 403;
                return View("~/Views/Shared/Unauthorized.cshtml");
            }
            return RedirectToAction("Compare", new { id = id });
        }

        // GET: Inspection/Compare/{id}
        public ActionResult Compare(int id)
        {
            var inspection = _inspectionService.GetById(id);
            if (inspection == null) return HttpNotFound();
            if (!CanAccessInspection(inspection))
            {
                Response.StatusCode = 403;
                return View("~/Views/Shared/Unauthorized.cshtml");
            }

            var refDoc = _referenceDocumentService.GetByIdWithRegions(inspection.ReferenceDocumentId);
            if (refDoc == null) return HttpNotFound();

            string refVis = MapVirtualToPhysical(refDoc.VisibleImagePath);
            string refUv = MapVirtualToPhysical(refDoc.UvImagePath);
            string refIr = MapVirtualToPhysical(refDoc.IrImagePath);
            string subVis = MapVirtualToPhysical(inspection.SubmittedImagePath);
            string subUv = MapVirtualToPhysical(inspection.SubmittedUvImagePath);
            string subIr = MapVirtualToPhysical(inspection.SubmittedIrImagePath);

            // ImageComparisonService kaldırıldı, sadece ForensicAnalysisService kullanılıyor
            ComprehensiveForensicReport forensicReport = null;
            try
            {
                var forensicSvc = new ForensicAnalysisService();
                forensicReport = forensicSvc.BuildFullReport(
                    refVis, refUv, refIr, subVis, subUv, subIr, refDoc.Regions,
                    MapVirtualToPhysical(refDoc.WatermarkImagePath),
                    MapVirtualToPhysical(inspection.SubmittedWatermarkImagePath),
                    MapVirtualToPhysical(refDoc.MicroPrintImagePath),
                    MapVirtualToPhysical(inspection.SubmittedMicroPrintImagePath),
                    inspection.Id);
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"Forensic analysis error: {ex.Message}");
            }

            int refImgW = 0, refImgH = 0;
            if (!string.IsNullOrEmpty(refVis) && System.IO.File.Exists(refVis))
                DocumentImageAlignmentService.GetImageSize(refVis, out refImgW, out refImgH);
            ViewBag.RefImageWidth = refImgW;
            ViewBag.RefImageHeight = refImgH;

            var vm = new ComparisonViewModel
            {
                Inspection = inspection,
                ReferenceDocument = refDoc,
                Regions = refDoc.Regions,
                RegionResults = RegionAnalysisService.AnalyzeAllReferenceRegions(
                    inspection.Id, refDoc, inspection, MapVirtualToPhysical),
                AnalysisReport = null, // ImageComparisonService kalktı
                ForensicReport = forensicReport,
                ReferenceVisibleImageUrl = refDoc.VisibleImagePath,
                ReferenceUvImageUrl = refDoc.UvImagePath,
                ReferenceIrImageUrl = refDoc.IrImagePath,
                ReferenceWatermarkImageUrl = refDoc.WatermarkImagePath,
                ReferenceMicroPrintImageUrl = refDoc.MicroPrintImagePath,
                SubmittedImageUrl = inspection.SubmittedImagePath,
                SubmittedUvImageUrl = inspection.SubmittedUvImagePath,
                SubmittedIrImageUrl = inspection.SubmittedIrImagePath,
                SubmittedWatermarkImageUrl = inspection.SubmittedWatermarkImagePath,
                SubmittedMicroPrintImageUrl = inspection.SubmittedMicroPrintImagePath,
                OperatorName = inspection.OperatorName
            };

            return View(vm);
        }

        // GET: Inspection/SecurityTermAnalysis/{id}
        public ActionResult SecurityTermAnalysis(int id)
        {
            var inspection = _inspectionService.GetById(id);
            if (inspection == null) return HttpNotFound();
            if (!CanAccessInspection(inspection))
            {
                Response.StatusCode = 403;
                return View("~/Views/Shared/Unauthorized.cshtml");
            }

            var refDoc = _referenceDocumentService.GetByIdWithRegions(inspection.ReferenceDocumentId);
            if (refDoc == null) return HttpNotFound();

            var vm = new ComparisonViewModel
            {
                Inspection = inspection,
                ReferenceDocument = refDoc,
                Regions = refDoc.Regions,
                ReferenceVisibleImageUrl = refDoc.VisibleImagePath,
                ReferenceUvImageUrl = refDoc.UvImagePath,
                ReferenceIrImageUrl = refDoc.IrImagePath,
                ReferenceWatermarkImageUrl = refDoc.WatermarkImagePath,
                ReferenceMicroPrintImageUrl = refDoc.MicroPrintImagePath,
                SubmittedImageUrl = inspection.SubmittedImagePath,
                SubmittedUvImageUrl = inspection.SubmittedUvImagePath,
                SubmittedIrImageUrl = inspection.SubmittedIrImagePath,
                SubmittedWatermarkImageUrl = inspection.SubmittedWatermarkImagePath,
                SubmittedMicroPrintImageUrl = inspection.SubmittedMicroPrintImagePath,
                OperatorName = inspection.OperatorName
            };

            return View(vm);
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult SaveDecision(int id, InspectionDecision decision, string operatorNote)
        {
            var inspection = _inspectionService.GetById(id);
            if (inspection == null) return HttpNotFound();
            if (!CanAccessInspection(inspection))
            {
                Response.StatusCode = 403;
                return View("~/Views/Shared/Unauthorized.cshtml");
            }

            var operatorName = CurrentUserFullName;
            _inspectionService.SaveDecision(id, decision, operatorNote, operatorName);
            TempData["SuccessMessage"] = "Karar kaydedildi.";
            return RedirectToAction("Compare", new { id = id });
        }

        // LIVE PDF VIEWER
        public ActionResult LivePdfViewer()
        {
            return View();
        }

        [Authorize]
        public ActionResult DocumentTextValidation()
        {
            return View();
        }

        [Authorize]
        public ActionResult Image(string path)
        {
            var physicalPath = MapVirtualToPhysicalSafe(path);
            if (string.IsNullOrWhiteSpace(physicalPath) || !System.IO.File.Exists(physicalPath))
                return HttpNotFound();

            var ext = Path.GetExtension(physicalPath).ToLowerInvariant();
            var mime = GetImageMimeType(ext);
            return File(physicalPath, mime);
        }

        [HttpPost]
        [Authorize]
        public JsonResult ValidateDocumentText(int? inspectionId, string checkType, string input, string checkDigit)
        {
            try
            {
                if (inspectionId.HasValue && inspectionId.Value > 0)
                {
                    var inspection = _inspectionService.GetById(inspectionId.Value);
                    if (inspection == null)
                        return Json(new { success = false, error = "İnceleme bulunamadı." });

                    if (!CanAccessInspection(inspection))
                        return Json(new { success = false, error = "Yetkiniz yok." });
                }

                var svc = new DocumentCheckDigitService();
                var result = svc.ValidateWithCheckDigit(checkType, input, checkDigit);

                return Json(new
                {
                    success = true,
                    validation = result
                });
            }
            catch (Exception ex)
            {
                return Json(new { success = false, error = ex.Message });
            }
        }

        #region WORKSTATION AJAX

        [Authorize]
        public JsonResult GetWorkstationData(int inspectionId)
        {
            try
            {
                var inspection = _inspectionService.GetById(inspectionId);
                if (inspection == null)
                    return Json(new { success = false, error = "İnceleme bulunamadı." }, JsonRequestBehavior.AllowGet);

                if (!CanAccessInspection(inspection))
                    return Json(new { success = false, error = "Yetkiniz yok." }, JsonRequestBehavior.AllowGet);

                var refDoc = _referenceDocumentService.GetByIdWithRegions(inspection.ReferenceDocumentId);
                var sessionId = inspectionId + "_" + (Session.SessionID ?? "s");

                // Burada referans ve şüpheli görsel yollarının doğru olduğundan emin olun
                return Json(new
                {
                    success = true,
                    sessionId = sessionId,
                    refDocName = refDoc != null ? refDoc.DocumentType + " – " + refDoc.Country : "Referans",
                    inspectedAt = inspection.InspectedAt.ToString("dd.MM.yyyy HH:mm"),
                    reference = new
                    {
                        vis = BuildReferenceImageToken(refDoc, "vis"),
                        uv = BuildReferenceImageToken(refDoc, "uv"),
                        ir = BuildReferenceImageToken(refDoc, "ir"),
                        watermark = BuildReferenceImageToken(refDoc, "watermark"),
                        micro = BuildReferenceImageToken(refDoc, "micro")
                    },
                    suspect = new
                    {
                        vis = inspection.SubmittedImagePath,
                        uv = inspection.SubmittedUvImagePath,
                        ir = inspection.SubmittedIrImagePath,
                        watermark = inspection.SubmittedWatermarkImagePath,
                        micro = inspection.SubmittedMicroPrintImagePath
                    }
                }, JsonRequestBehavior.AllowGet);
            }
            catch (Exception ex)
            {
                return Json(new { success = false, error = ex.Message }, JsonRequestBehavior.AllowGet);
            }
        }

        [Authorize]
        public JsonResult GetWorkstationImage(string imagePath)
        {
            try
            {
                if (string.IsNullOrEmpty(imagePath))
                    return Json(new { success = false, error = "Görsel yolu boş." }, JsonRequestBehavior.AllowGet);

                if (imagePath.StartsWith("ref:", StringComparison.OrdinalIgnoreCase))
                {
                    var protectedImage = BuildProtectedReferenceBase64(imagePath);
                    return LargeJson(new { success = true, base64 = protectedImage }, JsonRequestBehavior.AllowGet);
                }

                if (imagePath.StartsWith("/Uploads/References/", StringComparison.OrdinalIgnoreCase)
                    || imagePath.StartsWith("~/Uploads/References/", StringComparison.OrdinalIgnoreCase))
                {
                    return Json(new { success = false, error = "Referans görseller yalnızca korumalı token ile görüntülenebilir." }, JsonRequestBehavior.AllowGet);
                }

                // GÜVENLİ yol çözümlemesi
                var physicalPath = MapVirtualToPhysicalSafe(imagePath);
                if (!System.IO.File.Exists(physicalPath))
                    return Json(new { success = false, error = "Görsel dosya bulunamadı: " + imagePath }, JsonRequestBehavior.AllowGet);

                var base64 = BuildWorkstationImageDataUrl(physicalPath);
                return LargeJson(new { success = true, base64 = base64 }, JsonRequestBehavior.AllowGet);
            }
            catch (UnauthorizedAccessException ex)
            {
                return Json(new { success = false, error = "Erişim engellendi: " + ex.Message }, JsonRequestBehavior.AllowGet);
            }
            catch (Exception ex)
            {
                return Json(new { success = false, error = ex.Message }, JsonRequestBehavior.AllowGet);
            }
        }

        [Authorize]
        public ActionResult RunPdfForensics(int? inspectionId, int? id)
        {
            var resolvedId = inspectionId ?? id;
            if (!resolvedId.HasValue || resolvedId.Value <= 0)
            {
                if (Request.IsAjaxRequest() || Request.Headers["Accept"]?.Contains("application/json") == true)
                    return Json(new { success = false, error = "Geçerli bir inceleme ID gereklidir." }, JsonRequestBehavior.AllowGet);
                return HttpNotFound("İnceleme ID eksik.");
            }

            var inspection = _inspectionService.GetById(resolvedId.Value);
            if (inspection == null)
            {
                if (Request.IsAjaxRequest() || Request.Headers["Accept"]?.Contains("application/json") == true)
                    return Json(new { success = false, error = "İnceleme bulunamadı." }, JsonRequestBehavior.AllowGet);
                return HttpNotFound();
            }
            if (!CanAccessInspection(inspection))
            {
                if (Request.IsAjaxRequest() || Request.Headers["Accept"]?.Contains("application/json") == true)
                    return Json(new { success = false, error = "Yetkiniz yok." }, JsonRequestBehavior.AllowGet);
                Response.StatusCode = 403;
                return View("~/Views/Shared/Unauthorized.cshtml");
            }

            if (!Request.IsAjaxRequest() && Request.Headers["X-Requested-With"] != "XMLHttpRequest")
            {
                ViewBag.InspectionId = resolvedId.Value;
                return View("ForensicReport");
            }

            return RunPdfForensicsJson(resolvedId.Value);
        }

        private JsonResult RunPdfForensicsJson(int resolvedId)
        {
            try
            {
                var inspection = _inspectionService.GetById(resolvedId);
                if (inspection == null)
                    return Json(new { success = false, error = "İnceleme bulunamadı." }, JsonRequestBehavior.AllowGet);
                if (!CanAccessInspection(inspection))
                    return Json(new { success = false, error = "Yetkiniz yok." }, JsonRequestBehavior.AllowGet);

                // TODO: Burada PDF forensics yapılacaksa PdfForensicsService kullanılmalı.
                // Şu an görsel karşılaştırma yapılıyor, bu doğru değil.
                // Örnek: 
                // var pdfBytes = ...; 
                // var pdfForensics = new PdfForensicsService().Analyze(pdfBytes);
                // return Json(pdfForensics);

                var refDoc = _referenceDocumentService.GetByIdWithRegions(inspection.ReferenceDocumentId);
                string refVis = MapVirtualToPhysical(refDoc?.VisibleImagePath);
                string refUv = MapVirtualToPhysical(refDoc?.UvImagePath);
                string refIr = MapVirtualToPhysical(refDoc?.IrImagePath);
                string subVis = MapVirtualToPhysical(inspection.SubmittedImagePath);
                string subUv = MapVirtualToPhysical(inspection.SubmittedUvImagePath);
                string subIr = MapVirtualToPhysical(inspection.SubmittedIrImagePath);

                var forensicSvc = new ForensicAnalysisService();
                string refWm = MapVirtualToPhysical(refDoc?.WatermarkImagePath);
                string subWm = MapVirtualToPhysical(inspection.SubmittedWatermarkImagePath);
                string refMc = MapVirtualToPhysical(refDoc?.MicroPrintImagePath);
                string subMc = MapVirtualToPhysical(inspection.SubmittedMicroPrintImagePath);

                var report = forensicSvc.BuildFullReport(refVis, refUv, refIr, subVis, subUv, subIr,
                    refDoc?.Regions ?? Enumerable.Empty<DocumentRegion>(),
                    refWm, subWm, refMc, subMc,
                    resolvedId);

                var channels = report.ForensicByChannel.Select(c => new
                {
                    channel = c.Channel.ToString(),
                    available = c.Available,
                    score = c.ChannelForensicScore,
                    refImageUrl = BuildReferenceImageToken(refDoc, GetLayerKey(c.Channel)),
                    subImageUrl = GetSubmittedImagePath(inspection, c.Channel),
                    techniques = c.Techniques.Select(t => new
                    {
                        id = t.TechniqueId,
                        title = t.Title,
                        score = t.ScorePercent,
                        badge = t.BadgeClass,
                        label = t.StatusLabel,
                        findings = (t.Findings ?? new List<string>()).ToList()
                    }).ToList()
                }).ToList();

                var channelAnalysis = report.ChannelAnalysis?.Results?.Select(r => new
                {
                    type = r.TypeLabel,
                    score = r.SimilarityPercent,
                    badge = r.BadgeClass,
                    label = r.StatusLabel,
                    findings = (r.Findings ?? new List<string>()).ToList()
                }).ToList();

                var priorityTechniques = (report.PriorityTechniques ?? new List<ForensicTechniqueResult>())
                    .Select(t => new
                    {
                        id = t.TechniqueId,
                        title = t.Title,
                        score = t.ScorePercent,
                        badge = t.BadgeClass,
                        label = t.StatusLabel,
                        findings = (t.Findings ?? new List<string>()).ToList()
                    }).ToList();

                var result = new
                {
                    success = true,
                    geometryValid = report.GeometryValid,
                    geometryAligned = report.Geometry?.AutoAligned ?? false,
                    geometrySummary = report.Geometry?.Summary,
                    geometryErrors = report.Geometry?.Errors ?? new List<string>(),
                    geometryWarnings = report.Geometry?.Warnings ?? new List<string>(),
                    combinedScore = report.CombinedOverallScore,
                    combinedVerdict = report.CombinedVerdict,
                    combinedBadge = report.CombinedBadge,
                    forensicAggregateScore = report.ForensicAggregateScore,
                    priorityAggregateScore = report.PriorityAggregateScore,
                    channels = channels,
                    channelAnalysis = channelAnalysis,
                    priorityTechniques = priorityTechniques
                };

                return Json(result, JsonRequestBehavior.AllowGet);
            }
            catch (Exception ex)
            {
                return Json(new { success = false, error = ex.Message }, JsonRequestBehavior.AllowGet);
            }
        }

        [HttpPost]
        [Authorize]
        [ValidateAntiForgeryToken]
        public JsonResult AnalyzeSecurityTerm(int inspectionId, string termId)
        {
            try
            {
                var inspection = _inspectionService.GetById(inspectionId);
                if (inspection == null)
                    return Json(new { success = false, error = "İnceleme bulunamadı." });
                if (!CanAccessInspection(inspection))
                    return Json(new { success = false, error = "Yetkiniz yok." });

                var refDoc = _referenceDocumentService.GetByIdWithRegions(inspection.ReferenceDocumentId);
                if (refDoc == null)
                    return Json(new { success = false, error = "Referans belge bulunamadı." });

                var svc = new DocumentSecurityTermAnalysisService();
                var analysis = svc.Analyze(new DocumentSecurityTermAnalysisRequest
                {
                    TermId = termId,
                    RefVis = MapVirtualToPhysical(refDoc.VisibleImagePath),
                    SubVis = MapVirtualToPhysical(inspection.SubmittedImagePath),
                    RefUv = MapVirtualToPhysical(refDoc.UvImagePath),
                    SubUv = MapVirtualToPhysical(inspection.SubmittedUvImagePath),
                    RefIr = MapVirtualToPhysical(refDoc.IrImagePath),
                    SubIr = MapVirtualToPhysical(inspection.SubmittedIrImagePath),
                    RefWatermark = MapVirtualToPhysical(refDoc.WatermarkImagePath),
                    SubWatermark = MapVirtualToPhysical(inspection.SubmittedWatermarkImagePath),
                    RefMicro = MapVirtualToPhysical(refDoc.MicroPrintImagePath),
                    SubMicro = MapVirtualToPhysical(inspection.SubmittedMicroPrintImagePath)
                });

                if (!analysis.Success)
                    return Json(new { success = false, error = analysis.Message });

                return Json(new
                {
                    success = true,
                    available = analysis.Available,
                    message = analysis.Message,
                    layer = analysis.Layer,
                    score = analysis.ScorePercent,
                    badge = analysis.BadgeClass,
                    term = new
                    {
                        id = analysis.Term.TechniqueId,
                        title = analysis.Term.TitleTr,
                        category = analysis.Term.CategoryTr,
                        description = analysis.Term.DescriptionTr,
                        requiredLayers = analysis.Term.RequiredLayers,
                        requiredDevice = analysis.Term.RequiredDeviceTr,
                        expected = analysis.Term.ExpectedObservationTr,
                        risk = analysis.Term.ForgeryIndicatorsTr
                    },
                    techniques = analysis.Techniques.Select(t => new
                    {
                        id = t.TechniqueId,
                        title = t.Title,
                        description = t.Description,
                        score = t.ScorePercent,
                        badge = t.BadgeClass,
                        label = t.StatusLabel,
                        findings = (t.Findings ?? new List<string>()).ToList()
                    }).ToList()
                });
            }
            catch (Exception ex)
            {
                return Json(new { success = false, error = ex.Message });
            }
        }

        [HttpPost]
        [Authorize]
        public JsonResult ReanalyzeRegion(int inspectionId, int regionId,
            int subX, int subY, int subW, int subH, string channel)
        {
            try
            {
                var inspection = _inspectionService.GetById(inspectionId);
                if (inspection == null)
                    return Json(new { success = false, error = "İnceleme bulunamadı." });
                if (!CanAccessInspection(inspection))
                    return Json(new { success = false, error = "Yetkiniz yok." });

                var refDoc = _referenceDocumentService.GetByIdWithRegions(inspection.ReferenceDocumentId);

                // ✅ FIX: Auto-align referans bölgesini incelenen belge koordinatlarına göre ayarla
                DocumentRegion refRegion;
                DocumentRegion subRegion = new DocumentRegion { X = subX, Y = subY, Width = Math.Max(1, subW), Height = Math.Max(1, subH) };

                if (regionId > 0 && refDoc?.Regions != null)
                {
                    var r = refDoc.Regions.FirstOrDefault(x => x.Id == regionId);
                    if (r != null)
                    {
                        // ✅ Referans bölgesi mevcut → kullan
                        refRegion = r;
                    }
                    else
                    {
                        // ✅ Bölge bulunamadı → seçilen alan ile aynı koordinatlarda refta da krop et
                        refRegion = new DocumentRegion { X = subX, Y = subY, Width = subW, Height = subH };
                    }
                }
                else
                {
                    // ✅ regionId yok → auto-align: seçilen alanı referansta da aynı yerde krop et
                    refRegion = new DocumentRegion { X = subX, Y = subY, Width = subW, Height = subH };
                }

                // ✅ Channel parametresine göre doğru katmanı seç
                string refVis, subVis;
                var ch = (channel ?? "vis").ToLower();

                if (ch == "uv")
                {
                    refVis = MapVirtualToPhysical(refDoc?.UvImagePath);
                    subVis = MapVirtualToPhysical(inspection.SubmittedUvImagePath);
                }
                else if (ch == "ir")
                {
                    refVis = MapVirtualToPhysical(refDoc?.IrImagePath);
                    subVis = MapVirtualToPhysical(inspection.SubmittedIrImagePath);
                }
                else if (ch == "watermark")
                {
                    refVis = MapVirtualToPhysical(refDoc?.WatermarkImagePath);
                    subVis = MapVirtualToPhysical(inspection.SubmittedWatermarkImagePath);
                }
                else if (ch == "micro")
                {
                    refVis = MapVirtualToPhysical(refDoc?.MicroPrintImagePath);
                    subVis = MapVirtualToPhysical(inspection.SubmittedMicroPrintImagePath);
                }
                else
                {
                    refVis = MapVirtualToPhysical(refDoc?.VisibleImagePath);
                    subVis = MapVirtualToPhysical(inspection.SubmittedImagePath);
                }

                if (string.IsNullOrEmpty(refVis) || !System.IO.File.Exists(refVis)
                    || string.IsNullOrEmpty(subVis) || !System.IO.File.Exists(subVis))
                {
                    return Json(new
                    {
                        success = false,
                        error = "Seçilen kanal için referans veya incelenen görsel bulunamadı."
                    });
                }

                string refUvPath = MapVirtualToPhysical(refDoc?.UvImagePath);
                string subUvPath = MapVirtualToPhysical(inspection.SubmittedUvImagePath);
                string refIrPath = MapVirtualToPhysical(refDoc?.IrImagePath);
                string subIrPath = MapVirtualToPhysical(inspection.SubmittedIrImagePath);

                int origSubW, origSubH, refW, refH;
                DocumentImageAlignmentService.GetImageSize(subVis, out origSubW, out origSubH);
                DocumentImageAlignmentService.GetImageSize(refVis, out refW, out refH);

                subRegion = ClampRegionToImage(subRegion, origSubW, origSubH);

                if (regionId <= 0)
                {
                    refRegion = DocumentImageAlignmentService.MapRegionToReferenceSpace(
                        subRegion, origSubW, origSubH, refW, refH);
                }
                refRegion = ClampRegionToImage(refRegion, refW, refH);

                var forensicSvc = new ForensicAnalysisService();
                var result = forensicSvc.AnalyzeRegion(
                    refVis, subVis, refUvPath, subUvPath, refIrPath, subIrPath,
                    refRegion, subRegion, inspectionId);

                // Kırpılmış görselleri Base64'e çevir (hizalı koordinatlar)
                string refCropBase64 = null, subCropBase64 = null;
                string cropError = null;
                try
                {
                    if (!string.IsNullOrEmpty(refVis) && System.IO.File.Exists(refVis))
                    {
                        using (var refImg = System.Drawing.Image.FromFile(refVis))
                        using (var refCrop = CropImage(refImg, refRegion.X, refRegion.Y, refRegion.Width, refRegion.Height))
                        {
                            refCropBase64 = ImageToBase64(refCrop, System.Drawing.Imaging.ImageFormat.Jpeg);
                        }
                    }
                    if (!string.IsNullOrEmpty(subVis) && System.IO.File.Exists(subVis))
                    {
                        using (var subImg = System.Drawing.Image.FromFile(subVis))
                        using (var subCrop = CropImage(subImg, subRegion.X, subRegion.Y, subRegion.Width, subRegion.Height))
                        {
                            subCropBase64 = ImageToBase64(subCrop, System.Drawing.Imaging.ImageFormat.Jpeg);
                        }
                    }
                }
                catch (System.Exception ex) { cropError = ex.Message; }

                double score = Math.Round(result.AggregateScore, 1);
                return LargeJson(new
                {
                    success = true,
                    similarityPercent = score,
                    forensicAggregate = Math.Round(score * 0.9, 1),
                    statusLabel = score >= 80 ? "Uyumlu" : score >= 55 ? "Şüpheli" : "Yüksek Sapma",
                    badgeClass = score >= 80 ? "success" : score >= 55 ? "warning" : "danger",
                    refCropBase64 = refCropBase64,
                    subCropBase64 = subCropBase64,
                    refCrop = new { x = refRegion.X, y = refRegion.Y, w = refRegion.Width, h = refRegion.Height },
                    subCrop = new { x = subRegion.X, y = subRegion.Y, w = subRegion.Width, h = subRegion.Height },
                    findings = result.AllTechniques()
                        .SelectMany(t => (t.Findings != null && t.Findings.Any())
                            ? t.Findings.Take(1)
                            : new[] { $"{t.Title}: %{t.ScorePercent:F1}" })
                        .Take(8).ToList(),
                    techniques = result.AllTechniques().Select(t => new
                    {
                        id = t.TechniqueId,
                        title = t.Title,
                        score = t.ScorePercent,
                        badge = t.BadgeClass,
                        label = t.StatusLabel,
                        findings = (t.Findings ?? new List<string>()).ToList()
                    }).ToList(),
                    semanticCount = result.SemanticTechniques?.Count ?? 0,
                    channel = ch,
                    cropError = cropError
                }, JsonRequestBehavior.AllowGet);
            }
            catch (Exception ex)
            {
                return Json(new { success = false, error = ex.Message });
            }
        }

        [Authorize]
        public JsonResult GetTimeline(string sessionId, int limit = 30)
        {
            var svc = new ForensicAuditService();
            var events = svc.GetTimeline(sessionId, limit);
            return Json(new
            {
                success = true,
                events = events.Select(e => new
                {
                    id = e.Id,
                    type = e.EventType.ToString(),
                    timestamp = e.Timestamp.ToString("HH:mm:ss"),
                    details = e.Details
                })
            }, JsonRequestBehavior.AllowGet);
        }

        [HttpPost]
        [Authorize]
        public JsonResult AddAdvancedAnnotation(string sessionId, string layerId, string type,
            string label, string description, string risk, string category,
            bool mirroredToAll, double nx, double ny, double nw, double nh, string pointsJson)
        {
            try
            {
                if (!Enum.TryParse(risk ?? "Medium", true, out RiskLevel riskLevel))
                    riskLevel = RiskLevel.Medium;
                if (!Enum.TryParse(category ?? "Suspicious", true, out AnnotationCategory annCat))
                    annCat = AnnotationCategory.Suspicious;
                if (!Enum.TryParse(type ?? "Rectangle", true, out AnnotationType annType))
                    annType = AnnotationType.Rectangle;

                var ann = new AdvancedAnnotation
                {
                    SessionId = sessionId ?? "",
                    LayerId = layerId ?? "vis",
                    Type = annType,
                    Label = label ?? "",
                    Description = description ?? "",
                    Risk = riskLevel,
                    Category = annCat,
                    MirroredToAll = mirroredToAll,
                    Bounds = new NormRect(nx, ny, nw, nh),
                    Points = ParseAnnotationPoints(pointsJson),
                    CreatedBy = User.Identity.Name,
                    CreatedAt = DateTime.UtcNow
                };
                var added = LayerSyncManager.Instance.AddAnnotation(sessionId ?? "", ann);
                return Json(new { success = true, id = added.Id });
            }
            catch (Exception ex) { return Json(new { success = false, error = ex.Message }); }
        }

        private static List<NormPoint> ParseAnnotationPoints(string pointsJson)
        {
            if (string.IsNullOrWhiteSpace(pointsJson))
                return new List<NormPoint>();

            try
            {
                return JsonConvert.DeserializeObject<List<NormPoint>>(pointsJson) ?? new List<NormPoint>();
            }
            catch
            {
                return new List<NormPoint>();
            }
        }

        [HttpPost]
        [Authorize]
        public JsonResult UpdateAdvancedAnnotation(string sessionId, string annotationId,
            string label, string description, string risk, string category)
        {
            try
            {
                if (!Enum.TryParse(risk ?? "Medium", true, out RiskLevel riskLevel))
                    riskLevel = RiskLevel.Medium;
                if (!Enum.TryParse(category ?? "Suspicious", true, out AnnotationCategory annCat))
                    annCat = AnnotationCategory.Suspicious;
                LayerSyncManager.Instance.UpdateAnnotation(sessionId ?? "", annotationId, label, description, riskLevel, annCat);
                return Json(new { success = true });
            }
            catch (Exception ex) { return Json(new { success = false, error = ex.Message }); }
        }

        [HttpPost]
        [Authorize]
        public JsonResult DeleteAdvancedAnnotation(string sessionId, string annotationId)
        {
            try
            {
                LayerSyncManager.Instance.DeleteAnnotation(sessionId ?? "", annotationId);
                return Json(new { success = true });
            }
            catch (Exception ex) { return Json(new { success = false, error = ex.Message }); }
        }

        [Authorize]
        public JsonResult GetAdvancedAnnotations(string sessionId)
        {
            try
            {
                var anns = LayerSyncManager.Instance.GetAnnotations(sessionId ?? "");
                return Json(new { success = true, annotations = anns }, JsonRequestBehavior.AllowGet);
            }
            catch (Exception ex) { return Json(new { success = false, error = ex.Message }, JsonRequestBehavior.AllowGet); }
        }

        [HttpPost]
        [Authorize]
        public JsonResult UndoAnnotation(string sessionId)
        {
            try
            {
                LayerSyncManager.Instance.Undo(sessionId ?? "");
                var anns = LayerSyncManager.Instance.GetAnnotations(sessionId ?? "");
                return Json(new { success = true, annotations = anns });
            }
            catch (Exception ex) { return Json(new { success = false, error = ex.Message }); }
        }

        [HttpPost]
        [Authorize]
        public JsonResult RedoAnnotation(string sessionId)
        {
            try
            {
                LayerSyncManager.Instance.Redo(sessionId ?? "");
                var anns = LayerSyncManager.Instance.GetAnnotations(sessionId ?? "");
                return Json(new { success = true, annotations = anns });
            }
            catch (Exception ex) { return Json(new { success = false, error = ex.Message }); }
        }

        [HttpPost]
        [Authorize]
        public JsonResult ResizeAdvancedAnnotation(string sessionId, string annotationId,
            double nx, double ny, double nw, double nh)
        {
            try
            {
                LayerSyncManager.Instance.ResizeAnnotation(sessionId ?? "", annotationId, nx, ny, nw, nh);
                return Json(new { success = true });
            }
            catch (Exception ex) { return Json(new { success = false, error = ex.Message }); }
        }

        [HttpPost]
        [Authorize]
        public JsonResult ToggleAnnotationLock(string sessionId, string annotationId)
        {
            try
            {
                LayerSyncManager.Instance.ToggleLock(sessionId ?? "", annotationId);
                return Json(new { success = true });
            }
            catch (Exception ex) { return Json(new { success = false, error = ex.Message }); }
        }

        [HttpPost]
        [Authorize]
        public JsonResult SyncZoom(string sessionId, double factor, double cx, double cy)
        {
            LayerSyncManager.Instance.ApplyZoom(sessionId ?? "", factor, cx, cy);
            return Json(new { success = true });
        }

        [HttpPost]
        [Authorize]
        public JsonResult SyncFitToView(string sessionId, double imageW, double imageH, double vpW, double vpH)
        {
            LayerSyncManager.Instance.FitToView(sessionId ?? "", imageW, imageH, vpW, vpH);
            return Json(new { success = true });
        }

        [HttpPost]
        [Authorize]
        public JsonResult SyncSwitchLayer(string sessionId, string layerId)
        {
            if (!Enum.TryParse(layerId ?? "VIS", true, out ViewerLayerId layer))
                layer = ViewerLayerId.VIS;
            LayerSyncManager.Instance.SwitchLayer(sessionId ?? "", layer);
            return Json(new { success = true });
        }

        [HttpPost]
        [Authorize]
        public JsonResult SetSyncLock(string sessionId, bool locked)
        {
            LayerSyncManager.Instance.SetSyncLock(sessionId ?? "", locked);
            return Json(new { success = true });
        }



        #endregion

        #region EXPORT

        [Authorize]
        public ActionResult ExportForensicReport(int inspectionId)
        {
            try
            {
                var inspection = _inspectionService.GetById(inspectionId);
                if (inspection == null) return HttpNotFound();
                if (!CanAccessInspection(inspection))
                {
                    Response.StatusCode = 403;
                    return View("~/Views/Shared/Unauthorized.cshtml");
                }

                var refDoc = _referenceDocumentService.GetByIdWithRegions(inspection.ReferenceDocumentId);
                string refVis = MapVirtualToPhysical(refDoc?.VisibleImagePath);
                string refUv = MapVirtualToPhysical(refDoc?.UvImagePath);
                string refIr = MapVirtualToPhysical(refDoc?.IrImagePath);
                string subVis = MapVirtualToPhysical(inspection.SubmittedImagePath);
                string subUv = MapVirtualToPhysical(inspection.SubmittedUvImagePath);
                string subIr = MapVirtualToPhysical(inspection.SubmittedIrImagePath);

                var svc = new ForensicAnalysisService();
                var report = svc.BuildFullReport(refVis, refUv, refIr, subVis, subUv, subIr,
                    refDoc?.Regions ?? Enumerable.Empty<DocumentRegion>(),
                    MapVirtualToPhysical(refDoc?.WatermarkImagePath),
                    MapVirtualToPhysical(inspection.SubmittedWatermarkImagePath),
                    MapVirtualToPhysical(refDoc?.MicroPrintImagePath),
                    MapVirtualToPhysical(inspection.SubmittedMicroPrintImagePath),
                    inspectionId);

                var pkg = new ForensicExportPackage
                {
                    SessionId = inspectionId.ToString(),
                    ExportedAt = DateTime.UtcNow,
                    ExportedBy = User.Identity.Name,
                    DocumentRef = refDoc != null ? refDoc.DocumentType + " – " + refDoc.Country : "",
                    OverallRisk = report.CombinedOverallScore,
                    Verdict = report.CombinedVerdict
                };
                var exportSvc = new ForensicExportService();
                var json = exportSvc.BuildJsonReport(pkg);
                var bytes = System.Text.Encoding.UTF8.GetBytes(json);
                return File(bytes, "application/json",
                    $"ForensicReport_Inspection_{inspectionId}_{DateTime.Now:yyyyMMdd_HHmm}.json");
            }
            catch (Exception ex)
            {
                TempData["ErrorMessage"] = "Rapor oluşturulamadı: " + ex.Message;
                return RedirectToAction("ForensicWorkstation", new { id = inspectionId });
            }
        }

        [Authorize]
        public ActionResult ExportAnnotations(string sessionId)
        {
            var anns = LayerSyncManager.Instance.GetAnnotations(sessionId ?? "");
            var json = JsonConvert.SerializeObject(anns, Formatting.Indented);
            var bytes = System.Text.Encoding.UTF8.GetBytes(json);
            return File(bytes, "application/json",
                $"Annotations_{sessionId}_{DateTime.Now:yyyyMMddHHmm}.json");
        }

        #endregion

        #region LIVE PDF VIEWER AJAX

        [HttpPost]
        [Authorize]
        public JsonResult InitPdfSession(string pdfUrl)
        {
            try
            {
                if (string.IsNullOrWhiteSpace(pdfUrl))
                    return Json(new { success = false, error = "PDF URL boş." });

                var svc = new PdfRenderService();
                var info = Task.Run(() => svc.InitializePdfSessionAsync(pdfUrl)).GetAwaiter().GetResult();
                return Json(new { success = true, sessionId = info.SessionId, totalPages = info.PageCount });
            }
            catch (Exception ex)
            {
                return Json(new { success = false, error = ex.Message });
            }
        }

        [Authorize]
        public JsonResult GetPdfPage(string sessionId, int pageIndex, int dpi = 150)
        {
            try
            {
                if (string.IsNullOrEmpty(sessionId))
                    return Json(new { success = false, error = "Oturum ID eksik." }, JsonRequestBehavior.AllowGet);

                dpi = Math.Max(72, Math.Min(300, dpi));
                var svc = new PdfRenderService();
                var base64 = svc.GetSinglePageBase64(sessionId, pageIndex, dpi);
                return Json(new { success = true, page = pageIndex + 1, base64 = base64 }, JsonRequestBehavior.AllowGet);
            }
            catch (Exception ex)
            {
                return Json(new { success = false, error = ex.Message }, JsonRequestBehavior.AllowGet);
            }
        }

        [Authorize]
        public JsonResult AnalyzePdfPage(string sessionId, int pageIndex, int dpi = 150)
        {
            try
            {
                if (string.IsNullOrEmpty(sessionId))
                    return Json(new { success = false, error = "Oturum ID eksik." }, JsonRequestBehavior.AllowGet);

                dpi = Math.Max(72, Math.Min(300, dpi));
                var pdfSvc = new PdfRenderService();
                var base64 = pdfSvc.GetSinglePageBase64(sessionId, pageIndex, dpi);

                var b64Data = base64.Contains(",") ? base64.Substring(base64.IndexOf(',') + 1) : base64;
                PageAnalysisResult analysis;
                using (var ms = new MemoryStream(Convert.FromBase64String(b64Data)))
                using (var bmp = new System.Drawing.Bitmap(ms))
                {
                    var analysisSvc = new ImageAnalysisService();
                    analysis = analysisSvc.AnalyzeAsync(bmp).GetAwaiter().GetResult();
                }

                return Json(new
                {
                    success = true,
                    page = pageIndex + 1,
                    base64 = base64,
                    overallRisk = analysis.OverallRiskScore,
                    riskBadge = analysis.RiskBadge,
                    riskLabel = analysis.RiskLabel,
                    confidenceLevel = analysis.ConfidenceLevel,
                    manipulationProb = analysis.ManipulationProb,
                    findings = analysis.Findings,
                    suspiciousRegions = analysis.SuspiciousRegions.Select(r => new
                    {
                        x = r.X,
                        y = r.Y,
                        width = r.Width,
                        height = r.Height,
                        label = r.Label,
                        riskScore = r.RiskScore,
                        heatmapColor = r.HeatmapColor
                    }),
                    heatmap = analysis.Heatmap.Select(h => new
                    {
                        x = h.X,
                        y = h.Y,
                        w = h.W,
                        h2 = h.H,
                        risk = h.Risk,
                        color = h.Color
                    }),
                    ocrBlocks = analysis.OcrBlocks.Select(b => new
                    {
                        x = b.X,
                        y = b.Y,
                        width = b.Width,
                        height = b.Height,
                        text = b.Text,
                        confidence = b.Confidence
                    }),
                    metrics = analysis.Metrics.Select(m => new
                    {
                        name = m.Name,
                        rawScore = m.RawScore,
                        interpretation = m.Interpretation
                    }),
                    analysisDurationMs = analysis.AnalysisDurationMs
                }, JsonRequestBehavior.AllowGet);
            }
            catch (Exception ex)
            {
                return Json(new { success = false, error = ex.Message }, JsonRequestBehavior.AllowGet);
            }
        }

        [Authorize]
        public JsonResult GetPdfPageDirect(string pdfUrl, int pageIndex = 0, int dpi = 150)
        {
            try
            {
                if (string.IsNullOrWhiteSpace(pdfUrl))
                    return Json(new { success = false, error = "PDF URL boş." }, JsonRequestBehavior.AllowGet);

                dpi = Math.Max(72, Math.Min(300, dpi));
                var pdfSvc = new PdfRenderService();
                var info = Task.Run(() => pdfSvc.InitializePdfSessionAsync(pdfUrl)).GetAwaiter().GetResult();

                if (pageIndex < 0 || pageIndex >= info.PageCount)
                    return Json(new { success = false, error = $"Geçersiz sayfa indexi. PDF {info.PageCount} sayfa içeriyor." }, JsonRequestBehavior.AllowGet);

                var base64 = pdfSvc.GetSinglePageBase64(info.SessionId, pageIndex, dpi);
                return Json(new { success = true, page = pageIndex + 1, totalPages = info.PageCount, base64 = base64 }, JsonRequestBehavior.AllowGet);
            }
            catch (Exception ex)
            {
                return Json(new { success = false, error = ex.Message }, JsonRequestBehavior.AllowGet);
            }
        }

        #endregion

        #region Helpers

        private string SaveUploadedFile(System.Web.HttpPostedFileBase file, string prefix)
        {
            if (file == null || file.ContentLength == 0) return null;

            var uploadDir = UploadStorage.GetUploadDirectory("Inspections");

            var extension = Path.GetExtension(file.FileName);
            if (string.IsNullOrWhiteSpace(extension))
                extension = ".png";
            if (!IsAllowedImageExtension(extension))
                throw new InvalidOperationException("Sadece .jpg, .jpeg, .png, .bmp, .tif veya .tiff dosyaları yüklenebilir.");

            var fileName = $"{prefix}_{Guid.NewGuid()}{extension}";
            var filePath = Path.Combine(uploadDir, fileName);
            file.SaveAs(filePath);
            return UploadStorage.ToUploadsVirtualPath("Inspections", fileName);
        }

        private System.Drawing.Image CropImage(System.Drawing.Image sourceImage, int x, int y, int width, int height)
        {
            x = Math.Max(0, Math.Min(sourceImage.Width - 1, x));
            y = Math.Max(0, Math.Min(sourceImage.Height - 1, y));
            width = Math.Max(1, Math.Min(sourceImage.Width - x, width));
            height = Math.Max(1, Math.Min(sourceImage.Height - y, height));

            var cropRect = new System.Drawing.Rectangle(x, y, width, height);
            var bmp = new System.Drawing.Bitmap(width, height);
            using (var graphics = System.Drawing.Graphics.FromImage(bmp))
            {
                graphics.DrawImage(sourceImage, new System.Drawing.Rectangle(0, 0, width, height), cropRect, System.Drawing.GraphicsUnit.Pixel);
            }
            return bmp;
        }

        private string ImageToBase64(System.Drawing.Image image, System.Drawing.Imaging.ImageFormat format)
        {
            using (var ms = new System.IO.MemoryStream())
            {
                image.Save(ms, format);
                var bytes = ms.ToArray();
                return "data:image/" + (format.Equals(System.Drawing.Imaging.ImageFormat.Jpeg) ? "jpeg" : "png") + ";base64," + Convert.ToBase64String(bytes);
            }
        }

        private JsonResult LargeJson(object data, JsonRequestBehavior behavior)
        {
            return new JsonResult
            {
                Data = data,
                JsonRequestBehavior = behavior,
                MaxJsonLength = int.MaxValue,
                RecursionLimit = 100
            };
        }

        private static string BuildWorkstationImageDataUrl(string physicalPath)
        {
            var extension = Path.GetExtension(physicalPath);
            if (IsBrowserFriendlyImageExtension(extension))
            {
                var bytes = System.IO.File.ReadAllBytes(physicalPath);
                return "data:" + GetImageMimeType(extension) + ";base64," + Convert.ToBase64String(bytes);
            }

            using (var image = System.Drawing.Image.FromFile(physicalPath))
            using (var ms = new System.IO.MemoryStream())
            {
                image.Save(ms, System.Drawing.Imaging.ImageFormat.Jpeg);
                return "data:image/jpeg;base64," + Convert.ToBase64String(ms.ToArray());
            }
        }

        private static bool IsBrowserFriendlyImageExtension(string extension)
        {
            return string.Equals(extension, ".jpg", StringComparison.OrdinalIgnoreCase)
                || string.Equals(extension, ".jpeg", StringComparison.OrdinalIgnoreCase)
                || string.Equals(extension, ".png", StringComparison.OrdinalIgnoreCase);
        }

        private string MapVirtualToPhysicalSafe(string virtualPath)
        {
            if (string.IsNullOrEmpty(virtualPath)) return null;
            // Sadece izin verilen klasörler
            var allowedPrefixes = new[] { "/Uploads/Inspections/" };
            if (!allowedPrefixes.Any(p => virtualPath.StartsWith(p, StringComparison.OrdinalIgnoreCase)))
                throw new UnauthorizedAccessException("Geçersiz dosya yolu.");

            var physical = UploadStorage.MapUploadsVirtualPath(
                virtualPath,
                vp => Server.MapPath("~" + (vp.StartsWith("/") ? vp : "/" + vp)));
            if (string.IsNullOrWhiteSpace(physical))
                throw new UnauthorizedAccessException("Geçersiz dosya yolu.");
            return physical;
        }

        private static string BuildReferenceImageToken(ReferenceDocument refDoc, string layer)
        {
            if (refDoc == null || string.IsNullOrWhiteSpace(GetReferenceImagePath(refDoc, layer)))
                return null;

            return "ref:" + refDoc.Id + ":" + layer;
        }

        private string BuildProtectedReferenceBase64(string token)
        {
            var parts = (token ?? string.Empty).Split(':');
            if (parts.Length != 3 || !int.TryParse(parts[1], out var referenceDocumentId))
                throw new UnauthorizedAccessException("Geçersiz referans görsel token'ı.");

            var layer = NormalizeReferenceLayer(parts[2]);
            var refDoc = _referenceDocumentService.GetById(referenceDocumentId);
            if (refDoc == null)
                throw new UnauthorizedAccessException("Referans belge bulunamadı.");

            var virtualPath = GetReferenceImagePath(refDoc, layer);
            var physicalPath = UploadStorage.TryMapUploadsVirtualPath(
                virtualPath,
                vp => Server.MapPath("~" + (vp.StartsWith("/") ? vp : "/" + vp)));

            if (string.IsNullOrWhiteSpace(physicalPath) || !System.IO.File.Exists(physicalPath))
                throw new FileNotFoundException("Referans görsel dosyası bulunamadı.");

            ApplyProtectedImageHeaders();

            var documentLabel = refDoc.DocumentType + " - " + refDoc.Country + " #" + refDoc.Id;
            var layerLabel = GetReferenceLayerLabel(layer);
            ProtectedReferenceImageService.LogAccess(GetWatermarkUserLabel(), documentLabel, layerLabel, physicalPath);
            var bytes = ProtectedReferenceImageService.BuildWatermarkedJpeg(
                physicalPath,
                GetWatermarkUserLabel(),
                documentLabel,
                layerLabel);

            return "data:image/jpeg;base64," + Convert.ToBase64String(bytes);
        }

        private static string NormalizeReferenceLayer(string layer)
        {
            switch ((layer ?? string.Empty).Trim().ToLowerInvariant())
            {
                case "uv": return "uv";
                case "ir": return "ir";
                case "watermark": return "watermark";
                case "micro":
                case "microprint": return "micro";
                case "vis":
                case "visible":
                default: return "vis";
            }
        }

        private static string GetReferenceImagePath(ReferenceDocument doc, string layer)
        {
            if (doc == null) return null;

            switch (NormalizeReferenceLayer(layer))
            {
                case "uv": return doc.UvImagePath;
                case "ir": return doc.IrImagePath;
                case "watermark": return doc.WatermarkImagePath;
                case "micro": return doc.MicroPrintImagePath;
                case "vis":
                default: return doc.VisibleImagePath;
            }
        }

        private static string GetLayerKey(ImageChannel channel)
        {
            switch (channel)
            {
                case ImageChannel.UV: return "uv";
                case ImageChannel.IR: return "ir";
                case ImageChannel.Visible:
                default: return "vis";
            }
        }

        private static string GetSubmittedImagePath(InspectionCase inspection, ImageChannel channel)
        {
            if (inspection == null) return null;

            switch (channel)
            {
                case ImageChannel.UV: return inspection.SubmittedUvImagePath;
                case ImageChannel.IR: return inspection.SubmittedIrImagePath;
                case ImageChannel.Visible:
                default: return inspection.SubmittedImagePath;
            }
        }

        private static DocumentRegion ClampRegionToImage(DocumentRegion region, int imageWidth, int imageHeight)
        {
            if (region == null) return null;
            if (imageWidth <= 0 || imageHeight <= 0)
                return new DocumentRegion
                {
                    Id = region.Id,
                    ReferenceDocumentId = region.ReferenceDocumentId,
                    RegionType = region.RegionType,
                    CustomRegionName = region.CustomRegionName,
                    X = Math.Max(0, region.X),
                    Y = Math.Max(0, region.Y),
                    Width = Math.Max(1, region.Width),
                    Height = Math.Max(1, region.Height)
                };

            var x = Math.Max(0, Math.Min(imageWidth - 1, region.X));
            var y = Math.Max(0, Math.Min(imageHeight - 1, region.Y));
            var width = Math.Max(1, Math.Min(region.Width, imageWidth - x));
            var height = Math.Max(1, Math.Min(region.Height, imageHeight - y));

            return new DocumentRegion
            {
                Id = region.Id,
                ReferenceDocumentId = region.ReferenceDocumentId,
                RegionType = region.RegionType,
                CustomRegionName = region.CustomRegionName,
                X = x,
                Y = y,
                Width = width,
                Height = height
            };
        }

        private static string GetReferenceLayerLabel(string layer)
        {
            switch (NormalizeReferenceLayer(layer))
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
            var fullName = (Session["UserFullName"] ?? string.Empty).ToString();
            var userName = CurrentUserName;

            if (!string.IsNullOrWhiteSpace(fullName) && !string.Equals(fullName, userName, StringComparison.OrdinalIgnoreCase))
                return fullName + " (" + userName + ")";

            return string.IsNullOrWhiteSpace(userName) ? "Bilinmeyen kullanici" : userName;
        }

        private void ApplyProtectedImageHeaders()
        {
            Response.Cache.SetCacheability(System.Web.HttpCacheability.NoCache);
            Response.Cache.SetNoStore();
            Response.Cache.SetRevalidation(System.Web.HttpCacheRevalidation.AllCaches);
            Response.Cache.SetExpires(DateTime.UtcNow.AddMinutes(-1));
            Response.AppendHeader("Pragma", "no-cache");
            Response.AppendHeader("X-Content-Type-Options", "nosniff");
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

        private static string GetImageMimeType(string extension)
        {
            if (string.Equals(extension, ".png", StringComparison.OrdinalIgnoreCase))
                return "image/png";
            if (string.Equals(extension, ".gif", StringComparison.OrdinalIgnoreCase))
                return "image/gif";
            if (string.Equals(extension, ".bmp", StringComparison.OrdinalIgnoreCase))
                return "image/bmp";
            if (string.Equals(extension, ".tif", StringComparison.OrdinalIgnoreCase)
                || string.Equals(extension, ".tiff", StringComparison.OrdinalIgnoreCase))
                return "image/tiff";
            return "image/jpeg";
        }
        private string GetPhysicalPathForPage(InspectionCase insp, bool isReference, int pageIndex)
        {
            // TODO: Gerçek dosya yolunu döndürecek mantığı ekleyin.
            // Geçici olarak App_Data altında arıyor.
            var baseDir = UploadStorage.GetAppDataDirectory("WorkstationImages");
            var fn = (isReference ? $"ref_insp{insp.Id}_p{pageIndex}.png" : $"sub_insp{insp.Id}_p{pageIndex}.png");
            return Path.Combine(baseDir, fn);
        }

        private string MapVirtualToPhysical(string virtualPath)
        {
            if (string.IsNullOrEmpty(virtualPath)) return null;
            if (virtualPath.StartsWith("/") || virtualPath.StartsWith("~"))
                return UploadStorage.MapUploadsVirtualPath(
                    virtualPath,
                    vp => Server.MapPath("~" + (vp.StartsWith("/") ? vp : "/" + vp)));
            // Göreceli yol ise olduğu gibi döndür (belki direkt fiziksel)
            if (System.IO.File.Exists(virtualPath))
                return virtualPath;
            return null;
        }

        #endregion
    }
}
