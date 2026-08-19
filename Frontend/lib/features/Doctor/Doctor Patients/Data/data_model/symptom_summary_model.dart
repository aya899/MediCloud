/// Model for a single row returned by `get_patient_symptom_summary` RPC.
/// This RPC returns a TABLE, so the Supabase response is a List<dynamic>.
class SymptomSummaryModel {
  final String symptomReport;
  final String reportedAt;
  final String severityLevel;

  SymptomSummaryModel({
    required this.symptomReport,
    required this.reportedAt,
    required this.severityLevel,
  });

  factory SymptomSummaryModel.fromJson(Map<String, dynamic> json) {
    return SymptomSummaryModel(
      symptomReport: json['symptom_report']?.toString() ?? '',
      reportedAt: json['reported_at']?.toString() ?? '',
      severityLevel: json['severity_level']?.toString() ?? 'unknown',
    );
  }

  /// Returns a normalized severity string for color-coding.
  String get normalizedSeverity => severityLevel.trim().toLowerCase();
}
