using System;
using System.Collections.Generic;
using System.Linq;
using Sahtecilik.Models;

namespace Sahtecilik.Services
{
    public static class ForensicProfessionalAssessmentService
    {
        public static ForensicProfessionalAssessment Build(ComprehensiveForensicReport report)
        {
            var assessment = new ForensicProfessionalAssessment();
            if (report == null)
            {
                assessment.RiskClass = "Analiz Yok";
                assessment.RiskBadgeClass = "secondary";
                assessment.ExecutiveSummary = "Adli degerlendirme uretilemedi.";
                assessment.ConfidencePercent = 0;
                assessment.RecommendedActions.Add("Gerekli referans ve incelenen belge gorsellerini yukleyip analizi yeniden calistirin.");
                return assessment;
            }

            var allTechniques = GetAllTechniques(report).ToList();
            var critical = allTechniques.Where(t => t.ScorePercent < 55).OrderBy(t => t.ScorePercent).ToList();
            var warnings = allTechniques.Where(t => t.ScorePercent >= 55 && t.ScorePercent < 80).OrderBy(t => t.ScorePercent).ToList();
            var priorityCritical = report.PriorityTechniques.Where(t => t.ScorePercent < 55).OrderBy(t => t.ScorePercent).ToList();
            var score = report.CombinedOverallScore;

            assessment.ConfidencePercent = CalculateConfidence(report, allTechniques.Count);
            assessment.RiskClass = score >= 80 && !priorityCritical.Any()
                ? "Dusuk Risk"
                : score >= 55 && critical.Count <= 2
                    ? "Kontrollu Inceleme"
                    : "Yuksek Risk";
            assessment.RiskBadgeClass = assessment.RiskClass == "Dusuk Risk"
                ? "success"
                : assessment.RiskClass == "Kontrollu Inceleme" ? "warning text-dark" : "danger";

            if (report.Geometry != null && !report.Geometry.IsValid)
            {
                assessment.RiskClass = "Analiz Tamamlanamadi";
                assessment.RiskBadgeClass = "secondary";
                assessment.ExecutiveSummary = "Referans ve incelenen belge gorselleri zorunlu geometri/katman kosullarini saglamadigi icin guvenilir karar uretilemedi.";
                foreach (var err in report.Geometry.Errors ?? Enumerable.Empty<string>())
                    assessment.CriticalFindings.Add(err);
                assessment.RecommendedActions.Add("Eksik veya uyumsuz katmanlari ayni belge yuzeyi ve mumkunse ayni DPI ile yeniden yukleyin.");
                assessment.RecommendedActions.Add("Yeni yukleme sonrasi tam sayfa ve bolge analizlerini yeniden calistirin.");
                return assessment;
            }

            assessment.ExecutiveSummary = BuildSummary(report, critical.Count, warnings.Count, priorityCritical.Count);

            foreach (var item in priorityCritical.Take(4))
                assessment.CriticalFindings.Add($"{item.Title}: %{item.ScorePercent:F1} - {FirstFinding(item)}");

            foreach (var item in critical.Where(t => !priorityCritical.Contains(t)).Take(4))
                assessment.CriticalFindings.Add($"{item.Title}: %{item.ScorePercent:F1} - {FirstFinding(item)}");

            if (!assessment.CriticalFindings.Any())
            {
                foreach (var item in warnings.Take(3))
                    assessment.CriticalFindings.Add($"{item.Title}: %{item.ScorePercent:F1} - {FirstFinding(item)}");
            }

            AddEvidenceNotes(report, assessment, allTechniques.Count, critical.Count, warnings.Count);
            AddRecommendedActions(report, assessment, critical, priorityCritical, warnings);

            return assessment;
        }

        private static IEnumerable<ForensicTechniqueResult> GetAllTechniques(ComprehensiveForensicReport report)
        {
            return (report.ForensicByChannel ?? new List<ChannelForensicBundle>())
                .SelectMany(c => c.Techniques ?? new List<ForensicTechniqueResult>())
                .Concat(report.SemanticTechniques ?? new List<ForensicTechniqueResult>())
                .Concat(report.PriorityTechniques ?? new List<ForensicTechniqueResult>());
        }

        private static double CalculateConfidence(ComprehensiveForensicReport report, int techniqueCount)
        {
            double confidence = 35;
            var availableChannels = (report.ForensicByChannel ?? new List<ChannelForensicBundle>())
                .Count(c => c.Available && c.Techniques.Any());

            confidence += Math.Min(30, availableChannels * 10);
            confidence += Math.Min(20, techniqueCount * 1.2);
            if (report.SemanticTechniques != null && report.SemanticTechniques.Any()) confidence += 8;
            if (report.PriorityTechniques != null && report.PriorityTechniques.Any()) confidence += 7;
            if (report.Geometry != null && report.Geometry.AutoAligned) confidence -= 8;

            return Math.Round(Math.Max(0, Math.Min(100, confidence)), 1);
        }

