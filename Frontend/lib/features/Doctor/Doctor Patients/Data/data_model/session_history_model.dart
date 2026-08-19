/// Model for a single session returned by `get_patient_session_history` RPC.
/// This RPC returns a JSON object: { success, total, sessions[] }.
class SessionHistoryModel {
  final String sessionId;
  final String triggerSource;
  final String status;
  final String severity;
  final String startedAt;
  final String endedAt;
  final double heartRate;
  final double bloodOxygen;
  final String? summary;

  SessionHistoryModel({
    required this.sessionId,
    required this.triggerSource,
    required this.status,
    required this.severity,
    required this.startedAt,
    required this.endedAt,
    required this.heartRate,
    required this.bloodOxygen,
    this.summary,
  });

  factory SessionHistoryModel.fromJson(Map<String, dynamic> json) {
    return SessionHistoryModel(
      sessionId: json['sessionId']?.toString() ?? '',
      triggerSource: json['triggerSource']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      severity: json['severity']?.toString() ?? '',
      startedAt: json['startedAt']?.toString() ?? '',
      endedAt: json['endedAt']?.toString() ?? '',
      heartRate: _toDouble(json['heartRate']),
      bloodOxygen: _toDouble(json['bloodOxygen']),
      summary: json['summary']?.toString(),
    );
  }

  /// Safely converts Supabase NUMERIC / int / String to double.
  static double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0.0;
  }

  /// Returns a normalized severity string for color-coding.
  String get normalizedSeverity => severity.trim().toLowerCase();
}

/// Response envelope for `get_patient_session_history` RPC.
class SessionHistoryResponse {
  final bool success;
  final int total;
  final List<SessionHistoryModel> sessions;
  final String? error;

  SessionHistoryResponse({
    required this.success,
    required this.total,
    required this.sessions,
    this.error,
  });

  factory SessionHistoryResponse.fromJson(Map<String, dynamic> json) {
    return SessionHistoryResponse(
      success: json['success'] as bool? ?? false,
      total: (json['total'] is int)
          ? json['total'] as int
          : int.tryParse(json['total']?.toString() ?? '0') ?? 0,
      sessions: (json['sessions'] as List<dynamic>? ?? [])
          .map((e) => SessionHistoryModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      error: json['error']?.toString(),
    );
  }
}
