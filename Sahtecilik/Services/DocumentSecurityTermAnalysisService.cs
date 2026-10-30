using System;
using System.Collections.Generic;
using System.Drawing;
using System.IO;
using System.Linq;
using Sahtecilik.Models;

namespace Sahtecilik.Services
{
    public sealed class DocumentSecurityTermAnalysisRequest
    {
        public string TermId { get; set; }
        public string PreferredLayer { get; set; }
        public string RefVis { get; set; }
        public string SubVis { get; set; }
        public string RefUv { get; set; }
        public string SubUv { get; set; }
        public string RefIr { get; set; }
        public string SubIr { get; set; }
        public string RefWatermark { get; set; }
        public string SubWatermark { get; set; }
        public string RefMicro { get; set; }
        public string SubMicro { get; set; }
    }

    public sealed class DocumentSecurityTermAnalysisResult
    {
        public DocumentSecurityGlossary.Entry Term { get; set; }
        public bool Success { get; set; }
        public bool Available { get; set; }
        public string Message { get; set; }
        public string Layer { get; set; }
        public bool IsFallbackLayer { get; set; }
        public string FallbackNote { get; set; }
        public double ScorePercent { get; set; }
        public string BadgeClass { get; set; }
        public string StatusLabel { get; set; }
        public List<ForensicTechniqueResult> Techniques { get; set; } = new List<ForensicTechniqueResult>();
    }

    public class DocumentSecurityTermAnalysisService
    {
        public DocumentSecurityTermAnalysisResult Analyze(DocumentSecurityTermAnalysisRequest request)
        {
            if (request == null || string.IsNullOrWhiteSpace(request.TermId))
            {
                return new DocumentSecurityTermAnalysisResult
                {
                    Success = false,
                    Message = "Analiz edilecek güvenlik terimi belirtilmedi."
                };
            }

            var term = DocumentSecurityGlossary.Find(request.TermId);
            if (term == null)
            {
                return new DocumentSecurityTermAnalysisResult
                {
                    Success = false,
                    Message = $"'{request.TermId}' tanımlı güvenlik terimi bulunamadı."
                };
            }

            var selected = ResolveOptimalLayer(term, request);
            var result = new DocumentSecurityTermAnalysisResult
            {
                Term = term,
                Success = true,
                Layer = selected.Layer,
                IsFallbackLayer = selected.IsFallback,
                FallbackNote = selected.FallbackNote
            };

            if (!selected.IsAvailable)
            {
                result.Available = false;
                result.ScorePercent = 0;
                result.BadgeClass = "secondary";
                result.StatusLabel = "Katman Eksik";
                result.Message = $"{term.TitleTr} için gerekli görüntü katmanı yüklü değil ({string.Join(", ", term.RequiredLayers ?? new string[0])}). Lütfen inceleme dosyasına ilgili spektral görüntüyü ekleyiniz.";
                return result;
            }

            try
            {
                var channel = selected.Layer == "uv" ? ImageChannel.UV
                    : selected.Layer == "ir" ? ImageChannel.IR
                    : ImageChannel.Visible;

                var techniques = new List<ForensicTechniqueResult>();

                // 1. Öncelikli adli teknikler (Faz-1 domain algoritmaları)
                AddSpecializedTechniques(term, request, selected, techniques);

                // 2. Genel adli filtreler (ForensicAnalysisEngine)
                var engineTechniques = ForensicAnalysisEngine.AnalyzePair(selected.RefPath, selected.SubPath, channel);
                var filteredEngine = FilterForProfile(term.AnalysisProfile, engineTechniques).ToList();
                if (!filteredEngine.Any())
                    filteredEngine = engineTechniques.Take(4).ToList();

                foreach (var tech in filteredEngine)
                {
                    if (!techniques.Any(t => string.Equals(t.TechniqueId, tech.TechniqueId, StringComparison.OrdinalIgnoreCase)))
                    {
                        techniques.Add(tech);
                    }
                }

                if (!techniques.Any())
                {
                    techniques.AddRange(engineTechniques.Take(4));
                }

                // Terim beklenti ve risk açıklamalarını ilk tekniğe veya genel rapora bağla
                AddTermFinding(term, techniques, selected.IsFallback, selected.FallbackNote);

                result.Techniques = techniques;
                result.Available = true;

                // Ağırlıklı veya ortalama skor hesabı
                result.ScorePercent = techniques.Any()
                    ? Math.Round(techniques.Average(t => Math.Max(0, Math.Min(100, t.ScorePercent))), 1)
                    : 0;

                result.BadgeClass = result.ScorePercent >= 80 ? "success"
                    : result.ScorePercent >= 55 ? "warning"
                    : "danger";

                result.StatusLabel = result.ScorePercent >= 80 ? "Referansla Uyumlu"
                    : result.ScorePercent >= 55 ? "Şüpheli Sapma"
                    : "Kritik Sapma";

                if (result.ScorePercent >= 80)
                    result.Message = "Görüntü tabanlı adli analiz referans standartlarıyla uyumlu.";
                else if (result.ScorePercent >= 55)
                    result.Message = "Görüntü tabanlı adli analizde şüpheli sapmalar ve tolerans dışı desenler tespit edildi.";
                else
                    result.Message = "Görüntü tabanlı adli analizde kritik sapma ve potansiyel tahrifat riski tespit edildi.";

                if (selected.IsFallback && !string.IsNullOrEmpty(selected.FallbackNote))
                {
                    result.Message += " (" + selected.FallbackNote + ")";
                }

                return result;
            }
            catch (Exception ex)
            {
                return new DocumentSecurityTermAnalysisResult
                {
                    Term = term,
                    Success = false,
                    Available = false,
                    Message = "Analiz yürütülürken hata oluştu: " + ex.Message
                };
            }
        }

