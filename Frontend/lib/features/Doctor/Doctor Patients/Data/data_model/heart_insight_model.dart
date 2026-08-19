/// Model for a single row returned by `get_patient_heart_insights_dynamic` RPC.
/// This RPC returns a TABLE, so the Supabase response is a List<dynamic>.
class HeartInsightModel {
  final double avgHr;
  final double avgSpo2;
  final double minHr;
  final double maxHr;
  final String period;

  HeartInsightModel({
    required this.avgHr,
    required this.avgSpo2,
    required this.minHr,
    required this.maxHr,
    required this.period,
  });

  factory HeartInsightModel.fromJson(Map<String, dynamic> json) {
    return HeartInsightModel(
      avgHr: _toDouble(json['avg_hr']),
      avgSpo2: _toDouble(json['avg_spo2']),
      minHr: _toDouble(json['min_hr']),
      maxHr: _toDouble(json['max_hr']),
      period: json['period']?.toString() ?? '',
    );
  }

  /// Safely converts Supabase NUMERIC / int / String to double.
  static double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0.0;
  }
}
