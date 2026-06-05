using System;
using System.Collections.Generic;
using System.Linq;
using Sahtecilik.Models;
using Sahtecilik.ViewModels;

namespace Sahtecilik.Services
{
    public class AnalysisValidationService
    {
        public AnalysisValidationDashboardViewModel Evaluate(
            IEnumerable<InspectionCase> inspections,
            Func<string, string> mapVirtualToPhysical,
            double authenticThreshold = 80,
            double suspiciousThreshold = 55)
        {
            var vm = new AnalysisValidationDashboardViewModel
            {
                AuthenticThreshold = authenticThreshold,
                SuspiciousThreshold = suspiciousThreshold
            };

            var list = (inspections ?? Enumerable.Empty<InspectionCase>()).ToList();
            vm.TotalCases = list.Count;

            foreach (var inspection in list.Where(i => i.Decision.HasValue))
            {
                vm.LabeledCases++;
                var row = EvaluateOne(inspection, mapVirtualToPhysical, authenticThreshold, suspiciousThreshold);
                vm.Cases.Add(row);
                AddToMetrics(vm, row);
            }

            return vm;
        }

        private AnalysisValidationCaseResult EvaluateOne(
            InspectionCase inspection,
            Func<string, string> mapVirtualToPhysical,
            double authenticThreshold,
            double suspiciousThreshold)
        {
            var row = new AnalysisValidationCaseResult
            {
                InspectionId = inspection.Id,
                DocumentLabel = inspection.ReferenceDocument != null
                    ? inspection.ReferenceDocument.DocumentType + " - " + inspection.ReferenceDocument.Country
                    : "Referans belge",
                OperatorName = inspection.OperatorName,
                InspectedAtText = inspection.InspectedAt.ToString("dd.MM.yyyy HH:mm"),
                Expected = MapExpected(inspection.Decision),
                Predicted = ValidationExpectedLabel.Inconclusive,
                Outcome = ValidationOutcomeType.Skipped,
                BadgeClass = "secondary"
            };

            if (row.Expected == ValidationExpectedLabel.Inconclusive)
            {
                row.Outcome = ValidationOutcomeType.Inconclusive;
                row.Verdict = "Operatör kararı manuel inceleme; binary doğruluk metriğine alınmadı.";
                return row;
            }

            try
            {
                var refDoc = inspection.ReferenceDocument;
                if (refDoc == null)
                {
                    row.Outcome = ValidationOutcomeType.Error;
                    row.Error = "Referans belge bulunamadı.";
                    return row;
                }

                var forensicSvc = new ForensicAnalysisService();
                var report = forensicSvc.BuildFullReport(
                    mapVirtualToPhysical(refDoc.VisibleImagePath),
                    mapVirtualToPhysical(refDoc.UvImagePath),
                    mapVirtualToPhysical(refDoc.IrImagePath),
                    mapVirtualToPhysical(inspection.SubmittedImagePath),
                    mapVirtualToPhysical(inspection.SubmittedUvImagePath),
                    mapVirtualToPhysical(inspection.SubmittedIrImagePath),
                    refDoc.Regions ?? Enumerable.Empty<DocumentRegion>(),
                    mapVirtualToPhysical(refDoc.WatermarkImagePath),
                    mapVirtualToPhysical(inspection.SubmittedWatermarkImagePath),
                    mapVirtualToPhysical(refDoc.MicroPrintImagePath),
                    mapVirtualToPhysical(inspection.SubmittedMicroPrintImagePath),
                    inspection.Id);

                row.Score = report.CombinedOverallScore;
                row.Verdict = report.CombinedVerdict;
                row.Predicted = Predict(row.Score, authenticThreshold, suspiciousThreshold);
                row.Outcome = DetermineOutcome(row.Expected, row.Predicted);
                row.IncludedInBinaryMetrics = row.Outcome == ValidationOutcomeType.TruePositive
                    || row.Outcome == ValidationOutcomeType.TrueNegative
                    || row.Outcome == ValidationOutcomeType.FalsePositive
                    || row.Outcome == ValidationOutcomeType.FalseNegative;
                row.BadgeClass = OutcomeBadge(row.Outcome);
                return row;
            }
            catch (Exception ex)
            {
                row.Outcome = ValidationOutcomeType.Error;
                row.Error = ex.Message;
                row.BadgeClass = "danger";
                return row;
            }
        }

        private static ValidationExpectedLabel MapExpected(InspectionDecision? decision)
        {
            if (decision == InspectionDecision.Approved)
                return ValidationExpectedLabel.Authentic;
            if (decision == InspectionDecision.Suspicious)
                return ValidationExpectedLabel.Forged;
            return ValidationExpectedLabel.Inconclusive;
        }

        private static ValidationExpectedLabel Predict(double score, double authenticThreshold, double suspiciousThreshold)
        {
            if (score >= authenticThreshold)
                return ValidationExpectedLabel.Authentic;
            if (score < suspiciousThreshold)
                return ValidationExpectedLabel.Forged;
            return ValidationExpectedLabel.Inconclusive;
        }

        private static ValidationOutcomeType DetermineOutcome(ValidationExpectedLabel expected, ValidationExpectedLabel predicted)
        {
            if (predicted == ValidationExpectedLabel.Inconclusive)
                return ValidationOutcomeType.Inconclusive;
            if (expected == ValidationExpectedLabel.Forged && predicted == ValidationExpectedLabel.Forged)
                return ValidationOutcomeType.TruePositive;
            if (expected == ValidationExpectedLabel.Authentic && predicted == ValidationExpectedLabel.Authentic)
                return ValidationOutcomeType.TrueNegative;
            if (expected == ValidationExpectedLabel.Authentic && predicted == ValidationExpectedLabel.Forged)
                return ValidationOutcomeType.FalsePositive;
            if (expected == ValidationExpectedLabel.Forged && predicted == ValidationExpectedLabel.Authentic)
                return ValidationOutcomeType.FalseNegative;
            return ValidationOutcomeType.Skipped;
        }

        private static void AddToMetrics(AnalysisValidationDashboardViewModel vm, AnalysisValidationCaseResult row)
        {
            switch (row.Outcome)
            {
                case ValidationOutcomeType.TruePositive:
                    vm.TruePositive++;
                    vm.BinaryEvaluatedCases++;
                    break;
                case ValidationOutcomeType.TrueNegative:
                    vm.TrueNegative++;
                    vm.BinaryEvaluatedCases++;
                    break;
                case ValidationOutcomeType.FalsePositive:
                    vm.FalsePositive++;
                    vm.BinaryEvaluatedCases++;
                    break;
                case ValidationOutcomeType.FalseNegative:
                    vm.FalseNegative++;
                    vm.BinaryEvaluatedCases++;
                    break;
                case ValidationOutcomeType.Inconclusive:
                    vm.Inconclusive++;
                    break;
                case ValidationOutcomeType.Error:
                    vm.ErrorCount++;
                    break;
            }
        }

        private static string OutcomeBadge(ValidationOutcomeType outcome)
        {
            switch (outcome)
            {
                case ValidationOutcomeType.TruePositive:
                case ValidationOutcomeType.TrueNegative:
                    return "success";
                case ValidationOutcomeType.FalsePositive:
                case ValidationOutcomeType.FalseNegative:
                case ValidationOutcomeType.Error:
                    return "danger";
                case ValidationOutcomeType.Inconclusive:
                    return "warning";
                default:
                    return "secondary";
            }
        }
    }
}
