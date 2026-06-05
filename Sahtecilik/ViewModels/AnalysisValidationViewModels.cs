using System.Collections.Generic;

namespace Sahtecilik.ViewModels
{
    public enum ValidationExpectedLabel
    {
        Authentic,
        Forged,
        Inconclusive
    }

    public enum ValidationOutcomeType
    {
        TruePositive,
        TrueNegative,
        FalsePositive,
        FalseNegative,
        Inconclusive,
        Skipped,
        Error
    }

    public class AnalysisValidationCaseResult
    {
        public int InspectionId { get; set; }
        public string DocumentLabel { get; set; }
        public string OperatorName { get; set; }
        public string InspectedAtText { get; set; }
        public ValidationExpectedLabel Expected { get; set; }
        public ValidationExpectedLabel Predicted { get; set; }
        public ValidationOutcomeType Outcome { get; set; }
        public double Score { get; set; }
        public string Verdict { get; set; }
        public string BadgeClass { get; set; }
        public string Error { get; set; }
        public bool IncludedInBinaryMetrics { get; set; }
    }

    public class AnalysisValidationDashboardViewModel
    {
        public double AuthenticThreshold { get; set; }
        public double SuspiciousThreshold { get; set; }
        public int TotalCases { get; set; }
        public int LabeledCases { get; set; }
        public int BinaryEvaluatedCases { get; set; }
        public int TruePositive { get; set; }
        public int TrueNegative { get; set; }
        public int FalsePositive { get; set; }
        public int FalseNegative { get; set; }
        public int Inconclusive { get; set; }
        public int ErrorCount { get; set; }
        public List<AnalysisValidationCaseResult> Cases { get; set; } = new List<AnalysisValidationCaseResult>();

        public double Accuracy =>
            BinaryEvaluatedCases > 0 ? (TruePositive + TrueNegative) * 100.0 / BinaryEvaluatedCases : 0;

        public double Precision =>
            (TruePositive + FalsePositive) > 0 ? TruePositive * 100.0 / (TruePositive + FalsePositive) : 0;

        public double Recall =>
            (TruePositive + FalseNegative) > 0 ? TruePositive * 100.0 / (TruePositive + FalseNegative) : 0;

        public double FalsePositiveRate =>
            (FalsePositive + TrueNegative) > 0 ? FalsePositive * 100.0 / (FalsePositive + TrueNegative) : 0;

        public double FalseNegativeRate =>
            (FalseNegative + TruePositive) > 0 ? FalseNegative * 100.0 / (FalseNegative + TruePositive) : 0;
    }
}