        private static void AddSpecializedTechniques(
            DocumentSecurityGlossary.Entry term,
            DocumentSecurityTermAnalysisRequest request,
            LayerSelection selected,
            List<ForensicTechniqueResult> techniques)
        {
            var id = term.TechniqueId ?? "";
            var profile = (term.AnalysisProfile ?? "").ToLowerInvariant();

            // Filigran
            if (id == "DOC_WATERMARK" || id == "COURSE_WATERMARK_FORGERY" || profile == "watermark")
            {
                if (PriorityDocumentForensics.PathsOk(request.RefWatermark, request.SubWatermark))
                {
                    using (var r = PriorityDocumentForensics.Load(request.RefWatermark))
                    using (var s = PriorityDocumentForensics.Load(request.SubWatermark))
                    {
                        if (r != null && s != null)
                            techniques.Add(PriorityDocumentForensics.AnalyzeWatermarkLayer(r, s));
                    }
                }
            }

            // Mikrobaskı
            if (id == "DOC_MICROPRINT" || profile == "micro")
            {
                if (PriorityDocumentForensics.PathsOk(request.RefMicro, request.SubMicro))
                {
                    using (var r = PriorityDocumentForensics.Load(request.RefMicro))
                    using (var s = PriorityDocumentForensics.Load(request.SubMicro))
                    {
                        if (r != null && s != null)
                            techniques.Add(PriorityDocumentForensics.AnalyzeMicroprintLayer(r, s));
                    }
                }
            }

            // Hologram / Kinegram / DOVID
            if (id == "DOC_HOLOGRAM" || id == "COURSE_DOVID_KINEGRAM" || id == "DOC_DID" || id == "DOC_FLOATING_IMAGE" || profile == "hologram")
            {
                if (PriorityDocumentForensics.PathsOk(request.RefVis, request.SubVis))
                {
                    using (var r = PriorityDocumentForensics.Load(request.RefVis))
                    using (var s = PriorityDocumentForensics.Load(request.SubVis))
                    {
                        if (r != null && s != null)
                            techniques.Add(PriorityDocumentForensics.AnalyzeHologramProxy(r, s));
                    }
                }
            }

            // OVI (Optik Değişken Mürekkep)
            if (id == "DOC_OVI" || id == "DOC_OVMI" || profile == "ovi")
            {
                if (PriorityDocumentForensics.PathsOk(request.RefVis, request.SubVis) && PriorityDocumentForensics.PathsOk(request.RefUv, request.SubUv))
                {
                    using (var rv = PriorityDocumentForensics.Load(request.RefVis))
                    using (var sv = PriorityDocumentForensics.Load(request.SubVis))
                    using (var ru = PriorityDocumentForensics.Load(request.RefUv))
                    using (var su = PriorityDocumentForensics.Load(request.SubUv))
                    {
                        if (rv != null && sv != null && ru != null && su != null)
                            techniques.Add(PriorityDocumentForensics.AnalyzeOviProxy(rv, sv, ru, su));
                    }
                }
            }

            // Güvenlik İpliği
            if (id == "DOC_SECURITY_THREAD")
            {
                if (PriorityDocumentForensics.PathsOk(request.RefVis, request.SubVis))
                {
                    using (var r = PriorityDocumentForensics.Load(request.RefVis))
                    using (var s = PriorityDocumentForensics.Load(request.SubVis))
                    {
                        if (r != null && s != null)
                            techniques.Add(RegionSemanticsForensics.RunSecurityThreadPrioritySummary(r, s));
                    }
                }
            }
        }

