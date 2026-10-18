class SecurityTerm {
  final String id;
  final String title;
  final String category;
  final String description;
  final String howToInspect;
  final String forgeryIndicators;
  final String layer; // 'vis', 'uv', 'ir', 'micro'

  const SecurityTerm({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    required this.howToInspect,
    required this.forgeryIndicators,
    required this.layer,
  });
}
