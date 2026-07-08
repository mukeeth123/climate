class Report {
  final String id;
  final String title;
  final DateTime date;
  final String summary;
  final List<String> keyFindings;
  final List<String> recommendedActions;
  final String businessImpact;
  final String explanation;

  Report({
    required this.id,
    required this.title,
    required this.date,
    required this.summary,
    required this.keyFindings,
    required this.recommendedActions,
    required this.businessImpact,
    required this.explanation,
  });
}