        private static void AddTermFinding(
            DocumentSecurityGlossary.Entry term,
            List<ForensicTechniqueResult> techniques,
            bool isFallback,
            string fallbackNote)
        {
            if (term == null || techniques == null || !techniques.Any()) return;
            var target = techniques[0];
            if (target.Findings == null) target.Findings = new List<string>();

            target.Findings.Insert(0, "Beklenen Standart: " + term.ExpectedObservationTr);

            if (isFallback && !string.IsNullOrEmpty(fallbackNote))
            {
                target.Findings.Insert(1, "Katman Notu: " + fallbackNote);
            }

            if (techniques.Any(t => t.ScorePercent < 80))
            {
                target.Findings.Add("Risk Göstergesi: " + term.ForgeryIndicatorsTr);
            }
        }

        private static IEnumerable<ForensicTechniqueResult> FilterForProfile(string profile, IEnumerable<ForensicTechniqueResult> techniques)
        {
            var list = (techniques ?? Enumerable.Empty<ForensicTechniqueResult>()).ToList();
            switch ((profile ?? "visual").ToLowerInvariant())
            {
                case "watermark":
                case "micro":
                case "pattern":
                    return list.Where(t => IsOneOf(t.TechniqueId, "STRUCTURAL_SSIM", "EDGE_GRADIENT", "HIGH_FREQ_RESIDUAL", "FINE_PRINT_STRUCTURE", "GRID_ANISOTROPY"));
                case "print":
                case "text":
                case "barcode":
                    return list.Where(t => IsOneOf(t.TechniqueId, "EDGE_GRADIENT", "LAPLACIAN_TEXTURE", "FINE_PRINT_STRUCTURE", "BLOCK_ARTIFACT"));
                case "hologram":
                case "portrait":
                    return list.Where(t => IsOneOf(t.TechniqueId, "COLOR_HISTOGRAM", "STRUCTURAL_SSIM", "EDGE_GRADIENT", "GRID_ANISOTROPY"));
                case "ir":
                    return list.Where(t => IsOneOf(t.TechniqueId, "DOC_IR_METAMERISM", "IR_ABSORPTION", "COLOR_HISTOGRAM", "STRUCTURAL_SSIM", "EDGE_GRADIENT"));
                case "uv":
                    return list.Where(t => IsOneOf(t.TechniqueId, "DOC_UV_DULL_PAPER", "UV_FLUORESCENCE", "COLOR_HISTOGRAM", "STRUCTURAL_SSIM", "EDGE_GRADIENT"));
                default:
                    return list.Take(4);
            }
        }

        private static bool IsOneOf(string value, params string[] expected)
        {
            return expected.Any(x => string.Equals(value, x, StringComparison.OrdinalIgnoreCase));
        }

