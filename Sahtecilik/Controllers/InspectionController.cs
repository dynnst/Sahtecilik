using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Drawing;
using System.Drawing.Imaging;
using System.IO;
using System.Linq;
using System.Threading.Tasks;
using System.Web;
using System.Web.Mvc;
using Newtonsoft.Json;
using Sahtecilik.Data;
using Sahtecilik.Models;
using Sahtecilik.Services;
using Sahtecilik.ViewModels;
using Sahtecilik.Helpers;
using Sahtecilik.Infrastructure;

namespace Sahtecilik.Controllers
{
    [Authorize]
    public class InspectionController : Controller
    {
        private static readonly object ComparisonCacheLock = new object();
        private readonly IInspectionService _inspectionService;
        private readonly IReferenceDocumentService _referenceDocumentService;
        private readonly AppDbContext _dbContext;

        // Parametre almayan constructor: ASP.NET MVC'nin varsayılan activator'ı için.
        // Tek bir AppDbContext açılır; iki servis aynı context'i paylaşır.
        public InspectionController()
        {
            _dbContext = new AppDbContext();
            _inspectionService = ServiceFactory.CreateInspectionService(_dbContext);
            _referenceDocumentService = ServiceFactory.CreateReferenceDocumentService(_dbContext);
        }

        // DI container kullanıldığında (Ninject vb.) çağrılacak constructor.
        public InspectionController(IInspectionService inspectionService,
            IReferenceDocumentService referenceDocumentService,
            AppDbContext dbContext)
        {
            _dbContext = dbContext ?? new AppDbContext();
            _inspectionService = inspectionService ?? ServiceFactory.CreateInspectionService(_dbContext);
            _referenceDocumentService = referenceDocumentService ?? ServiceFactory.CreateReferenceDocumentService(_dbContext);
        }

        protected override void Dispose(bool disposing)
        {
            if (disposing)
                _dbContext?.Dispose();
            base.Dispose(disposing);
        }

        // Sicil numarası FormsAuth ticket'ından gelir (User.Identity.Name)
        private string CurrentUserSicil => User?.Identity?.Name ?? string.Empty;
        private string CurrentUserName  => CurrentUserSicil;

        // Görüntüleme adı: önce FormsAuth ticket'ından, yoksa Session'dan alınır
        private string CurrentUserFullName =>
            (Session?["UserFullName"] ?? CurrentUserSicil ?? "Sistem").ToString();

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

        private bool CanViewRefDoc(ReferenceDocument doc) =>
            ReferenceDocumentAccessHelper.CanUserViewDocument(doc, User, CurrentUserFullName, CurrentUserSicil, CurrentUserGate);

        private bool CanAccessInspection(InspectionCase inspection)
        {
            if (inspection == null) return false;
            if (User.IsInRole(AppRoles.Admin)) return true;

            // Öncelikle ID (sicil) bazlı kontrol — en güvenilir yöntem
            if (!string.IsNullOrWhiteSpace(inspection.OperatorSicil))
                return string.Equals(inspection.OperatorSicil, CurrentUserSicil,
                    StringComparison.OrdinalIgnoreCase);

            // Sicil bilgisi olmayan eski kayıtlar isim alanı güvenilir kimlik kanıtı
            // olmadığından yalnızca yöneticiler tarafından açılabilir.
            return false;
        }

        private string WorkstationSessionId(int inspectionId) => inspectionId + "_" + (Session?.SessionID ?? "s");

        private static string BuildComparisonCacheKey(int inspectionId, IEnumerable<DocumentRegion> regions, IEnumerable<string> paths)
        {
            var fileStamp = string.Join("|", paths.Select(path =>
                string.IsNullOrWhiteSpace(path) || !System.IO.File.Exists(path)
                    ? "missing"
                    : path + ":" + System.IO.File.GetLastWriteTimeUtc(path).Ticks));
            var regionStamp = string.Join("|", (regions ?? Enumerable.Empty<DocumentRegion>())
                .OrderBy(region => region.Id)
                .Select(region => region.Id + ":" + region.X + ":" + region.Y + ":" + region.Width + ":" + region.Height + ":" + region.RegionType + ":" + region.CustomRegionName));
            var raw = inspectionId + "|" + fileStamp + "|" + regionStamp;
            using (var sha = System.Security.Cryptography.SHA256.Create())
            {
                var hash = sha.ComputeHash(System.Text.Encoding.UTF8.GetBytes(raw));
                return "inspection_compare_" + BitConverter.ToString(hash).Replace("-", "");
            }
        }

        private bool CanAccessWorkstationSession(string sessionId, out InspectionCase inspection)
        {
            inspection = null;
            if (string.IsNullOrWhiteSpace(sessionId)) return false;
            var separator = sessionId.IndexOf('_');
            int inspectionId;
            if (separator <= 0 || !int.TryParse(sessionId.Substring(0, separator), out inspectionId)) return false;
            if (!string.Equals(sessionId, WorkstationSessionId(inspectionId), StringComparison.Ordinal)) return false;
            inspection = _inspectionService.GetById(inspectionId);
            return inspection != null && CanAccessInspection(inspection);
        }

        private void LogForensicEvent(InspectionCase inspection, AuditEventType eventType, string details)
        {
            LogForensicEvent(inspection, eventType.ToString(), details);
        }

        private void LogForensicEvent(InspectionCase inspection, string eventType, string details)
        {
            if (inspection == null) return;
            try
            {
                var refDoc = _referenceDocumentService.GetById(inspection.ReferenceDocumentId);
                var userSicil = !string.IsNullOrWhiteSpace(CurrentUserSicil)
                    ? CurrentUserSicil.Trim()
                    : (!string.IsNullOrWhiteSpace(inspection.OperatorSicil)
                        ? inspection.OperatorSicil.Trim()
                        : "anonymous");
                var sessionId = WorkstationSessionId(inspection.Id);
                var docRef = refDoc == null ? null : (refDoc.DocumentType + " - " + refDoc.Country);
                var safeEventType = string.IsNullOrWhiteSpace(eventType) ? "Unknown" : eventType.Trim();

                using (var auditDb = new AppDbContext())
                {
                    auditDb.ForensicAuditLogs.Add(new ForensicAuditLog
                    {
                        InspectionId = inspection.Id,
                        UserSicil = userSicil.Substring(0, Math.Min(200, userSicil.Length)),
                        SessionId = sessionId.Substring(0, Math.Min(200, sessionId.Length)),
                        EventType = safeEventType.Substring(0, Math.Min(50, safeEventType.Length)),
                        DocumentRef = string.IsNullOrWhiteSpace(docRef) ? null : docRef.Substring(0, Math.Min(250, docRef.Length)),
                        Details = string.IsNullOrWhiteSpace(details) ? null : details.Substring(0, Math.Min(1000, details.Length)),
                        OccurredAtUtc = DateTime.UtcNow
                    });
                    auditDb.SaveChanges();
                }
            }
            catch (Exception ex)
            {
                Trace.TraceError("Adli denetim kaydı yazılamadı: " + ex);
                Debug.WriteLine("Adli denetim kaydı yazılamadı: " + ex.Message);
            }
        }

        private void RestoreAdvancedAnnotations(string sessionId, InspectionCase inspection)
        {
            if (LayerSyncManager.Instance.GetAnnotations(sessionId).Any()) return;
            var snapshot = _dbContext.ForensicAnnotationSnapshots
                .Where(x => x.InspectionId == inspection.Id && x.UserSicil == CurrentUserSicil && x.SessionId == sessionId)
                .OrderByDescending(x => x.UpdatedAtUtc)
                .FirstOrDefault();
            if (snapshot == null || string.IsNullOrWhiteSpace(snapshot.PayloadJson)) return;
            try
            {
                var annotations = JsonConvert.DeserializeObject<List<AdvancedAnnotation>>(snapshot.PayloadJson)
                    ?? new List<AdvancedAnnotation>();
                LayerSyncManager.Instance.ReplaceAnnotations(sessionId, annotations);
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine("İşaretlemeler geri yüklenemedi: " + ex.Message);
            }
        }

        private void PersistAdvancedAnnotations(string sessionId, InspectionCase inspection)
        {
            var row = _dbContext.ForensicAnnotationSnapshots.FirstOrDefault(x =>
                x.InspectionId == inspection.Id && x.UserSicil == CurrentUserSicil && x.SessionId == sessionId);
            var json = JsonConvert.SerializeObject(LayerSyncManager.Instance.GetAnnotations(sessionId));
            if (row == null)
            {
                row = new ForensicAnnotationSnapshot
                {
                    InspectionId = inspection.Id,
                    UserSicil = CurrentUserSicil,
                    SessionId = sessionId
                };
                _dbContext.ForensicAnnotationSnapshots.Add(row);
            }
            row.PayloadJson = json;
            row.UpdatedAtUtc = DateTime.UtcNow;
            _dbContext.SaveChanges();
        }

        // GET: Inspection or Inspection/Index (Tek Ekran Konsolide Triage & Teşhis Merkezi)
        public ActionResult Index(int? id = null, int? referenceDocumentId = null)
        {
            var availableDocs = (_referenceDocumentService.GetAll() ?? new List<ReferenceDocument>()).Where(CanViewRefDoc).ToList();
            var recentCases = _inspectionService.GetHistory()?.Where(CanAccessInspection).Take(20).ToList() ?? new List<InspectionCase>();

            InspectionCase activeCase = null;
            ReferenceDocument activeRef = null;

            if (id.HasValue && id.Value > 0)
            {
                activeCase = _inspectionService.GetById(id.Value);
                if (activeCase != null && CanAccessInspection(activeCase))
                {
                    activeRef = _referenceDocumentService.GetByIdWithRegions(activeCase.ReferenceDocumentId);
                    if (activeRef != null && !CanViewRefDoc(activeRef))
                        activeRef = null;
                }
            }
            else if (referenceDocumentId.HasValue && referenceDocumentId.Value > 0)
            {
                activeRef = _referenceDocumentService.GetByIdWithRegions(referenceDocumentId.Value);
                if (activeRef != null && !CanViewRefDoc(activeRef))
                    activeRef = null;
                activeCase = null;
            }
            else if (recentCases.Any())
            {
                activeCase = recentCases.First();
                if (activeCase != null)
                {
                    activeRef = _referenceDocumentService.GetByIdWithRegions(activeCase.ReferenceDocumentId);
                    if (activeRef != null && !CanViewRefDoc(activeRef))
                        activeRef = null;
                }
            }

            ViewBag.AvailableDocuments = availableDocs;
            ViewBag.RecentInspections = recentCases;
            ViewBag.ActiveInspection = activeCase;
            ViewBag.ActiveReference = activeRef;

            return View();
        }