        private static string BuildSummary(ComprehensiveForensicReport report, int criticalCount, int warningCount, int priorityCriticalCount)
        {
            if (report.CombinedOverallScore >= 80 && criticalCount == 0)
                return "Coklu kanal ve adli teknikler belge ile referans arasinda guclu uyum gostermektedir. Nihai karar operatorun fiziksel belge kontroluyle tamamlanmalidir.";

            if (priorityCriticalCount > 0)
                return "Oncelikli guvenlik unsurlarindan en az birinde yuksek sapma vardir. Filigran, mikrobaski, guvenlik ipligi veya ozel katman kontrolleri fiziksel inceleme ile dogrulanmalidir.";

            if (report.CombinedOverallScore >= 55)
                return "Belge genelinde kismi uyum bulunmakla birlikte bazi tekniklerde sapma tespit edilmistir. Karar oncesi ROI ve UV/IR odakli ikinci kontrol onerilir.";

            return "Coklu tekniklerde belirgin sapma vardir. Belge sahtecilik veya tahrifat acisindan yuksek riskli sinifa alinmalidir.";
        }

        private static void AddEvidenceNotes(ComprehensiveForensicReport report, ForensicProfessionalAssessment assessment, int total, int critical, int warnings)
        {
            assessment.EvidenceNotes.Add($"Toplam teknik bulgu: {total}; kritik sapma: {critical}; izleme gerektiren bulgu: {warnings}.");
            assessment.EvidenceNotes.Add($"Birlesik skor: %{report.CombinedOverallScore:F1}; adli harman skor: %{report.BlendedForensicScore:F1}.");

            var channels = (report.ForensicByChannel ?? new List<ChannelForensicBundle>())
                .Where(c => c.Available)
                .Select(c => c.Channel.ToString())
                .ToList();
            assessment.EvidenceNotes.Add(channels.Any()
                ? "Kullanilan katmanlar: " + string.Join(", ", channels) + "."
                : "Piksel tabanli kanal analizi icin yeterli katman bulunamadi.");

            if (report.Geometry != null && report.Geometry.AutoAligned)
                assessment.EvidenceNotes.Add("Gorseller otomatik hizalanarak analiz edilmistir; sonuclar fiziksel olcu/DPI kontroluyle desteklenmelidir.");
        }

        private static void AddRecommendedActions(
            ComprehensiveForensicReport report,
            ForensicProfessionalAssessment assessment,
            IList<ForensicTechniqueResult> critical,
            IList<ForensicTechniqueResult> priorityCritical,
            IList<ForensicTechniqueResult> warnings)
        {
            if (priorityCritical.Any())
                assessment.RecommendedActions.Add("Oncelikli guvenlik unsurlarini fiziksel belge uzerinde buyutec, UV ve IR altinda tekrar kontrol edin.");

            if (critical.Any(t => ContainsAny(t, "MRZ", "TEXT", "LINE")))
                assessment.RecommendedActions.Add("MRZ ve kisisel veri alanlarini karakter bazinda kontrol edin; kontrol basamagi dogrulamasini calistirin.");

            if (critical.Any(t => ContainsAny(t, "UV", "IR")))
                assessment.RecommendedActions.Add("UV/IR cekimini ayni aci ve mesafede tekrarlayin; floresan ve IR emilim farklarini referansla yan yana degerlendirin.");

            if (critical.Any(t => ContainsAny(t, "PHOTO", "PORTRAIT", "LAMINATION")))
                assessment.RecommendedActions.Add("Fotograf, laminasyon kenari ve portre cevresinde kesme/yapistirma veya yeniden laminasyon izlerini kontrol edin.");

            if (report.CombinedOverallScore < 55)
                assessment.RecommendedActions.Add("Belgeyi ikinci uzman incelemesine gonderin ve raporu karar oncesi amir onayina cikarin.");
            else if (warnings.Any())
                assessment.RecommendedActions.Add("Uyari veren bolgeler icin ROI analizi alin ve operator notunu rapora ekleyin.");
            else
                assessment.RecommendedActions.Add("Standart fiziksel kontrol tamamlandiktan sonra belgeyi dusuk riskli olarak sonuclandirin.");
        }

        private static bool ContainsAny(ForensicTechniqueResult result, params string[] needles)
        {
            var haystack = ((result.TechniqueId ?? "") + " " + (result.Title ?? "") + " " + (result.Description ?? "")).ToUpperInvariant();
            return needles.Any(n => haystack.Contains(n.ToUpperInvariant()));
        }

        private static string FirstFinding(ForensicTechniqueResult result)
        {
            return result.Findings != null && result.Findings.Any()
                ? result.Findings.First()
                : "Detay bulgusu yok.";
        }
    }
}