        private static LayerSelection ResolveOptimalLayer(DocumentSecurityGlossary.Entry term, DocumentSecurityTermAnalysisRequest request)
        {
            var layers = (term.RequiredLayers ?? new string[0]).Select(l => l.ToLowerInvariant().Trim()).ToArray();
            var hasVis = PriorityDocumentForensics.PathsOk(request.RefVis, request.SubVis);
            var hasUv = PriorityDocumentForensics.PathsOk(request.RefUv, request.SubUv);
            var hasIr = PriorityDocumentForensics.PathsOk(request.RefIr, request.SubIr);
            var hasWatermark = PriorityDocumentForensics.PathsOk(request.RefWatermark, request.SubWatermark);
            var hasMicro = PriorityDocumentForensics.PathsOk(request.RefMicro, request.SubMicro);

            // 1. Kullanıcı öncelikli bir katman seçtiyse ve dosya varsa
            if (!string.IsNullOrWhiteSpace(request.PreferredLayer))
            {
                var pref = request.PreferredLayer.ToLowerInvariant().Trim();
                if (pref == "uv" && hasUv) return new LayerSelection("uv", request.RefUv, request.SubUv);
                if (pref == "ir" && hasIr) return new LayerSelection("ir", request.RefIr, request.SubIr);
                if (pref == "watermark" && hasWatermark) return new LayerSelection("watermark", request.RefWatermark, request.SubWatermark);
                if (pref == "micro" && hasMicro) return new LayerSelection("micro", request.RefMicro, request.SubMicro);
                if (pref == "vis" && hasVis) return new LayerSelection("vis", request.RefVis, request.SubVis);
            }

            // 2. Terimin asıl katmanları kontrol edilsin
            if (layers.Contains("watermark") && hasWatermark)
                return new LayerSelection("watermark", request.RefWatermark, request.SubWatermark);

            if (layers.Contains("micro") && hasMicro)
                return new LayerSelection("micro", request.RefMicro, request.SubMicro);

            if (layers.Contains("uv") && hasUv)
                return new LayerSelection("uv", request.RefUv, request.SubUv);

            if (layers.Contains("ir") && hasIr)
                return new LayerSelection("ir", request.RefIr, request.SubIr);

            if (hasVis)
            {
                // Terim mikrobaskı veya filigran istiyor ama özel katman yoksa, VIS üzerinden vekil inceleme yapılabilir
                if (layers.Contains("micro") && !hasMicro)
                    return new LayerSelection("vis", request.RefVis, request.SubVis, isFallback: true,
                        fallbackNote: "Mikrobaskı katmanı bulunmadığından analiz yüksek çözünürlüklü görünür ışık (VIS) üzerinden gerçekleştirildi.");

                if (layers.Contains("watermark") && !hasWatermark)
                    return new LayerSelection("vis", request.RefVis, request.SubVis, isFallback: true,
                        fallbackNote: "Filigran katmanı bulunmadığından analiz görünür ışık (VIS) üzerinden gerçekleştirildi.");

                if (layers.Contains("vis") || !layers.Any())
                    return new LayerSelection("vis", request.RefVis, request.SubVis);
            }

            // Hiçbiri yok veya strictly UV/IR gerektiren terim için UV/IR yok
            return new LayerSelection("none", null, null, isAvailable: false);
        }

        private sealed class LayerSelection
        {
            public LayerSelection(string layer, string refPath, string subPath, bool isAvailable = true, bool isFallback = false, string fallbackNote = null)
            {
                Layer = layer;
                RefPath = refPath;
                SubPath = subPath;
                IsAvailable = isAvailable && !string.IsNullOrEmpty(refPath) && !string.IsNullOrEmpty(subPath);
                IsFallback = isFallback;
                FallbackNote = fallbackNote;
            }

            public string Layer { get; }
            public string RefPath { get; }
            public string SubPath { get; }
            public bool IsAvailable { get; }
            public bool IsFallback { get; }
            public string FallbackNote { get; }
        }
    }
}