        // POST: Inspection/RunUnifiedAnalysis
        [HttpPost]
        [ValidateInput(false)]
        public JsonResult RunUnifiedAnalysis(int? inspectionId, HttpPostedFileBase visImage, HttpPostedFileBase uvImage, HttpPostedFileBase irImage, int? referenceDocumentId, string manualMrz = null, string visBase64 = null, string uvBase64 = null, string irBase64 = null, string photoBase64 = null, string operatorName = null, string operatorSicil = null, HttpPostedFileBase watermarkImage = null, HttpPostedFileBase microImage = null, string watermarkBase64 = null, string microBase64 = null)
        {
            try
            {
                InspectionCase inspection = null;

                // 1. Yeni belge yüklendiyse yeni inceleme kaydı oluştur
                bool hasVisUpload = visImage != null && visImage.ContentLength > 0;
                bool hasVisBase64 = !string.IsNullOrWhiteSpace(visBase64);

                if (hasVisUpload || hasVisBase64)
                {
                    string subVisPath = hasVisUpload ? SaveUploadedFile(visImage, "vis") : SaveBase64Image(visBase64, "vis");
                    string subUvPath = (uvImage != null && uvImage.ContentLength > 0) ? SaveUploadedFile(uvImage, "uv") : (!string.IsNullOrWhiteSpace(uvBase64) ? SaveBase64Image(uvBase64, "uv") : null);
                    string subIrPath = (irImage != null && irImage.ContentLength > 0) ? SaveUploadedFile(irImage, "ir") : (!string.IsNullOrWhiteSpace(irBase64) ? SaveBase64Image(irBase64, "ir") : null);
                    string subWmPath = (watermarkImage != null && watermarkImage.ContentLength > 0) ? SaveUploadedFile(watermarkImage, "wm") : (!string.IsNullOrWhiteSpace(watermarkBase64) ? SaveBase64Image(watermarkBase64, "wm") : null);
                    string subMcPath = (microImage != null && microImage.ContentLength > 0) ? SaveUploadedFile(microImage, "micro") : (!string.IsNullOrWhiteSpace(microBase64) ? SaveBase64Image(microBase64, "micro") : null);

                    int refId = referenceDocumentId.GetValueOrDefault(0);

                    // Referans seçilmediyse veya 0 ise MRZ'den otomatik referans bulmaya çalış
                    if (refId <= 0)
                    {
                        string physVis = MapVirtualToPhysical(subVisPath);
                        if (!string.IsNullOrEmpty(physVis) && System.IO.File.Exists(physVis))
                        {
                            try
                            {
                                var autoScan = DocumentMrzScannerService.ScanAndMatch(physVis, _dbContext);
                                if (autoScan != null && autoScan.MatchedReferenceDocumentId.HasValue)
                                {
                                    refId = autoScan.MatchedReferenceDocumentId.Value;
                                }
                            }
                            catch { }
                        }

                        // Referans eşleşmediyse kesinlikle rastgele bir referans belge atanmaz!
                        if (refId <= 0)
                        {
                            refId = 0;
                            // Eşleşme yoksa refId 0 kalır
                        }
                    }

                    if (refId <= 0)
                    {
                        return Json(new { success = false, noReference = true, message = "Bu belge için sisteme kayıtlı bir referans numune bulunamadı veya seçilmedi. Karşılaştırma ve sahtecilik teşhisi ancak ilgili ülkeye ait orijinal referans numune ile yapılabilir. Lütfen bir referans numune seçiniz veya 'Bu Taramayı Referans Olarak Kaydet' butonu ile sisteme ekleyiniz." });
                    }

                    var selectedReference = _referenceDocumentService.GetById(refId);
                    if (selectedReference == null || !CanViewRefDoc(selectedReference))
                        return new JsonResult { Data = new { success = false, message = "Seçilen referans belgeye erişim yetkiniz bulunmuyor." }, JsonRequestBehavior = JsonRequestBehavior.DenyGet };

                    inspection = new InspectionCase
                    {
                        ReferenceDocumentId = refId,
                        ImageSource = hasVisBase64 ? "optical_reader" : "unified_hub",
                        OperatorName = CurrentUserFullName,
                        OperatorSicil = CurrentUserSicil,
                        InspectedAt = DateTime.Now,
                        SubmittedImagePath = subVisPath,
                        SubmittedUvImagePath = subUvPath,
                        SubmittedIrImagePath = subIrPath,
                        SubmittedWatermarkImagePath = subWmPath,
                        SubmittedMicroPrintImagePath = subMcPath
                    };

                    _inspectionService.Create(inspection);
                    SaveAdditionalInspectionImages(inspection.Id);
                }
                else if (inspectionId.HasValue && inspectionId.Value > 0)
                {
                    inspection = _inspectionService.GetById(inspectionId.Value);
                    if (inspection == null)
                        return Json(new { success = false, message = $"#{inspectionId.Value} numaralı inceleme dosyası bulunamadı." });

                    if (!CanAccessInspection(inspection))
                        return Json(new { success = false, message = "Bu inceleme dosyasına erişim yetkiniz bulunmuyor." });
                }
                else
                {
                    return Json(new { success = false, message = "Lütfen incelenecek bir belge görseli yükleyin veya mevcut bir inceleme seçin." });
                }

                // 2. Referans belgeyi çek
                var refDoc = _referenceDocumentService.GetByIdWithRegions(inspection.ReferenceDocumentId);
                if (refDoc == null || !CanViewRefDoc(refDoc) || !CanAccessInspection(inspection))
                {
                    return Json(new { success = false, noReference = true, message = $"İncelemeye ait referans belge (ID: {inspection.ReferenceDocumentId}) bulunamadı. Lütfen geçerli bir referans belge seçiniz." });
                }

                inspection.AdditionalImages = _dbContext.InspectionCaseImages
                    .Where(x => x.InspectionCaseId == inspection.Id)
                    .ToList();

                string physSubVis = MapVirtualToPhysical(inspection.SubmittedImagePath);
                string physSubUv = MapVirtualToPhysical(inspection.SubmittedUvImagePath);
                string physSubIr = MapVirtualToPhysical(inspection.SubmittedIrImagePath);
                string physSubWm = MapVirtualToPhysical(inspection.SubmittedWatermarkImagePath);
                string physSubMc = MapVirtualToPhysical(inspection.SubmittedMicroPrintImagePath);

                string physRefVis = MapVirtualToPhysical(refDoc.VisibleImagePath);
                string physRefUv = MapVirtualToPhysical(refDoc.UvImagePath);
                string physRefIr = MapVirtualToPhysical(refDoc.IrImagePath);
                string physRefWm = MapVirtualToPhysical(refDoc.WatermarkImagePath);
                string physRefMc = MapVirtualToPhysical(refDoc.MicroPrintImagePath);

                var additionalLayerResults = new List<object>();
                foreach (var referenceLayer in (refDoc.AdditionalImages ?? new List<ReferenceDocumentImage>()))
                {
                    var submittedLayer = (inspection.AdditionalImages ?? new List<InspectionCaseImage>())
                        .FirstOrDefault(x => string.Equals(x.LayerKey, referenceLayer.ChannelType.ToString(), StringComparison.OrdinalIgnoreCase)
                            || string.Equals(x.LayerName, referenceLayer.Title, StringComparison.OrdinalIgnoreCase));
                    var refLayerPath = MapVirtualToPhysical(referenceLayer.ImagePath);
                    var subLayerPath = submittedLayer == null ? null : MapVirtualToPhysical(submittedLayer.ImagePath);
                    if (string.IsNullOrWhiteSpace(subLayerPath) || !System.IO.File.Exists(subLayerPath))
                    {
                        additionalLayerResults.Add(new { key = referenceLayer.ChannelType.ToString(), title = referenceLayer.Title, status = "Eksik", score = (double?)null, message = "İncelenen belgede bu katmanın karşılığı yüklenmedi." });
                        continue;
                    }

                    try
                    {
                        var techniques = ForensicAnalysisEngine.AnalyzePair(refLayerPath, subLayerPath, ImageChannel.Visible);
                        var score = techniques == null || !techniques.Any() ? (double?)null : Math.Round(techniques.Average(x => x.ScorePercent), 1);
                        additionalLayerResults.Add(new { key = referenceLayer.ChannelType.ToString(), title = referenceLayer.Title, status = score.HasValue ? "Analiz edildi" : "Analiz edilemedi", score = score, message = score.HasValue ? "Özel katman karşılaştırması tamamlandı." : "Yeterli analiz çıktısı üretilemedi." });
                    }
                    catch
                    {
                        additionalLayerResults.Add(new { key = referenceLayer.ChannelType.ToString(), title = referenceLayer.Title, status = "Analiz edilemedi", score = (double?)null, message = "Özel katman karşılaştırması sırasında hata oluştu." });
                    }
                }

                // ==========================================
                // BOYUT 1: MRZ ve Optik Karakter Doğrulama
                // ==========================================
                MrzExtractionResult mrz = null;
                if (!string.IsNullOrWhiteSpace(manualMrz))
                {
                    mrz = DocumentMrzScannerService.ParseDirectMrz(manualMrz, _dbContext);
                }
                else if (!string.IsNullOrEmpty(physSubVis) && System.IO.File.Exists(physSubVis))
                {
                    try
                    {
                        mrz = DocumentMrzScannerService.ScanAndMatch(physSubVis, _dbContext);
                    }
                    catch (Exception ex)
                    {
                        System.Diagnostics.Debug.WriteLine("MRZ Scan Error: " + ex.Message);
                    }
                }

                DocumentTextValidationResult checkDigitResult = null;
                if (mrz != null && !string.IsNullOrWhiteSpace(mrz.RawMrzText))
                {
                    try
                    {
                        var checkSvc = new DocumentCheckDigitService();
                        checkDigitResult = checkSvc.Validate("mrz", mrz.RawMrzText);
                    }
                    catch { }
                }

                double mrzScore = 0;
                string mrzStatusLabel = "MRZ Algılanamadı";
                string mrzBadgeClass = "secondary";

                if (checkDigitResult != null)
                {
                    mrzScore = checkDigitResult.ScorePercent;
                    mrzStatusLabel = checkDigitResult.StatusLabel;
                    mrzBadgeClass = checkDigitResult.BadgeClass;
                    if (mrz != null && checkDigitResult.IsValid)
                    {
                        mrz.DocumentNumberCheckValid = true;
                        mrz.BirthDateCheckValid = true;
                        mrz.ExpiryDateCheckValid = true;
                        mrz.CompositeCheckValid = true;
                    }
                }
                else if (mrz != null && mrz.Lines.Any())
                {
                    mrzScore = mrz.AllChecksPassed ? 100 : 60;
                    mrzStatusLabel = mrz.AllChecksPassed ? "Kontrol Haneleri Geçerli" : "Şüpheli Kontrol Hanesi";
                    mrzBadgeClass = mrz.AllChecksPassed ? "success" : "warning";
                }

                // ==========================================
                // BOYUT 2: Çoklu Spektral Karşılaştırma (VIS, UV, IR)
                // ==========================================
                ComprehensiveForensicReport forensicReport = null;
                double spectralScore = 0;
                string spectralStatus = "Analiz Edilemedi";
                string spectralBadge = "secondary";
                double visScore = 0, uvScore = 0, irScore = 0;

                try
                {
                    var forensicSvc = new ForensicAnalysisService();
                    forensicReport = forensicSvc.BuildFullReport(
                        physRefVis, physRefUv, physRefIr,
                        physSubVis, physSubUv, physSubIr,
                        refDoc.Regions,
                        physRefWm, physSubWm, physRefMc, physSubMc);

                    if (forensicReport != null)
                    {
                        spectralScore = Math.Round(forensicReport.CombinedOverallScore, 1);
                        var visBundle = forensicReport.ForensicByChannel?.FirstOrDefault(c => c.Channel == ImageChannel.Visible);
                        var uvBundle = forensicReport.ForensicByChannel?.FirstOrDefault(c => c.Channel == ImageChannel.UV);
                        var irBundle = forensicReport.ForensicByChannel?.FirstOrDefault(c => c.Channel == ImageChannel.IR);

                        visScore = visBundle != null && visBundle.Techniques.Any() ? Math.Round(visBundle.Techniques.Average(t => t.ScorePercent), 1) : spectralScore;
                        uvScore = uvBundle != null && uvBundle.Techniques.Any() ? Math.Round(uvBundle.Techniques.Average(t => t.ScorePercent), 1) : 0;
                        irScore = irBundle != null && irBundle.Techniques.Any() ? Math.Round(irBundle.Techniques.Average(t => t.ScorePercent), 1) : 0;

                        if (spectralScore >= 80) { spectralStatus = "Spektral Uyum Yüksek"; spectralBadge = "success"; }
                        else if (spectralScore >= 55) { spectralStatus = "Kısmi Spektral Uyum"; spectralBadge = "warning"; }
                        else { spectralStatus = "Spektral Sapma / Risk"; spectralBadge = "danger"; }
                    }
                }
                catch (Exception ex)
                {
                    System.Diagnostics.Debug.WriteLine("Forensic report error: " + ex.Message);
                }

                // ==========================================
                // BOYUT 3: Kritik Güvenlik Unsurları Analizi
                // ==========================================
                var termSvc = new DocumentSecurityTermAnalysisService();
                var candidateTerms = new[] { "guilloche", "hologram", "ovi", "microprint", "watermark" };
                var testedTerms = new List<object>();
                double termTotal = 0;
                int termCount = 0;

                foreach (var tid in candidateTerms)
                {
                    try
                    {
                        var tRes = termSvc.Analyze(new DocumentSecurityTermAnalysisRequest
                        {
                            TermId = tid,
                            RefVis = physRefVis, SubVis = physSubVis,
                            RefUv = physRefUv, SubUv = physSubUv,
                            RefIr = physRefIr, SubIr = physSubIr,
                            RefWatermark = physRefWm, SubWatermark = physSubWm,
                            RefMicro = physRefMc, SubMicro = physSubMc
                        });

                        if (tRes != null && tRes.Success && tRes.Available)
                        {
                            testedTerms.Add(new
                            {
                                id = tid,
                                name = tRes.Term != null ? tRes.Term.TitleTr : tid,
                                score = Math.Round(tRes.ScorePercent, 1),
                                statusLabel = tRes.StatusLabel,
                                badge = tRes.BadgeClass,
                                layer = tRes.Layer
                            });
                            termTotal += tRes.ScorePercent;
                            termCount++;
                        }
                    }
                    catch { }
                }

                // Güvenlik terimi ölçümü yoksa spektral skoru ikinci kez kullanma.
                double securityTermsScore = termCount > 0 ? Math.Round(termTotal / termCount, 1) : 0;
                string securityStatus = termCount == 0 ? "Bu incelemede ölçülebilir güvenlik unsuru sonucu yok"
                    : securityTermsScore >= 80 ? "Güvenlik unsuru ölçümleri referansla uyumlu"
                    : (securityTermsScore >= 55 ? "İnceleme önerilir" : "Güvenlik unsurlarında sapma");
                string securityBadge = termCount == 0 ? "secondary"
                    : securityTermsScore >= 80 ? "success" : (securityTermsScore >= 55 ? "warning" : "danger");

                // ==========================================
                // BOYUT 4 & 5: Konsolide Karar ve Bulgular
                // Eksik ölçümler 0 kabul edilmez; yalnızca mevcut bileşenler
                // ağırlıkları normalize edilerek birleştirilir.
                // ==========================================
                double weightedScore = 0;
                double availableWeight = 0;
                if (mrzScore > 0) { weightedScore += mrzScore * 0.35; availableWeight += 0.35; }
                if (forensicReport != null && spectralScore > 0) { weightedScore += spectralScore * 0.35; availableWeight += 0.35; }
                if (termCount > 0) { weightedScore += securityTermsScore * 0.30; availableWeight += 0.30; }
                double compositeScore = availableWeight > 0
                    ? Math.Round(weightedScore / availableWeight, 1)
                    : 0;

                bool hasIndependentEvidence = mrz != null && mrz.Lines.Any() && mrz.AllChecksPassed
                    && forensicReport != null && spectralScore > 0 && termCount >= 2;

                string overallDecision = "TAM DOĞRULAMA YAPILAMADI — MANUEL İNCELEME GEREKLİ";
                string overallBadge = "warning";
                string riskLevel = "DOĞRULAMA İÇİN YETERSİZ BULGU";

                bool mrzFailed = (mrz != null && mrz.Lines.Count >= 2 && !mrz.AllChecksPassed && (checkDigitResult == null || !checkDigitResult.IsValid));
                if (mrzFailed || (hasIndependentEvidence && compositeScore < 55))
                {
                    overallDecision = "YÜKSEK SAHTECİLİK RİSKİ — FİZİKSEL İNCELEME GEREKLİ";
                    overallBadge = "danger";
                    riskLevel = "YÜKSEK RİSK";
                }
                else if (hasIndependentEvidence && compositeScore >= 80)
                {
                    overallDecision = "ÖN DEĞERLENDİRME: REFERANSLA UYUMLU — FİZİKSEL KONTROL GEREKLİ";
                    overallBadge = "success";
                    riskLevel = "DÜŞÜK GÖRÜNEN RİSK — KESİN DOĞRULAMA DEĞİL";
                }
                else if (hasIndependentEvidence)
                {
                    overallDecision = "ŞÜPHELİ / MANUEL İNCELEME";
                    overallBadge = "warning";
                    riskLevel = "ORTA RİSK";
                }

                var keyFindings = new List<string>();
                if (mrz != null && mrz.Lines.Any())
                {
                    if (mrz.AllChecksPassed)
                        keyFindings.Add("✓ ICAO 9303 MRZ kontrol haneleri tam uyumlu (Doğum T., Belge No, SKT onaylandı).");
                    else
                        keyFindings.Add("⚠ MRZ kontrol hanelerinde uyumsuzluk saptandı! Manuel veri doğrulaması yapınız.");
                }
                else
                {
                    keyFindings.Add("ℹ MRZ bandı okunamadı; görsel ve spektral katmanlar üzerinden teşhis yapıldı.");
                }

                if (spectralScore >= 80)
                    keyFindings.Add($"✓ Spektral katman benzerliği yüksek (%{spectralScore}). Baskı ve zemin referansla tutarlı.");
                else if (spectralScore >= 55)
                    keyFindings.Add($"⚠ Spektral katmanlarda (%{spectralScore}) kısmi renk veya parlaklık farklılığı tespit edildi.");
                else
                    keyFindings.Add($"✗ Ciddi spektral sapma (%{spectralScore})! Belge zemini veya mürekkep orijinalden farklı.");

                if (testedTerms.Any())
                {
                    keyFindings.Add($"✓ {testedTerms.Count} temel güvenlik unsuru (Giyoş, OVI, Hologram vb.) tarandı. Ortalama uyum: %{securityTermsScore}.");
                }

                LogForensicEvent(inspection, AuditEventType.PageAnalyzed,
                    $"Birleşik triage analizi tamamlandı (Spektral: %{spectralScore}).");

                return Json(new
                {
                    success = true,
                    inspectionId = inspection.Id,
                    operatorName = inspection.OperatorName,
                    inspectedAt = inspection.InspectedAt.ToString("dd.MM.yyyy HH:mm"),
                    reference = new
                    {
                        id = refDoc.Id,
                        title = $"{refDoc.DocumentType} – {refDoc.Country}",
                        documentType = refDoc.DocumentType,
                        country = refDoc.Country,
                        description = refDoc.Description,
                        visUrl = !string.IsNullOrEmpty(refDoc.VisibleImagePath) ? Url.Action("Image", "ReferenceDocument", new { id = refDoc.Id, layer = "vis", ssoToken = Request.QueryString["ssoToken"] }) : null,
                        uvUrl = !string.IsNullOrEmpty(refDoc.UvImagePath) ? Url.Action("Image", "ReferenceDocument", new { id = refDoc.Id, layer = "uv", ssoToken = Request.QueryString["ssoToken"] }) : null,
                        irUrl = !string.IsNullOrEmpty(refDoc.IrImagePath) ? Url.Action("Image", "ReferenceDocument", new { id = refDoc.Id, layer = "ir", ssoToken = Request.QueryString["ssoToken"] }) : null,
                        watermarkUrl = !string.IsNullOrEmpty(refDoc.WatermarkImagePath) ? Url.Action("Image", "ReferenceDocument", new { id = refDoc.Id, layer = "watermark", ssoToken = Request.QueryString["ssoToken"] }) : null,
                        microUrl = !string.IsNullOrEmpty(refDoc.MicroPrintImagePath) ? Url.Action("Image", "ReferenceDocument", new { id = refDoc.Id, layer = "micro", ssoToken = Request.QueryString["ssoToken"] }) : null
                        ,additionalLayers = refDoc.AdditionalImages == null ? new object[0] : refDoc.AdditionalImages.Select(x => new { key = x.ChannelType.ToString(), title = x.Title, url = Url.Action("Image", "ReferenceDocument", new { id = refDoc.Id, layer = "extra_" + x.Id, ssoToken = Request.QueryString["ssoToken"] }) }).ToArray()
                    },
                    submitted = new
                    {
                        visUrl = !string.IsNullOrEmpty(inspection.SubmittedImagePath) ? Url.Action("Image", "Inspection", new { inspectionId = inspection.Id, path = inspection.SubmittedImagePath, ssoToken = Request.QueryString["ssoToken"] }) : null,
                        uvUrl = !string.IsNullOrEmpty(inspection.SubmittedUvImagePath) ? Url.Action("Image", "Inspection", new { inspectionId = inspection.Id, path = inspection.SubmittedUvImagePath, ssoToken = Request.QueryString["ssoToken"] }) : null,
                        irUrl = !string.IsNullOrEmpty(inspection.SubmittedIrImagePath) ? Url.Action("Image", "Inspection", new { inspectionId = inspection.Id, path = inspection.SubmittedIrImagePath, ssoToken = Request.QueryString["ssoToken"] }) : null,
                        watermarkUrl = !string.IsNullOrEmpty(inspection.SubmittedWatermarkImagePath) ? Url.Action("Image", "Inspection", new { inspectionId = inspection.Id, path = inspection.SubmittedWatermarkImagePath, ssoToken = Request.QueryString["ssoToken"] }) : null,
                        microUrl = !string.IsNullOrEmpty(inspection.SubmittedMicroPrintImagePath) ? Url.Action("Image", "Inspection", new { inspectionId = inspection.Id, path = inspection.SubmittedMicroPrintImagePath, ssoToken = Request.QueryString["ssoToken"] }) : null
                        ,additionalLayers = inspection.AdditionalImages == null ? new object[0] : inspection.AdditionalImages.Select(x => new { key = x.LayerKey, title = x.LayerName, url = Url.Action("Image", "Inspection", new { inspectionId = inspection.Id, path = x.ImagePath, ssoToken = Request.QueryString["ssoToken"] }) }).ToArray()
                    },
                    verdict = new
                    {
                        title = overallDecision,
                        score = compositeScore,
                        badge = overallBadge,
                        riskLevel = riskLevel,
                        findings = keyFindings
                    },
                    mrz = new
                    {
                        available = mrz != null && mrz.Lines.Any(),
                        documentType = mrz?.DocumentType,
                        country = mrz?.IssuingCountry,
                        documentNumber = mrz?.DocumentNumber,
                        birthDate = mrz?.BirthDate,
                        expiryDate = mrz?.ExpiryDate,
                        nationality = mrz?.Nationality,
                        allChecksPassed = mrz?.AllChecksPassed ?? false,
                        rawMrz = mrz?.RawMrzText,
                        score = mrzScore,
                        status = mrzStatusLabel,
                        badge = mrzBadgeClass
                    },
                    spectral = new
                    {
                        score = spectralScore,
                        visScore = visScore,
                        uvScore = uvScore,
                        irScore = irScore,
                        status = spectralStatus,
                        badge = spectralBadge
                    },
                    securityTerms = new
                    {
                        score = securityTermsScore,
                        status = securityStatus,
                        badge = securityBadge,
                        terms = testedTerms
                    },
                    additionalLayerAnalysis = additionalLayerResults,
                    links = new
                    {
                        textValidation = Url.Action("DocumentTextValidation", "Inspection", new { id = inspection.Id }),
                        compare = Url.Action("Compare", "Inspection", new { id = inspection.Id }),
                        securityTerms = Url.Action("SecurityTermAnalysis", "Inspection", new { id = inspection.Id }),
                        workstation = Url.Action("ForensicWorkstation", "Inspection", new { id = inspection.Id }),
                        officialReport = Url.Action("OfficialReport", "Inspection", new { id = inspection.Id })
                    }
                });
            }
            catch (Exception ex)
            {
                return Json(new { success = false, message = "Analiz yürütülürken hata oluştu: " + ex.Message });
            }
        }

