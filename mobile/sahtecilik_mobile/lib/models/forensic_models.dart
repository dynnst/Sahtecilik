class ForensicAnalysisReport {
  final double overallScore;
  final String verdict; // 'Approved', 'Suspicious', 'Rejected'
  final String verdictTitle;
  final String verdictSummary;
  final String badgeColor; // 'green', 'yellow', 'red'
  final double sharpnessScore;
  final double contrastScore;
  final double uvLuminescenceScore;
  final double patternIntegrityScore;
  final double ditherNoiseScore;
  final List<String> findings;
  final String? imagePath;
  final DateTime analyzedAt;
  final String source; // 'OnDevice' or 'Server'

  ForensicAnalysisReport({
    required this.overallScore,
    required this.verdict,
    required this.verdictTitle,
    required this.verdictSummary,
    required this.badgeColor,
    required this.sharpnessScore,
    required this.contrastScore,
    required this.uvLuminescenceScore,
    required this.patternIntegrityScore,
    required this.ditherNoiseScore,
    required this.findings,
    this.imagePath,
    required this.analyzedAt,
    this.source = 'OnDevice',
  });
}
