class MrzCheckItem {
  final String name;
  final String sourceValue;
  final String expected;
  final String actual;
  final bool isValid;
  final String detail;

  MrzCheckItem({
    required this.name,
    required this.sourceValue,
    required this.expected,
    required this.actual,
    required this.isValid,
    required this.detail,
  });
}

class MrzValidationResult {
  final bool isValid;
  final double scorePercent;
  final String checkType;
  final String title;
  final String statusLabel;
  final String badgeColor; // 'green', 'yellow', 'red'
  final List<MrzCheckItem> checks;
  final List<String> findings;
  final String? documentNumber;
  final String? birthDate;
  final String? expiryDate;
  final String? country;
  final String? documentType;
  final String? personalNumber;

  MrzValidationResult({
    required this.isValid,
    required this.scorePercent,
    required this.checkType,
    required this.title,
    required this.statusLabel,
    required this.badgeColor,
    required this.checks,
    required this.findings,
    this.documentNumber,
    this.birthDate,
    this.expiryDate,
    this.country,
    this.documentType,
    this.personalNumber,
  });
}