        // GET: Inspection/Create -> Tüm işlemler modern Adli Teşhis Masası (Index) ekranına yönlendirilir
        public ActionResult Create(int? referenceDocumentId = null)
        {
            return RedirectToAction("Index", new { referenceDocumentId = referenceDocumentId });
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Create(InspectionCreateViewModel vm)
        {
            vm = vm ?? new InspectionCreateViewModel();
            vm.AvailableDocuments = (_referenceDocumentService.GetAll() ?? new List<ReferenceDocument>()).Where(CanViewRefDoc).ToList();

            if (vm.AvailableDocuments == null || !vm.AvailableDocuments.Any())
            {
                TempData["ErrorMessage"] = "İnceleme başlatabilmek için önce en az bir referans belge eklenmelidir.";
                return RedirectToAction("Index");
            }

            if (vm.ReferenceDocumentId <= 0)
            {
                TempData["ErrorMessage"] = "Lütfen bir referans belge seçin.";
                return RedirectToAction("Index");
            }

            bool hasVisUpload = vm.SubmittedImage != null && vm.SubmittedImage.ContentLength > 0;
            bool hasVisBase64 = !string.IsNullOrWhiteSpace(vm.SubmittedImageBase64);
            bool hasUvBase64 = !string.IsNullOrWhiteSpace(vm.SubmittedUvImageBase64);
            bool hasIrBase64 = !string.IsNullOrWhiteSpace(vm.SubmittedIrImageBase64);

            if (!hasVisUpload && !hasVisBase64)
            {
                TempData["ErrorMessage"] = "Görünür (VIS) görseli zorunludur.";
                return RedirectToAction("Index", new { referenceDocumentId = vm.ReferenceDocumentId });
            }

            var refDocForValidation = _referenceDocumentService.GetById(vm.ReferenceDocumentId);
            if (refDocForValidation == null || !CanViewRefDoc(refDocForValidation))
            {
                TempData["ErrorMessage"] = "Referans belge bulunamadı veya bu belgeye erişim yetkiniz yok.";
                return RedirectToAction("Index");
            }

            var geometry = DocumentPairGeometryValidator.ValidateUploads(
                refDocForValidation,
                MapVirtualToPhysical,
                vm.SubmittedImage,
                vm.SubmittedUvImage,
                vm.SubmittedIrImage,
                vm.SubmittedWatermarkImage,
                vm.SubmittedMicroPrintImage,
                hasVisBase64,
                hasUvBase64,
                hasIrBase64);

            if (!geometry.IsValid)
            {
                TempData["ErrorMessage"] = string.Join(" ", geometry.Errors);
                return RedirectToAction("Index", new { referenceDocumentId = vm.ReferenceDocumentId });
            }

            var currentUser = CurrentUserFullName;

            var inspection = new InspectionCase
            {
                ReferenceDocumentId = vm.ReferenceDocumentId,
                ImageSource = hasVisBase64 ? "optical_reader" : (vm.ImageSource ?? "upload"),
                OperatorName  = currentUser,
                OperatorSicil = CurrentUserSicil,   // ID tabanlı yetki denetimi için
                InspectedAt = DateTime.Now,
                SubmittedImagePath = hasVisUpload ? SaveUploadedFile(vm.SubmittedImage, "vis") : SaveBase64Image(vm.SubmittedImageBase64, "vis"),
                SubmittedUvImagePath = (vm.SubmittedUvImage != null && vm.SubmittedUvImage.ContentLength > 0) ? SaveUploadedFile(vm.SubmittedUvImage, "uv") : SaveBase64Image(vm.SubmittedUvImageBase64, "uv"),
                SubmittedIrImagePath = (vm.SubmittedIrImage != null && vm.SubmittedIrImage.ContentLength > 0) ? SaveUploadedFile(vm.SubmittedIrImage, "ir") : SaveBase64Image(vm.SubmittedIrImageBase64, "ir"),
                SubmittedWatermarkImagePath = (vm.SubmittedWatermarkImage != null && vm.SubmittedWatermarkImage.ContentLength > 0)
                    ? SaveUploadedFile(vm.SubmittedWatermarkImage, "watermark")
                    : (!string.IsNullOrWhiteSpace(vm.SubmittedWatermarkImageBase64) ? SaveBase64Image(vm.SubmittedWatermarkImageBase64, "watermark") : SaveBase64Image(ForensicFeatureExtractor.ExtractWatermarkBase64(vm.SubmittedImageBase64, vm.SubmittedIrImageBase64), "watermark")),
                SubmittedMicroPrintImagePath = (vm.SubmittedMicroPrintImage != null && vm.SubmittedMicroPrintImage.ContentLength > 0)
                    ? SaveUploadedFile(vm.SubmittedMicroPrintImage, "micro")
                    : (!string.IsNullOrWhiteSpace(vm.SubmittedMicroPrintImageBase64) ? SaveBase64Image(vm.SubmittedMicroPrintImageBase64, "micro") : SaveBase64Image(ForensicFeatureExtractor.ExtractMicroprintBase64(vm.SubmittedImageBase64), "micro"))
            };

            _inspectionService.Create(inspection);
            SaveAdditionalInspectionImages(inspection.Id);
            LogForensicEvent(inspection, "InspectionCreated",
                $"Yeni inceleme oluşturuldu (Kaynak: {inspection.ImageSource}).");
            TempData["SuccessMessage"] = "Yeni inceleme oluşturuldu.";
            return RedirectToAction("Compare", new { id = inspection.Id });
        }

        private void SaveAdditionalInspectionImages(int inspectionId)
        {
            if (Request?.Files == null || Request.Files.Count == 0) return;

            var layerNames = Request.Form.GetValues("AdditionalImageLayers") ?? new string[0];
            var additionalIndex = 0;
            for (var i = 0; i < Request.Files.Count; i++)
            {
                var file = Request.Files[i];
                if (file == null || file.ContentLength <= 0) continue;
                if (!string.Equals(Request.Files.AllKeys[i], "AdditionalImages", StringComparison.OrdinalIgnoreCase)) continue;

                var layerName = layerNames.Length == 1
                    ? (layerNames[0] ?? "").Trim()
                    : (additionalIndex < layerNames.Length ? (layerNames[additionalIndex] ?? "").Trim() : "");
                additionalIndex++;
                if (string.IsNullOrWhiteSpace(layerName)) continue;

                try
                {
                    var path = SaveUploadedFile(file, "additional");
                    var physical = MapVirtualToPhysical(path);
                    var width = 0;
                    var height = 0;
                    using (var image = ProtectedReferenceImageService.LoadBitmapSafe(physical))
                    {
                        if (image != null) { width = image.Width; height = image.Height; }
                    }

                    _dbContext.InspectionCaseImages.Add(new InspectionCaseImage
                    {
                        InspectionCaseId = inspectionId,
                        LayerKey = NormalizeLayerKey(layerName),
                        LayerName = layerName.Length > 150 ? layerName.Substring(0, 150) : layerName,
                        ImagePath = path,
                        Width = width,
                        Height = height,
                        CreatedAt = DateTime.Now
                    });
                }
                catch { }
            }
            _dbContext.SaveChanges();
        }

        private static string NormalizeLayerKey(string value)
        {
            var chars = (value ?? "other").ToLowerInvariant()
                .Select(c => char.IsLetterOrDigit(c) ? c : '_').ToArray();
            var result = new string(chars).Trim('_');
            return string.IsNullOrWhiteSpace(result) ? "other" : result.Substring(0, Math.Min(100, result.Length));
        }

        // GET: Inspection/ForensicWorkstation/{id}
        public ActionResult ForensicWorkstation(int? id, int? referenceDocumentId)
        {
            // Details sayfasından referenceDocumentId ile gelinirse
            // o referans belgeye ait en son incelemeyi bul
            if (!id.HasValue || id.Value <= 0)
            {
                if (referenceDocumentId.HasValue && referenceDocumentId.Value > 0)
                {
                    var byRef = _inspectionService.GetHistory()
                        ?.Where(CanAccessInspection)
                        .Where(i => i.ReferenceDocumentId == referenceDocumentId.Value)
                        .OrderByDescending(i => i.InspectedAt)
                        .FirstOrDefault();
                    if (byRef != null)
                        return RedirectToAction("ForensicWorkstation", new { id = byRef.Id });

                    // Bu referans belge için henüz inceleme yok
                    TempData["ErrorMessage"] = $"Bu referans belge için kayıtlı bir inceleme dosyası bulunamadı. Lütfen önce 'Bu Belgeyle İnceleme Başlat' butonuyla yeni bir inceleme oluşturunuz.";
                    return RedirectToAction("Details", "ReferenceDocument", new { id = referenceDocumentId.Value });
                }

                var latest = _inspectionService.GetHistory()?.FirstOrDefault(CanAccessInspection);
                if (latest != null)
                {
                    return RedirectToAction("ForensicWorkstation", new { id = latest.Id });
                }
                TempData["ErrorMessage"] = "Adli çalışma istasyonunda incelenecek kayıtlı bir dosya bulunamadı. Lütfen önce yeni bir inceleme başlatınız.";
                return RedirectToAction("Index");
            }

            if (User == null || !User.Identity.IsAuthenticated)
            {
                Response.StatusCode = 401;
                return View("~/Views/Shared/Unauthorized.cshtml");
            }

            var inspection = _inspectionService.GetById(id.Value);
            if (inspection == null)
            {
                TempData["ErrorMessage"] = $"#{id.Value} numaralı inceleme dosyası bulunamadı.";
                var fallback = _inspectionService.GetHistory()?.FirstOrDefault(CanAccessInspection);
                if (fallback != null)
                    return RedirectToAction("ForensicWorkstation", new { id = fallback.Id });
                return RedirectToAction("History");
            }

            if (!CanAccessInspection(inspection))
            {
                Response.StatusCode = 403;
                return View("~/Views/Shared/Unauthorized.cshtml");
            }

            ViewBag.InspectionId = id.Value;
            ViewBag.RecentInspections = _inspectionService.GetHistory()?.Where(CanAccessInspection).Take(25).ToList();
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
        public ActionResult Compare(int? id)
        {
            if (!id.HasValue || id.Value <= 0)
            {
                var latest = _inspectionService.GetHistory()?.FirstOrDefault(CanAccessInspection);
                if (latest != null)
                {
                    return RedirectToAction("Compare", new { id = latest.Id });
                }
                TempData["ErrorMessage"] = "Karşılaştırılacak aktif veya kayıtlı bir inceleme dosyası bulunamadı. Lütfen önce yeni bir inceleme başlatınız.";
                return RedirectToAction("Index");
            }

            var inspection = _inspectionService.GetById(id.Value);
            if (inspection == null)
            {
                TempData["ErrorMessage"] = $"#{id.Value} numaralı inceleme dosyası bulunamadı.";
                var fallback = _inspectionService.GetHistory()?.FirstOrDefault(CanAccessInspection);
                if (fallback != null)
                    return RedirectToAction("Compare", new { id = fallback.Id });
                return RedirectToAction("History");
            }

            if (!CanAccessInspection(inspection))
            {
                Response.StatusCode = 403;
                return View("~/Views/Shared/Unauthorized.cshtml");
            }

            var refDoc = _referenceDocumentService.GetByIdWithRegions(inspection.ReferenceDocumentId);
            if (refDoc == null)
            {
                TempData["ErrorMessage"] = $"İncelemeye ait referans belge (ID: {inspection.ReferenceDocumentId}) bulunamadı.";
                return RedirectToAction("History");
            }
            if (!CanViewRefDoc(refDoc))
            {
                Response.StatusCode = 403;
                return View("~/Views/Shared/Unauthorized.cshtml");
            }
            LogForensicEvent(inspection, AuditEventType.ComparisonModeChanged, "Karşılaştırma & Karar ekranı açıldı.");

            string refVis = MapVirtualToPhysical(refDoc.VisibleImagePath);
            string refUv = MapVirtualToPhysical(refDoc.UvImagePath);
            string refIr = MapVirtualToPhysical(refDoc.IrImagePath);
            string subVis = MapVirtualToPhysical(inspection.SubmittedImagePath);
            string subUv = MapVirtualToPhysical(inspection.SubmittedUvImagePath);
            string subIr = MapVirtualToPhysical(inspection.SubmittedIrImagePath);
            string comparisonCacheKey = BuildComparisonCacheKey(inspection.Id, refDoc.Regions, new[]
            {
                refVis, refUv, refIr, subVis, subUv, subIr,
                MapVirtualToPhysical(refDoc.WatermarkImagePath),
                MapVirtualToPhysical(inspection.SubmittedWatermarkImagePath),
                MapVirtualToPhysical(refDoc.MicroPrintImagePath),
                MapVirtualToPhysical(inspection.SubmittedMicroPrintImagePath)
            });

            // ImageComparisonService kaldırıldı, sadece ForensicAnalysisService kullanılıyor
            var forensicReport = HttpRuntime.Cache.Get(comparisonCacheKey) as ComprehensiveForensicReport;
            if (forensicReport == null)
            {
                lock (ComparisonCacheLock)
                {
                    forensicReport = HttpRuntime.Cache.Get(comparisonCacheKey) as ComprehensiveForensicReport;
                    if (forensicReport == null)
                    {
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
                            if (forensicReport != null)
                                HttpRuntime.Cache.Insert(comparisonCacheKey, forensicReport, null, DateTime.UtcNow.AddMinutes(5), TimeSpan.Zero);
                        }
                        catch (Exception ex)
                        {
                            System.Diagnostics.Debug.WriteLine($"Forensic analysis error: {ex.Message}");
                        }
                    }
                }
            }

            int refImgW = 0, refImgH = 0;
            if (!string.IsNullOrEmpty(refVis) && System.IO.File.Exists(refVis))
                DocumentImageAlignmentService.GetImageSize(refVis, out refImgW, out refImgH);
            ViewBag.RefImageWidth = refImgW;
            ViewBag.RefImageHeight = refImgH;

            MrzExtractionResult mrzResult = null;
            if (!string.IsNullOrEmpty(subVis) && System.IO.File.Exists(subVis))
            {
                try
                {
                    mrzResult = DocumentMrzScannerService.ScanAndMatch(subVis, _dbContext);
                }
                catch (Exception ex)
                {
                    System.Diagnostics.Debug.WriteLine($"MRZ scan error: {ex.Message}");
                }
            }

            var regionCacheKey = comparisonCacheKey + "_regions";
            var regionResults = HttpRuntime.Cache.Get(regionCacheKey) as IList<RegionComparisonResult>;
            if (regionResults == null)
            {
                regionResults = RegionAnalysisService.AnalyzeAllReferenceRegions(inspection.Id, refDoc, inspection, MapVirtualToPhysical);
                HttpRuntime.Cache.Insert(regionCacheKey, regionResults, null, DateTime.UtcNow.AddMinutes(5), TimeSpan.Zero);
            }

            var vm = new ComparisonViewModel
            {
                Inspection = inspection,
                ReferenceDocument = refDoc,
                Regions = refDoc.Regions,
                RegionResults = regionResults,
                AnalysisReport = null, // ImageComparisonService kalktı
                ForensicReport = forensicReport,
                MrzResult = mrzResult,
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

            ViewBag.RecentInspections = _inspectionService.GetHistory()?.Where(CanAccessInspection).Take(25).ToList();

            return View(vm);
        }

        // GET: Inspection/OfficialReport/{id}
        [Authorize]
        public ActionResult OfficialReport(int id)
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
            if (!CanViewRefDoc(refDoc))
            {
                Response.StatusCode = 403;
                return View("~/Views/Shared/Unauthorized.cshtml");
            }
            LogForensicEvent(inspection, "ReportViewed", "Adli inceleme raporu ekranı açıldı.");

            string refVis = MapVirtualToPhysical(refDoc.VisibleImagePath);
            string refUv = MapVirtualToPhysical(refDoc.UvImagePath);
            string refIr = MapVirtualToPhysical(refDoc.IrImagePath);
            string subVis = MapVirtualToPhysical(inspection.SubmittedImagePath);
            string subUv = MapVirtualToPhysical(inspection.SubmittedUvImagePath);
            string subIr = MapVirtualToPhysical(inspection.SubmittedIrImagePath);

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
                System.Diagnostics.Debug.WriteLine($"Forensic report error: {ex.Message}");
            }

            MrzExtractionResult mrzResult = null;
            if (!string.IsNullOrEmpty(subVis) && System.IO.File.Exists(subVis))
            {
                try
                {
                    mrzResult = DocumentMrzScannerService.ScanAndMatch(subVis, _dbContext);
                }
                catch (Exception ex)
                {
                    System.Diagnostics.Debug.WriteLine($"MRZ scan error: {ex.Message}");
                }
            }

            var vm = new ComparisonViewModel
            {
                Inspection = inspection,
                ReferenceDocument = refDoc,
                Regions = refDoc.Regions,
                RegionResults = RegionAnalysisService.AnalyzeAllReferenceRegions(
                    inspection.Id, refDoc, inspection, MapVirtualToPhysical),
                ForensicReport = forensicReport,
                MrzResult = mrzResult,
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
        public ActionResult SecurityTermAnalysis(int? id)
        {
            if (!id.HasValue || id.Value <= 0)
            {
                var latestInspection = _inspectionService.GetHistory()?.FirstOrDefault(CanAccessInspection);
                if (latestInspection != null)
                {
                    return RedirectToAction("SecurityTermAnalysis", new { id = latestInspection.Id });
                }
                TempData["ErrorMessage"] = "Analiz edilecek aktif veya kayıtlı bir inceleme dosyası bulunamadı. Lütfen önce yeni bir inceleme başlatınız.";
                return RedirectToAction("Index");
            }

            var inspection = _inspectionService.GetById(id.Value);
            if (inspection == null)
            {
                TempData["ErrorMessage"] = $"#{id.Value} numaralı inceleme kaydı bulunamadı.";
                var fallback = _inspectionService.GetHistory()?.FirstOrDefault(CanAccessInspection);
                if (fallback != null)
                    return RedirectToAction("SecurityTermAnalysis", new { id = fallback.Id });
                return RedirectToAction("Index");
            }

            if (!CanAccessInspection(inspection))
            {
                Response.StatusCode = 403;
                return View("~/Views/Shared/Unauthorized.cshtml");
            }

            var refDoc = _referenceDocumentService.GetByIdWithRegions(inspection.ReferenceDocumentId);
            if (refDoc == null)
            {
                TempData["ErrorMessage"] = $"İncelemeye ait referans belge (ID: {inspection.ReferenceDocumentId}) bulunamadı.";
                return RedirectToAction("History");
            }
            if (!CanViewRefDoc(refDoc))
            {
                Response.StatusCode = 403;
                return View("~/Views/Shared/Unauthorized.cshtml");
            }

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

            ViewBag.RecentInspections = _inspectionService.GetHistory()?.Where(CanAccessInspection).Take(25).ToList();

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
            _inspectionService.SaveDecision(id, decision, operatorNote, operatorName,
                operatorSicil: CurrentUserSicil);
            LogForensicEvent(inspection, "DecisionSaved",
                $"Karar kaydedildi: {decision}" + (string.IsNullOrWhiteSpace(operatorNote) ? "" : $" | Not: {operatorNote.Trim()}"));
            TempData["SuccessMessage"] = "Karar kaydedildi.";
            return RedirectToAction("Compare", new { id = id });
        }

        // LIVE PDF VIEWER (Kaldırıldı - Ana Sayfaya Yönlendirilir)
        public ActionResult LivePdfViewer()
        {
            return RedirectToActionPermanent("Index");
        }

        [Authorize]
        public ActionResult DocumentTextValidation(int? id = null)
        {
            if (!id.HasValue || id.Value <= 0)
            {
                var latest = _inspectionService.GetHistory()?.FirstOrDefault(CanAccessInspection);
                if (latest != null)
                {
                    return RedirectToAction("DocumentTextValidation", new { id = latest.Id });
                }
                ViewBag.WorkflowActiveStep = "text-validation";
                return View();
            }

            var inspection = _inspectionService.GetById(id.Value);
            if (inspection == null)
            {
                TempData["ErrorMessage"] = $"#{id.Value} numaralı inceleme dosyası bulunamadı.";
                var fallback = _inspectionService.GetHistory()?.FirstOrDefault(CanAccessInspection);
                if (fallback != null)
                    return RedirectToAction("DocumentTextValidation", new { id = fallback.Id });
                return View();
            }

            if (!CanAccessInspection(inspection))
            {
                Response.StatusCode = 403;
                return View("~/Views/Shared/Unauthorized.cshtml");
            }

            var refDoc = _referenceDocumentService.GetByIdWithRegions(inspection.ReferenceDocumentId);
            if (refDoc == null)
            {
                TempData["ErrorMessage"] = "İncelemeye bağlı referans belge bulunamadı.";
                return RedirectToAction("History");
            }
            if (!CanViewRefDoc(refDoc))
            {
                Response.StatusCode = 403;
                return View("~/Views/Shared/Unauthorized.cshtml");
            }
            string subVis = MapVirtualToPhysical(inspection.SubmittedImagePath);
            string refVis = refDoc != null ? MapVirtualToPhysical(refDoc.VisibleImagePath) : null;

            int refImgW = 0, refImgH = 0;
            if (!string.IsNullOrEmpty(refVis) && System.IO.File.Exists(refVis))
                DocumentImageAlignmentService.GetImageSize(refVis, out refImgW, out refImgH);
            ViewBag.RefImageWidth = refImgW;
            ViewBag.RefImageHeight = refImgH;

            var mrzRegion = refDoc?.Regions?.FirstOrDefault(r => r.RegionType == RegionType.MrzLine);
            if (mrzRegion != null)
            {
                ViewBag.MrzRegionJson = JsonConvert.SerializeObject(new
                {
                    x = mrzRegion.X,
                    y = mrzRegion.Y,
                    width = mrzRegion.Width,
                    height = mrzRegion.Height
                });
            }

            MrzExtractionResult mrzResult = null;
            if (!string.IsNullOrEmpty(subVis) && System.IO.File.Exists(subVis))
            {
                try
                {
                    mrzResult = DocumentMrzScannerService.ScanAndMatch(subVis, _dbContext);
                }
                catch (Exception ex)
                {
                    System.Diagnostics.Debug.WriteLine($"MRZ scan error: {ex.Message}");
                }
            }

            if (mrzResult != null && !string.IsNullOrWhiteSpace(mrzResult.RawMrzText))
            {
                ViewBag.PreloadedMrz = mrzResult.RawMrzText;
            }

            var vm = new ComparisonViewModel
            {
                Inspection = inspection,
                ReferenceDocument = refDoc,
                SubmittedImageUrl = !string.IsNullOrWhiteSpace(inspection.SubmittedImagePath)
                    ? Url.Action("Image", "Inspection", new { inspectionId = inspection.Id, path = inspection.SubmittedImagePath, ssoToken = Request.QueryString["ssoToken"] })
                    : null,
                MrzResult = mrzResult
            };

            ViewBag.WorkflowInspectionId = inspection.Id;
            ViewBag.WorkflowDocTitle = refDoc != null ? $"{refDoc.DocumentType} ({refDoc.Country})" : "İnceleme Belgesi";
            ViewBag.WorkflowOperator = inspection.OperatorName;
            ViewBag.WorkflowDate = inspection.InspectedAt;
            ViewBag.WorkflowDecision = inspection.Decision;
            ViewBag.WorkflowActiveStep = "text-validation";
            ViewBag.RecentInspections = _inspectionService.GetHistory()?.Where(CanAccessInspection).Take(15).ToList();
            ViewBag.SubmittedImageUrl = vm.SubmittedImageUrl;

            return View(vm);
        }

        [Authorize]
        public ActionResult Image(int inspectionId, string path)
        {
            var inspection = _inspectionService.GetById(inspectionId);
            if (inspection == null) return HttpNotFound();
            if (!CanAccessInspection(inspection))
            {
                Response.StatusCode = 403;
                return View("~/Views/Shared/Unauthorized.cshtml");
            }

            var permittedPaths = new[]
            {
                inspection.SubmittedImagePath,
                inspection.SubmittedUvImagePath,
                inspection.SubmittedIrImagePath,
                inspection.SubmittedWatermarkImagePath,
                inspection.SubmittedMicroPrintImagePath
            };
            bool isPrimaryImage = !string.IsNullOrWhiteSpace(path) && permittedPaths.Any(p =>
                string.Equals(p, path, StringComparison.OrdinalIgnoreCase));
            bool isAdditionalImage = !string.IsNullOrWhiteSpace(path)
                && _dbContext.InspectionCaseImages.Any(x => x.InspectionCaseId == inspectionId
                    && string.Equals(x.ImagePath, path, StringComparison.OrdinalIgnoreCase));
            if (!isPrimaryImage && !isAdditionalImage)
                return new HttpStatusCodeResult(403, "Bu inceleme görseline erişim yetkiniz yok.");

            var physicalPath = MapVirtualToPhysicalSafe(path);
            if (string.IsNullOrWhiteSpace(physicalPath) || !System.IO.File.Exists(physicalPath))
                return HttpNotFound();

            var ext = Path.GetExtension(physicalPath).ToLowerInvariant();
            var mime = GetImageMimeType(ext);
            Response.Cache.SetCacheability(System.Web.HttpCacheability.Private);
            Response.Cache.SetNoStore();
            Response.Headers["X-Content-Type-Options"] = "nosniff";
            return File(physicalPath, mime);
        }

        [HttpPost]
        [ValidateInput(false)]
        public JsonResult ValidateDocumentText(int? inspectionId, string checkType, string input, string checkDigit)
        {
            try
            {
                // Unvalidated request fallback (ASP.NET RequestValidation koruması)
                if (string.IsNullOrEmpty(input))
                {
                    try { input = Request.Unvalidated["input"] ?? Request.Unvalidated.Form["input"]; } catch { }
                }

                // JSON gövdesinden doğrudan okuma desteği
                if (string.IsNullOrEmpty(input) && Request.InputStream != null && Request.InputStream.Length > 0)
                {
                    try
                    {
                        Request.InputStream.Position = 0;
                        using (var reader = new System.IO.StreamReader(Request.InputStream))
                        {
                            var jsonStr = reader.ReadToEnd();
                            if (!string.IsNullOrWhiteSpace(jsonStr))
                            {
                                var jObj = Newtonsoft.Json.Linq.JObject.Parse(jsonStr);
                                if (jObj["input"] != null) input = (string)jObj["input"];
                                if (jObj["checkType"] != null && string.IsNullOrEmpty(checkType)) checkType = (string)jObj["checkType"];
                                if (jObj["checkDigit"] != null && string.IsNullOrEmpty(checkDigit)) checkDigit = (string)jObj["checkDigit"];
                            }
                        }
                    }
                    catch { }
                }

                if (string.IsNullOrWhiteSpace(input))
                    return Json(new { success = false, error = "Lütfen doğrulanacak MRZ veya metin verisini girin." });

                var svc = new DocumentCheckDigitService();
                var result = svc.ValidateWithCheckDigit(checkType, input, checkDigit);

                if (inspectionId.HasValue && inspectionId.Value > 0)
                {
                    var insp = _inspectionService.GetById(inspectionId.Value);
                    if (insp != null && CanAccessInspection(insp))
                    {
                        LogForensicEvent(insp, AuditEventType.PageAnalyzed,
                            $"MRZ / Metin doğrulaması çalıştırıldı (Tip: {checkType ?? "Otomatik"}).");
                    }
                }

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
                if (refDoc == null)
                    return Json(new { success = false, error = "Referans belge bulunamadı." }, JsonRequestBehavior.AllowGet);
                if (!CanViewRefDoc(refDoc))
                    return Json(new { success = false, error = "Referans belgeyi görüntüleme yetkiniz yok." }, JsonRequestBehavior.AllowGet);
                var sessionId = WorkstationSessionId(inspectionId);
                LogForensicEvent(inspection, AuditEventType.PageRendered, "Adli çalışma istasyonu açıldı.");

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
                        vis = BuildSubmittedImageToken(inspection.Id, "vis"),
                        uv = BuildSubmittedImageToken(inspection.Id, "uv"),
                        ir = BuildSubmittedImageToken(inspection.Id, "ir"),
                        watermark = BuildSubmittedImageToken(inspection.Id, "watermark"),
                        micro = BuildSubmittedImageToken(inspection.Id, "micro")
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

                if (imagePath.StartsWith("sub:", StringComparison.OrdinalIgnoreCase))
                {
                    var submittedImage = BuildSubmittedImageBase64(imagePath);
                    return LargeJson(new { success = true, base64 = submittedImage }, JsonRequestBehavior.AllowGet);
                }

                if (imagePath.StartsWith("/Uploads/References/", StringComparison.OrdinalIgnoreCase)
                    || imagePath.StartsWith("~/Uploads/References/", StringComparison.OrdinalIgnoreCase))
                {
                    return Json(new { success = false, error = "Referans görseller yalnızca korumalı token ile görüntülenebilir." }, JsonRequestBehavior.AllowGet);
                }

                return Json(new { success = false, error = "Geçersiz görsel belirteci." }, JsonRequestBehavior.AllowGet);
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
                return RedirectToAction("OfficialReport", new { id = resolvedId.Value });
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
                if (refDoc == null || !CanViewRefDoc(refDoc))
                    return Json(new { success = false, error = "Referans belgeyi görüntüleme yetkiniz yok." }, JsonRequestBehavior.AllowGet);
                string refVis = MapVirtualToPhysical(refDoc.VisibleImagePath);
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
                LogForensicEvent(inspection, AuditEventType.ForensicsRun, "Detaylı adli analiz tamamlandı.");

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
        public JsonResult AnalyzeSecurityTerm(int inspectionId, string termId, string preferredLayer = null)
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
                if (!CanViewRefDoc(refDoc))
                    return Json(new { success = false, error = "Referans belgeyi görüntüleme yetkiniz yok." });

                var svc = new DocumentSecurityTermAnalysisService();
                var analysis = svc.Analyze(new DocumentSecurityTermAnalysisRequest
                {
                    TermId = termId,
                    PreferredLayer = preferredLayer,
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

                LogForensicEvent(inspection, AuditEventType.ForensicsRun, "Güvenlik terimi analizi: " + (analysis.Term?.TitleTr ?? termId));

                return Json(new
                {
                    success = true,
                    available = analysis.Available,
                    message = analysis.Message,
                    layer = analysis.Layer,
                    isFallback = analysis.IsFallbackLayer,
                    fallbackNote = analysis.FallbackNote,
                    score = analysis.ScorePercent,
                    badge = analysis.BadgeClass,
                    statusLabel = analysis.StatusLabel,
                    term = new
                    {
                        id = analysis.Term.TechniqueId,
                        title = analysis.Term.TitleTr,
                        category = analysis.Term.CategoryTr,
                        description = analysis.Term.DescriptionTr,
                        requiredLayers = analysis.Term.RequiredLayers,
                        requiredDevice = analysis.Term.RequiredDeviceTr,
                        expected = analysis.Term.ExpectedObservationTr,
                        risk = analysis.Term.ForgeryIndicatorsTr,
                        phase = analysis.Term.Phase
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
        [ValidateAntiForgeryToken]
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
                if (refDoc == null || !CanViewRefDoc(refDoc))
                    return Json(new { success = false, error = "Referans belgeyi görüntüleme yetkiniz yok." });

                // ✅ FIX: Auto-align referans bölgesini incelenen belge koordinatlarına göre ayarla
                DocumentRegion refRegion;
                DocumentRegion subRegion = new DocumentRegion
                {
                    X = subX, Y = subY, Width = Math.Max(1, subW), Height = Math.Max(1, subH),
                    RegionType = RegionType.Custom
                };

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
                        refRegion = new DocumentRegion { X = subX, Y = subY, Width = subW, Height = subH, RegionType = RegionType.Custom };
                    }
                }
                else
                {
                    // ✅ regionId yok → auto-align: seçilen alanı referansta da aynı yerde krop et
                    refRegion = new DocumentRegion { X = subX, Y = subY, Width = subW, Height = subH, RegionType = RegionType.Custom };
                }

                // ✅ Channel parametresine göre doğru katmanı seç
                string refVis, subVis;
                var ch = (channel ?? "vis").Trim().ToLowerInvariant();
                ImageChannel analysisChannel;

                if (ch == "uv")
                {
                    refVis = MapVirtualToPhysical(refDoc?.UvImagePath);
                    subVis = MapVirtualToPhysical(inspection.SubmittedUvImagePath);
                    analysisChannel = ImageChannel.UV;
                }
                else if (ch == "ir")
                {
                    refVis = MapVirtualToPhysical(refDoc?.IrImagePath);
                    subVis = MapVirtualToPhysical(inspection.SubmittedIrImagePath);
                    analysisChannel = ImageChannel.IR;
                }
                else if (ch == "watermark")
                {
                    refVis = MapVirtualToPhysical(refDoc?.WatermarkImagePath);
                    subVis = MapVirtualToPhysical(inspection.SubmittedWatermarkImagePath);
                    analysisChannel = ImageChannel.Visible;
                }
                else if (ch == "micro")
                {
                    refVis = MapVirtualToPhysical(refDoc?.MicroPrintImagePath);
                    subVis = MapVirtualToPhysical(inspection.SubmittedMicroPrintImagePath);
                    analysisChannel = ImageChannel.Visible;
                }
                else
                {
                    ch = "vis";
                    refVis = MapVirtualToPhysical(refDoc?.VisibleImagePath);
                    subVis = MapVirtualToPhysical(inspection.SubmittedImagePath);
                    analysisChannel = ImageChannel.Visible;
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
                    refVis, subVis, null, null, null, null,
                    refRegion, subRegion, inspectionId, analysisChannel);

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
                string statusLabel = score >= 80 ? "Uyumlu" : score >= 55 ? "Şüpheli" : "Yüksek Sapma";
                double? semanticRoiAggregate = result.SemanticTechniques != null && result.SemanticTechniques.Any()
                    ? (double?)Math.Round(result.SemanticTechniques.Average(t => t.ScorePercent), 1)
                    : null;
                bool isFullPage = regionId <= 0 && subRegion.X == 0 && subRegion.Y == 0
                    && subRegion.Width >= origSubW && subRegion.Height >= origSubH;
                string scopeLabel = isFullPage
                    ? "Tam sayfa analizi"
                    : $"Seçili alan analizi [{subRegion.X},{subRegion.Y} {subRegion.Width}x{subRegion.Height}]";
                LogForensicEvent(inspection, AuditEventType.PageAnalyzed,
                    $"{scopeLabel} ({ch.ToUpperInvariant()}) — Skor: %{score:F1} ({statusLabel})");
                return LargeJson(new
                {
                    success = true,
                    similarityPercent = score,
                    semanticRoiAggregate = semanticRoiAggregate,
                    channel = ch,
                    statusLabel = statusLabel,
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
            InspectionCase inspection;
            if (!CanAccessWorkstationSession(sessionId, out inspection))
                return Json(new { success = false, error = "Yetkiniz yok." }, JsonRequestBehavior.AllowGet);

            limit = Math.Max(1, Math.Min(100, limit));
            var isAdmin = User.IsInRole(AppRoles.Admin);
            var events = _dbContext.ForensicAuditLogs
                .Where(x => x.InspectionId == inspection.Id && (isAdmin || x.UserSicil == CurrentUserSicil))
                .OrderByDescending(x => x.OccurredAtUtc)
                .Take(limit)
                .ToList();
            return Json(new
            {
                success = true,
                events = events.Select(e => new
                {
                    id = e.Id,
                    userSicil = e.UserSicil,
                    eventType = e.EventType,
                    timestamp = DateTime.SpecifyKind(e.OccurredAtUtc, DateTimeKind.Utc).ToString("o"),
                    details = e.Details
                })
            }, JsonRequestBehavior.AllowGet);
        }

        [HttpPost]
        [Authorize]
        [ValidateAntiForgeryToken]
        public JsonResult AddAdvancedAnnotation(string sessionId, string layerId, string type,
            string label, string description, string risk, string category,
            bool mirroredToAll, double nx, double ny, double nw, double nh, string pointsJson)
        {
            try
            {
                InspectionCase inspection;
                if (!CanAccessWorkstationSession(sessionId, out inspection))
                    return Json(new { success = false, error = "Yetkiniz yok." });
                RestoreAdvancedAnnotations(sessionId, inspection);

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
                PersistAdvancedAnnotations(sessionId, inspection);
                LogForensicEvent(inspection, AuditEventType.AnnotationAdded, "İşaretleme eklendi: " + (ann.Label ?? ann.Type.ToString()));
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
        [ValidateAntiForgeryToken]
        public JsonResult UpdateAdvancedAnnotation(string sessionId, string annotationId,
            string label, string description, string risk, string category)
        {
            try
            {
                InspectionCase inspection;
                if (!CanAccessWorkstationSession(sessionId, out inspection))
                    return Json(new { success = false, error = "Yetkiniz yok." });
                RestoreAdvancedAnnotations(sessionId, inspection);
                if (!Enum.TryParse(risk ?? "Medium", true, out RiskLevel riskLevel))
                    riskLevel = RiskLevel.Medium;
                if (!Enum.TryParse(category ?? "Suspicious", true, out AnnotationCategory annCat))
                    annCat = AnnotationCategory.Suspicious;
                LayerSyncManager.Instance.UpdateAnnotation(sessionId ?? "", annotationId, label, description, riskLevel, annCat);
                PersistAdvancedAnnotations(sessionId, inspection);
                LogForensicEvent(inspection, "AnnotationUpdated", "İşaretleme güncellendi.");
                return Json(new { success = true });
            }
            catch (Exception ex) { return Json(new { success = false, error = ex.Message }); }
        }

        [HttpPost]
        [Authorize]
        [ValidateAntiForgeryToken]
        public JsonResult DeleteAdvancedAnnotation(string sessionId, string annotationId)
        {
            try
            {
                InspectionCase inspection;
                if (!CanAccessWorkstationSession(sessionId, out inspection))
                    return Json(new { success = false, error = "Yetkiniz yok." });

                RestoreAdvancedAnnotations(sessionId, inspection);
                LayerSyncManager.Instance.DeleteAnnotation(sessionId ?? "", annotationId);
                PersistAdvancedAnnotations(sessionId, inspection);
                LogForensicEvent(inspection, AuditEventType.AnnotationDeleted, "İşaretleme silindi.");
                return Json(new { success = true });
            }
            catch (Exception ex) { return Json(new { success = false, error = ex.Message }); }
        }

        [Authorize]
        public JsonResult GetAdvancedAnnotations(string sessionId)
        {
            try
            {
                InspectionCase inspection;
                if (!CanAccessWorkstationSession(sessionId, out inspection))
                    return Json(new { success = false, error = "Yetkiniz yok.", annotations = new object[0] }, JsonRequestBehavior.AllowGet);
                RestoreAdvancedAnnotations(sessionId, inspection);
                var anns = LayerSyncManager.Instance.GetAnnotations(sessionId ?? "");
                return Json(new { success = true, annotations = anns }, JsonRequestBehavior.AllowGet);
            }
            catch (Exception ex) { return Json(new { success = false, error = ex.Message }, JsonRequestBehavior.AllowGet); }
        }

        [HttpPost]
        [Authorize]
        [ValidateAntiForgeryToken]
        public JsonResult UndoAnnotation(string sessionId)
        {
            try
            {
                InspectionCase inspection;
                if (!CanAccessWorkstationSession(sessionId, out inspection))
                    return Json(new { success = false, error = "Yetkiniz yok." });
                RestoreAdvancedAnnotations(sessionId, inspection);
                LayerSyncManager.Instance.Undo(sessionId ?? "");
                PersistAdvancedAnnotations(sessionId, inspection);
                LogForensicEvent(inspection, "AnnotationUndone", "İşaretleme geri alındı.");
                var anns = LayerSyncManager.Instance.GetAnnotations(sessionId ?? "");
                return Json(new { success = true, annotations = anns });
            }
            catch (Exception ex) { return Json(new { success = false, error = ex.Message }); }
        }

        [HttpPost]
        [Authorize]
        [ValidateAntiForgeryToken]
        public JsonResult RedoAnnotation(string sessionId)
        {
            try
            {
                InspectionCase inspection;
                if (!CanAccessWorkstationSession(sessionId, out inspection))
                    return Json(new { success = false, error = "Yetkiniz yok." });
                RestoreAdvancedAnnotations(sessionId, inspection);
                LayerSyncManager.Instance.Redo(sessionId ?? "");
                PersistAdvancedAnnotations(sessionId, inspection);
                LogForensicEvent(inspection, "AnnotationRedone", "İşaretleme yinelendi.");
                var anns = LayerSyncManager.Instance.GetAnnotations(sessionId ?? "");
                return Json(new { success = true, annotations = anns });
            }
            catch (Exception ex) { return Json(new { success = false, error = ex.Message }); }
        }

        [HttpPost]
        [Authorize]
        [ValidateAntiForgeryToken]
        public JsonResult ResizeAdvancedAnnotation(string sessionId, string annotationId,
            double nx, double ny, double nw, double nh)
        {
            try
            {
                InspectionCase inspection;
                if (!CanAccessWorkstationSession(sessionId, out inspection))
                    return Json(new { success = false, error = "Yetkiniz yok." });
                RestoreAdvancedAnnotations(sessionId, inspection);
                LayerSyncManager.Instance.ResizeAnnotation(sessionId ?? "", annotationId, nx, ny, nw, nh);
                PersistAdvancedAnnotations(sessionId, inspection);
                LogForensicEvent(inspection, "AnnotationResized", "İşaretleme boyutu değiştirildi.");
                return Json(new { success = true });
            }
            catch (Exception ex) { return Json(new { success = false, error = ex.Message }); }
        }

        [HttpPost]
        [Authorize]
        [ValidateAntiForgeryToken]
        public JsonResult ToggleAnnotationLock(string sessionId, string annotationId)
        {
            try
            {
                InspectionCase inspection;
                if (!CanAccessWorkstationSession(sessionId, out inspection))
                    return Json(new { success = false, error = "Yetkiniz yok." });
                RestoreAdvancedAnnotations(sessionId, inspection);
                LayerSyncManager.Instance.ToggleLock(sessionId ?? "", annotationId);
                PersistAdvancedAnnotations(sessionId, inspection);
                LogForensicEvent(inspection, "AnnotationLockToggled", "İşaretleme kilidi değiştirildi.");
                return Json(new { success = true });
            }
            catch (Exception ex) { return Json(new { success = false, error = ex.Message }); }
        }

        [HttpPost]
        [Authorize]
        [ValidateAntiForgeryToken]
        public JsonResult SyncZoom(string sessionId, double factor, double cx, double cy)
        {
            InspectionCase inspection;
            if (!CanAccessWorkstationSession(sessionId, out inspection))
                return Json(new { success = false, error = "Yetkiniz yok." });
            LayerSyncManager.Instance.ApplyZoom(sessionId ?? "", factor, cx, cy);
            return Json(new { success = true });
        }

        [HttpPost]
        [Authorize]
        [ValidateAntiForgeryToken]
        public JsonResult SyncFitToView(string sessionId, double imageW, double imageH, double vpW, double vpH)
        {
            InspectionCase inspection;
            if (!CanAccessWorkstationSession(sessionId, out inspection))
                return Json(new { success = false, error = "Yetkiniz yok." });
            LayerSyncManager.Instance.FitToView(sessionId ?? "", imageW, imageH, vpW, vpH);
            return Json(new { success = true });
        }

        [HttpPost]
        [Authorize]
        [ValidateAntiForgeryToken]
        public JsonResult SyncSwitchLayer(string sessionId, string layerId)
        {
            InspectionCase inspection;
            if (!CanAccessWorkstationSession(sessionId, out inspection))
                return Json(new { success = false, error = "Yetkiniz yok." });
            if (!Enum.TryParse(layerId ?? "VIS", true, out ViewerLayerId layer))
                layer = ViewerLayerId.VIS;
            LayerSyncManager.Instance.SwitchLayer(sessionId ?? "", layer);
            return Json(new { success = true });
        }

        [HttpPost]
        [Authorize]
        [ValidateAntiForgeryToken]
        public JsonResult SetSyncLock(string sessionId, bool locked)
        {
            InspectionCase inspection;
            if (!CanAccessWorkstationSession(sessionId, out inspection))
                return Json(new { success = false, error = "Yetkiniz yok." });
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
                if (refDoc == null || !CanViewRefDoc(refDoc))
                    return Json(new { success = false, error = "Referans belgeyi görüntüleme yetkiniz yok." }, JsonRequestBehavior.AllowGet);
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
                LogForensicEvent(inspection, AuditEventType.ExportRequested, "Adli inceleme raporu dışa aktarıldı.");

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
            InspectionCase inspection;
            if (!CanAccessWorkstationSession(sessionId, out inspection))
            {
                Response.StatusCode = 403;
                return View("~/Views/Shared/Unauthorized.cshtml");
            }
            RestoreAdvancedAnnotations(sessionId, inspection);
            LogForensicEvent(inspection, AuditEventType.ExportRequested, "İşaretleme JSON dışa aktarıldı.");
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
        public JsonResult InitPdfSession(string pdfUrl, HttpPostedFileBase pdfFile)
        {
            try
            {
                var svc = new PdfRenderService();
                PdfSessionInfo info;

                if (pdfFile != null && pdfFile.ContentLength > 0)
                {
                    if (pdfFile.ContentLength > 50 * 1024 * 1024)
                        return Json(new { success = false, error = "PDF dosya boyutu çok büyük (Maks. 50MB izni var)." });
                    using (var ms = new MemoryStream())
                    {
                        pdfFile.InputStream.CopyTo(ms);
                        info = svc.InitializePdfSessionFromBytes(ms.ToArray(), CurrentUserSicil);
                    }
                }
                else if (Request.Files["pdfFile"] != null && Request.Files["pdfFile"].ContentLength > 0)
                {
                    var file = Request.Files["pdfFile"];
                    if (file.ContentLength > 50 * 1024 * 1024)
                        return Json(new { success = false, error = "PDF dosya boyutu çok büyük (Maks. 50MB izni var)." });
                    using (var ms = new MemoryStream())
                    {
                        file.InputStream.CopyTo(ms);
                        info = svc.InitializePdfSessionFromBytes(ms.ToArray(), CurrentUserSicil);
                    }
                }
                else if (!string.IsNullOrWhiteSpace(pdfUrl))
                {
                    info = Task.Run(() => svc.InitializePdfSessionAsync(pdfUrl, CurrentUserSicil)).GetAwaiter().GetResult();
                }
                else
                {
                    return Json(new { success = false, error = "Lütfen bir PDF dosyası seçin veya geçerli bir URL girin." });
                }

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
                var base64 = svc.GetSinglePageBase64(sessionId, pageIndex, dpi, CurrentUserSicil);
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
                var base64 = pdfSvc.GetSinglePageBase64(sessionId, pageIndex, dpi, CurrentUserSicil);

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
                var info = Task.Run(() => pdfSvc.InitializePdfSessionAsync(pdfUrl, CurrentUserSicil)).GetAwaiter().GetResult();

                if (pageIndex < 0 || pageIndex >= info.PageCount)
                    return Json(new { success = false, error = $"Geçersiz sayfa indexi. PDF {info.PageCount} sayfa içeriyor." }, JsonRequestBehavior.AllowGet);

                var base64 = pdfSvc.GetSinglePageBase64(info.SessionId, pageIndex, dpi, CurrentUserSicil);
                return Json(new { success = true, page = pageIndex + 1, totalPages = info.PageCount, base64 = base64 }, JsonRequestBehavior.AllowGet);
            }
            catch (Exception ex)
            {
                return Json(new { success = false, error = ex.Message }, JsonRequestBehavior.AllowGet);
            }
        }

        #endregion

        #region Helpers

        [HttpGet]
        public JsonResult GetReferenceCatalog(string search = null, string country = null)
        {
            try
            {
                var all = (_referenceDocumentService.GetAll() ?? new List<ReferenceDocument>())
                    .Where(CanViewRefDoc)
                    .ToList();
                if (!string.IsNullOrWhiteSpace(search))
                {
                    var s = search.Trim().ToLower();
                    all = all.Where(d => (d.DocumentType != null && d.DocumentType.ToLower().Contains(s))
                                      || (d.Country != null && d.Country.ToLower().Contains(s))
                                      || (d.Description != null && d.Description.ToLower().Contains(s))).ToList();
                }
                if (!string.IsNullOrWhiteSpace(country))
                {
                    all = all.Where(d => string.Equals(d.Country, country.Trim(), StringComparison.OrdinalIgnoreCase)).ToList();
                }

                var list = all.Select(d => new
                {
                    id = d.Id,
                    documentType = d.DocumentType,
                    country = d.Country,
                    description = d.Description,
                    hasVis = !string.IsNullOrEmpty(d.VisibleImagePath),
                    hasUv = !string.IsNullOrEmpty(d.UvImagePath),
                    hasIr = !string.IsNullOrEmpty(d.IrImagePath),
                    hasWatermark = !string.IsNullOrEmpty(d.WatermarkImagePath),
                    hasMicro = !string.IsNullOrEmpty(d.MicroPrintImagePath),
                    visUrl = !string.IsNullOrEmpty(d.VisibleImagePath) ? Url.Action("Image", "ReferenceDocument", new { id = d.Id, layer = "vis", ssoToken = Request.QueryString["ssoToken"] }) : null,
                    uvUrl = !string.IsNullOrEmpty(d.UvImagePath) ? Url.Action("Image", "ReferenceDocument", new { id = d.Id, layer = "uv", ssoToken = Request.QueryString["ssoToken"] }) : null,
                    irUrl = !string.IsNullOrEmpty(d.IrImagePath) ? Url.Action("Image", "ReferenceDocument", new { id = d.Id, layer = "ir", ssoToken = Request.QueryString["ssoToken"] }) : null,
                    watermarkUrl = !string.IsNullOrEmpty(d.WatermarkImagePath) ? Url.Action("Image", "ReferenceDocument", new { id = d.Id, layer = "watermark", ssoToken = Request.QueryString["ssoToken"] }) : null,
                    microUrl = !string.IsNullOrEmpty(d.MicroPrintImagePath) ? Url.Action("Image", "ReferenceDocument", new { id = d.Id, layer = "micro", ssoToken = Request.QueryString["ssoToken"] }) : null,
                    regionCount = d.Regions != null ? d.Regions.Count : 0
                }).ToList();

                return Json(new { success = true, total = list.Count, data = list }, JsonRequestBehavior.AllowGet);
            }
            catch (Exception ex)
            {
                return Json(new { success = false, message = ex.Message }, JsonRequestBehavior.AllowGet);
            }
        }

        [HttpGet]
        public JsonResult GetReferenceDetails(int id)
        {
            try
            {
                var doc = _referenceDocumentService.GetByIdWithRegions(id);
                if (doc == null)
                    return Json(new { success = false, message = "Referans belge bulunamadı." }, JsonRequestBehavior.AllowGet);
                if (!CanViewRefDoc(doc))
                    return Json(new { success = false, message = "Bu referans belgeyi görüntüleme yetkiniz yok." }, JsonRequestBehavior.AllowGet);

                return Json(new
                {
                    success = true,
                    id = doc.Id,
                    documentType = doc.DocumentType,
                    country = doc.Country,
                    description = doc.Description,
                    visUrl = !string.IsNullOrEmpty(doc.VisibleImagePath) ? Url.Action("Image", "ReferenceDocument", new { id = doc.Id, layer = "vis", ssoToken = Request.QueryString["ssoToken"] }) : null,
                    uvUrl = !string.IsNullOrEmpty(doc.UvImagePath) ? Url.Action("Image", "ReferenceDocument", new { id = doc.Id, layer = "uv", ssoToken = Request.QueryString["ssoToken"] }) : null,
                    irUrl = !string.IsNullOrEmpty(doc.IrImagePath) ? Url.Action("Image", "ReferenceDocument", new { id = doc.Id, layer = "ir", ssoToken = Request.QueryString["ssoToken"] }) : null,
                    watermarkUrl = !string.IsNullOrEmpty(doc.WatermarkImagePath) ? Url.Action("Image", "ReferenceDocument", new { id = doc.Id, layer = "watermark", ssoToken = Request.QueryString["ssoToken"] }) : null,
                    microUrl = !string.IsNullOrEmpty(doc.MicroPrintImagePath) ? Url.Action("Image", "ReferenceDocument", new { id = doc.Id, layer = "micro", ssoToken = Request.QueryString["ssoToken"] }) : null,
                    regions = (doc.Regions ?? new List<DocumentRegion>()).Select(r => new
                    {
                        id = r.Id,
                        regionType = r.RegionType.ToString(),
                        customName = r.CustomRegionName,
                        x = r.X,
                        y = r.Y,
                        width = r.Width,
                        height = r.Height
                    }).ToList()
                }, JsonRequestBehavior.AllowGet);
            }
            catch (Exception ex)
            {
                return Json(new { success = false, message = ex.Message }, JsonRequestBehavior.AllowGet);
            }
        }

        [HttpPost]
        public JsonResult AutoDetectDocument(System.Web.HttpPostedFileBase image, string rawMrz)
        {
            try
            {
                if (!string.IsNullOrWhiteSpace(rawMrz))
                {
                    var parsed = DocumentMrzScannerService.ParseDirectMrz(rawMrz, _dbContext);
                    return Json(new
                    {
                        success = parsed.Success,
                        summary = parsed.Summary,
                        documentType = parsed.DocumentType,
                        country = parsed.IssuingCountry,
                        documentNumber = parsed.DocumentNumber,
                        birthDate = parsed.BirthDate,
                        expiryDate = parsed.ExpiryDate,
                        matchedRefId = parsed.MatchedReferenceDocumentId,
                        matchedRefName = parsed.MatchedReferenceDocumentName,
                        allChecksPassed = parsed.AllChecksPassed,
                        findings = parsed.Findings
                    });
                }

                if (image != null && image.ContentLength > 0)
                {
                    var uploadDir = UploadStorage.GetUploadDirectory("TempMrz");
                    var tempFile = Path.Combine(uploadDir, $"mrz_probe_{Guid.NewGuid():N}.jpg");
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
                            birthDate = scanResult.BirthDate,
                            expiryDate = scanResult.ExpiryDate,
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
        public JsonResult ConnectOpticalReader(string deviceType = "auto")
        {
            return Json(OpticalDeviceManager.ConnectDevice(deviceType));
        }

        [HttpGet]
        public JsonResult GetOpticalReaderStatus()
        {
            return Json(OpticalDeviceManager.GetStatus(), JsonRequestBehavior.AllowGet);
        }

        [HttpPost]
        public JsonResult ProcessOpticalScan(string rawData, string visBase64 = null)
        {
            if (!string.IsNullOrEmpty(rawData) && rawData.Length > 4096)
                return Json(new { success = false, message = "Optik okuyucu metin verisi sınırı aşıyor." });

            if (!string.IsNullOrWhiteSpace(visBase64))
            {
                if (visBase64.Length > 28 * 1024 * 1024)
                    return Json(new { success = false, message = "Optik okuyucu görseli 20 MB sınırını aşıyor." });
                try
                {
                    var cleanBase64 = visBase64;
                    var comma = cleanBase64.IndexOf(',');
                    if (comma >= 0) cleanBase64 = cleanBase64.Substring(comma + 1);
                    var imageBytes = Convert.FromBase64String(cleanBase64);
                    if (imageBytes.Length == 0 || imageBytes.Length > 20 * 1024 * 1024)
                        return Json(new { success = false, message = "Optik okuyucu görseli 20 MB sınırını aşıyor." });
                    using (var image = ProtectedReferenceImageService.LoadBitmapSafe(imageBytes))
                    {
                        if (image == null)
                            return Json(new { success = false, message = "Optik okuyucu verisi geçerli veya güvenli bir görsel değil." });
                    }
                }
                catch
                {
                    return Json(new { success = false, message = "Optik okuyucu görsel verisi çözümlenemedi." });
                }
            }

            return Json(OpticalDeviceManager.ProcessScan(rawData, _dbContext, visBase64));
        }

        [HttpPost]
        public JsonResult ScanOpticalReaderWithImages(string deviceType = "auto")
        {
            return LargeJson(OpticalDeviceManager.ScanWithImages(_dbContext, deviceType), JsonRequestBehavior.DenyGet);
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

        [HttpPost]
        [Authorize]
        public JsonResult SaveScanAsReferenceDocument(string visBase64, string uvBase64, string irBase64, string photoBase64, string country, string documentType, string description, string watermarkBase64 = null, string microBase64 = null)
        {
            try
            {
                if (string.IsNullOrWhiteSpace(visBase64) && string.IsNullOrWhiteSpace(uvBase64) && string.IsNullOrWhiteSpace(irBase64))
                {
                    return Json(new { success = false, message = "Kaydedilecek herhangi bir optik goruntu (VIS, UV veya IR) bulunamadi. Lutfen once cihazdan tarama yapiniz." });
                }

                string countryName = string.IsNullOrWhiteSpace(country) ? "Belirtilmemis Ulke" : country.Trim();
                string docTypeName = string.IsNullOrWhiteSpace(documentType) ? "Pasaport" : documentType.Trim();
                string desc = string.IsNullOrWhiteSpace(description)
                    ? string.Format("Optik okuyucu (3M/Regula) taramasindan dogrudan aktarilan referans numune ({0:dd.MM.yyyy HH:mm})", DateTime.Now)
                    : description.Trim();

                string visPath = SaveReferenceBase64Image(visBase64, "vis");
                string uvPath = SaveReferenceBase64Image(uvBase64, "uv");
                string irPath = SaveReferenceBase64Image(irBase64, "ir");

                if (string.IsNullOrWhiteSpace(watermarkBase64))
                {
                    watermarkBase64 = ForensicFeatureExtractor.ExtractWatermarkBase64(visBase64, irBase64);
                }
                if (string.IsNullOrWhiteSpace(microBase64))
                {
                    microBase64 = ForensicFeatureExtractor.ExtractMicroprintBase64(visBase64);
                }

                string watermarkPath = SaveReferenceBase64Image(watermarkBase64, "watermark");
                string microPath = SaveReferenceBase64Image(microBase64, "microprint");

                var doc = new Sahtecilik.Models.ReferenceDocument
                {
                    Country = countryName,
                    DocumentType = docTypeName,
                    Description = desc,
                    VisibleImagePath = visPath,
                    UvImagePath = uvPath,
                    IrImagePath = irPath,
                    WatermarkImagePath = watermarkPath,
                    MicroPrintImagePath = microPath,
                    CreatedBy = CurrentUserFullName,
                    CreatedAt = DateTime.Now
                };

                _referenceDocumentService.Create(doc);

                return Json(new
                {
                    success = true,
                    referenceDocumentId = doc.Id,
                    referenceDocumentTitle = doc.DocumentType + " - " + doc.Country,
                    country = doc.Country,
                    documentType = doc.DocumentType,
                    message = "'" + doc.DocumentType + " - " + doc.Country + "' referans belgesi basariyla sisteme kaydedildi ve karsilastirma icin aktif olarak secildi."
                });
            }
            catch (Exception ex)
            {
                return Json(new { success = false, message = "Referans belge kaydedilirken bir hata olustu: " + ex.Message });
            }
        }

        private string SaveReferenceBase64Image(string base64Data, string prefix)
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
                string fileName = string.Format("ref_{0}_{1:N}.jpg", prefix, Guid.NewGuid());
                string fullPath = System.IO.Path.Combine(uploadDir, fileName);
                System.IO.File.WriteAllBytes(fullPath, bytes);
                return "~/Uploads/References/" + fileName;
            }
            catch (Exception ex)
            {
                System.Diagnostics.Trace.WriteLine("Reference Base64 save error: " + ex.Message);
                return null;
            }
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
                if (cleanBase64.Length > 28 * 1024 * 1024)
                    throw new InvalidOperationException("Görsel boyutu izin verilen sınırı aşıyor (20 MB).");
                byte[] bytes = Convert.FromBase64String(cleanBase64);
                if (bytes.Length == 0 || bytes.Length > 20 * 1024 * 1024)
                    throw new InvalidOperationException("Görsel boyutu izin verilen sınırı aşıyor (20 MB).");
                using (var validatedImage = ProtectedReferenceImageService.LoadBitmapSafe(bytes))
                {
                    if (validatedImage == null)
                        throw new InvalidOperationException("Yüklenen dosya geçerli bir görsel değil.");
                }
                string uploadDir = UploadStorage.GetUploadDirectory("Inspections");
                string rawFileName = $"{prefix}_raw_{Guid.NewGuid():N}.jpg";
                string rawFilePath = Path.Combine(uploadDir, rawFileName);
                System.IO.File.WriteAllBytes(rawFilePath, bytes);

                string finalPhysicalPath = DocumentPreprocessingService.PreprocessAndSave(rawFilePath, uploadDir, prefix);
                if (!string.Equals(Path.GetFullPath(rawFilePath), Path.GetFullPath(finalPhysicalPath), StringComparison.OrdinalIgnoreCase))
                {
                    try { System.IO.File.Delete(rawFilePath); } catch { }
                }
                string finalFileName = Path.GetFileName(finalPhysicalPath);
                return UploadStorage.ToUploadsVirtualPath("Inspections", finalFileName);
            }
            catch (Exception ex)
            {
                System.Diagnostics.Trace.WriteLine("Base64 save error: " + ex.Message);
                throw new InvalidOperationException("Base64 görsel kaydedilemedi veya doğrulanamadı.", ex);
            }
        }

        private string SaveUploadedFile(System.Web.HttpPostedFileBase file, string prefix)
        {
            if (file == null || file.ContentLength == 0) return null;

            var uploadDir = UploadStorage.GetUploadDirectory("Inspections");

            var extension = Path.GetExtension(file.FileName);
            if (string.IsNullOrWhiteSpace(extension))
                extension = ".png";
            if (!IsAllowedImageExtension(extension))
                throw new InvalidOperationException("Sadece .jpg, .jpeg, .png, .bmp, .tif veya .tiff dosyaları yüklenebilir.");

            if (file.ContentLength > 20 * 1024 * 1024)
                throw new InvalidOperationException("Görsel boyutu izin verilen sınırı aşıyor (20 MB).");

            var rawFileName = $"{prefix}_raw_{Guid.NewGuid():N}{extension}";
            var rawFilePath = Path.Combine(uploadDir, rawFileName);
            file.SaveAs(rawFilePath);

            using (var validatedImage = ProtectedReferenceImageService.LoadBitmapSafe(rawFilePath))
            {
                if (validatedImage == null)
                {
                    System.IO.File.Delete(rawFilePath);
                    throw new InvalidOperationException("Dosya içeriği geçerli bir görsel değil.");
                }
            }

            // Adli ön işleme: Otomatik eğiklik tespiti, düzeltme ve ışık normalizasyonu
            string finalPhysicalPath = DocumentPreprocessingService.PreprocessAndSave(rawFilePath, uploadDir, prefix);
            if (!string.Equals(Path.GetFullPath(rawFilePath), Path.GetFullPath(finalPhysicalPath), StringComparison.OrdinalIgnoreCase))
            {
                try { System.IO.File.Delete(rawFilePath); } catch { }
            }
            string finalFileName = Path.GetFileName(finalPhysicalPath);

            return UploadStorage.ToUploadsVirtualPath("Inspections", finalFileName);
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
            var refDoc = _referenceDocumentService.GetByIdWithRegions(referenceDocumentId);
            if (refDoc == null)
                throw new UnauthorizedAccessException("Referans belge bulunamadı.");
            if (!CanViewRefDoc(refDoc))
                throw new UnauthorizedAccessException("Referans belgeye erişim yetkiniz yok.");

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
            bool canUseWatermark = User.IsInRole(AppRoles.Admin) || User.IsInRole(AppRoles.Teacher);
            bool applyWatermark = canUseWatermark && Session != null && Session["ShowWatermarkOnImages"] != null && (bool)Session["ShowWatermarkOnImages"];

            var bytes = applyWatermark
                ? ProtectedReferenceImageService.BuildWatermarkedJpeg(
                    physicalPath,
                    GetWatermarkUserLabel(),
                    documentLabel,
                    layerLabel)
                : ProtectedReferenceImageService.BuildCleanJpeg(physicalPath);

            return "data:image/jpeg;base64," + Convert.ToBase64String(bytes);
        }

        private static string BuildSubmittedImageToken(int inspectionId, string layer)
        {
            return "sub:" + inspectionId + ":" + NormalizeReferenceLayer(layer);
        }

        private string BuildSubmittedImageBase64(string token)
        {
            var parts = (token ?? string.Empty).Split(':');
            int inspectionId;
            if (parts.Length != 3 || !int.TryParse(parts[1], out inspectionId))
                throw new UnauthorizedAccessException("Geçersiz incelenen belge görsel belirteci.");

            var inspection = _inspectionService.GetById(inspectionId);
            if (inspection == null || !CanAccessInspection(inspection))
                throw new UnauthorizedAccessException("İncelenen belgeye erişim yetkiniz yok.");

            var layer = NormalizeReferenceLayer(parts[2]);
            string virtualPath;
            switch (layer)
            {
                case "uv": virtualPath = inspection.SubmittedUvImagePath; break;
                case "ir": virtualPath = inspection.SubmittedIrImagePath; break;
                case "watermark": virtualPath = inspection.SubmittedWatermarkImagePath; break;
                case "micro": virtualPath = inspection.SubmittedMicroPrintImagePath; break;
                default: virtualPath = inspection.SubmittedImagePath; break;
            }

            var physicalPath = MapVirtualToPhysicalSafe(virtualPath);
            if (string.IsNullOrWhiteSpace(physicalPath) || !System.IO.File.Exists(physicalPath))
                throw new FileNotFoundException("İncelenen belge görseli bulunamadı.");

            ApplyProtectedImageHeaders();
            return BuildWorkstationImageDataUrl(physicalPath);
        }

        private static string NormalizeReferenceLayer(string layer)
        {
            var l = (layer ?? string.Empty).Trim().ToLowerInvariant();
            if (l.StartsWith("extra_")) return l;
            switch (l)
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

            var norm = NormalizeReferenceLayer(layer);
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
            var norm = NormalizeReferenceLayer(layer);
            switch (norm)
            {
                case "uv": return "UV";
                case "ir": return "IR";
                case "watermark": return "Filigran";
                case "micro": return "Mikrobaski";
                case "vis": return "VIS";
                default:
                    return norm.StartsWith("extra_") ? "Ek Katman" : "VIS";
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
