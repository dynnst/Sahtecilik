using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using Sahtecilik.Models;

namespace Sahtecilik.Services
{
    public sealed class DocumentSecurityTermAnalysisRequest
    {
        public string TermId { get; set; }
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
        public double ScorePercent { get; set; }
        public string BadgeClass { get; set; }
        public List<ForensicTechniqueResult> Techniques { get; set; } = new List<ForensicTechniqueResult>();
    }

    public class DocumentSecurityTermAnalysisService
    {
        public DocumentSecurityTermAnalysisResult Analyze(DocumentSecurityTermAnalysisRequest request)
        {
            var term = DocumentSecurityGlossary.Find(request?.TermId);
            if (term == null)
            {
                return new DocumentSecurityTermAnalysisResult
                {
                    Success = false,
                    Message = "Güvenlik terimi bulunamadı."
                };
            }

            var selected = SelectLayer(term, request);
            var result = new DocumentSecurityTermAnalysisResult
            {
                Term = term,
                Success = true,
                Layer = selected.Layer
            };

            if (!PathsOk(selected.RefPath, selected.SubPath))
            {
                result.Available = false;
                result.ScorePercent = 0;
                result.BadgeClass = "secondary";
                result.Message = $"{term.TitleTr} için gerekli görüntü katmanı yüklü değil: {string.Join(", ", term.RequiredLayers ?? new string[0])}.";
                return result;
            }

            var channel = selected.Layer == "uv" ? ImageChannel.UV
                : selected.Layer == "ir" ? ImageChannel.IR
                : ImageChannel.Visible;

            result.Techniques = ForensicAnalysisEngine.AnalyzePair(selected.RefPath, selected.SubPath, channel);
            result.Techniques = FilterForProfile(term.AnalysisProfile, result.Techniques).ToList();
            if (!result.Techniques.Any())
                result.Techniques = ForensicAnalysisEngine.AnalyzePair(selected.RefPath, selected.SubPath, channel);

            AddTermFinding(term, result.Techniques);

            result.Available = true;
            result.ScorePercent = result.Techniques.Any()
                ? Math.Round(result.Techniques.Average(t => t.ScorePercent), 1)
                : 0;
            result.BadgeClass = result.ScorePercent >= 80 ? "success"
                : result.ScorePercent >= 55 ? "warning"
                : "danger";
            result.Message = result.ScorePercent >= 80 ? "Görüntü tabanlı analiz referansla uyumlu."
                : result.ScorePercent >= 55 ? "Görüntü tabanlı analizde şüpheli sapmalar var."
                : "Görüntü tabanlı analizde yüksek sapma var.";
            return result;
        }

        private static void AddTermFinding(DocumentSecurityGlossary.Entry term, List<ForensicTechniqueResult> techniques)
        {
            if (term == null || techniques == null || !techniques.Any()) return;
            techniques[0].Findings.Insert(0, "Beklenen: " + term.ExpectedObservationTr);
            if (techniques.Any(t => t.ScorePercent < 80))
                techniques[0].Findings.Add("Risk yorumu: " + term.ForgeryIndicatorsTr);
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
                    return list.Where(t => IsOneOf(t.TechniqueId, "IR_ABSORPTION", "COLOR_HISTOGRAM", "STRUCTURAL_SSIM", "EDGE_GRADIENT"));
                case "uv":
                    return list.Where(t => IsOneOf(t.TechniqueId, "UV_FLUORESCENCE", "COLOR_HISTOGRAM", "STRUCTURAL_SSIM", "EDGE_GRADIENT"));
                default:
                    return list.Take(4);
            }
        }

        private static bool IsOneOf(string value, params string[] expected)
        {
            return expected.Any(x => string.Equals(value, x, StringComparison.OrdinalIgnoreCase));
        }

        private static LayerSelection SelectLayer(DocumentSecurityGlossary.Entry term, DocumentSecurityTermAnalysisRequest request)
        {
            var layers = term.RequiredLayers ?? new string[0];
            if (layers.Contains("watermark"))
                return new LayerSelection("watermark", request.RefWatermark, request.SubWatermark);
            if (layers.Contains("micro"))
                return new LayerSelection("micro", request.RefMicro, request.SubMicro);
            if (layers.Contains("uv"))
                return new LayerSelection("uv", request.RefUv, request.SubUv);
            if (layers.Contains("ir"))
                return new LayerSelection("ir", request.RefIr, request.SubIr);
            return new LayerSelection("vis", request.RefVis, request.SubVis);
        }

        private static bool PathsOk(string refPath, string subPath)
        {
            return !string.IsNullOrEmpty(refPath) && !string.IsNullOrEmpty(subPath)
                && File.Exists(refPath) && File.Exists(subPath);
        }

        private sealed class LayerSelection
        {
            public LayerSelection(string layer, string refPath, string subPath)
            {
                Layer = layer;
                RefPath = refPath;
                SubPath = subPath;
            }

            public string Layer { get; }
            public string RefPath { get; }
            public string SubPath { get; }
        }
    }
}
