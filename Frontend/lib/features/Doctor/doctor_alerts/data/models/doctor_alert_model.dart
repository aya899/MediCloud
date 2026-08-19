class DoctorAlertModel {
  final String sessionId;
  final String patientId;
  final String patientName;
  final String triggerSource;
  final String currentStatus;
  final String severityLevel;
  final int? liveHr;
  final double? liveSpo2;
  final String deviceHealth;
  final String? symptomsSummary;
  final int? readingId;
  final String? patientChatStatus;

  DoctorAlertModel({
    required this.sessionId,
    required this.patientId,
    required this.patientName,
    required this.triggerSource,
    required this.currentStatus,
    required this.severityLevel,
    this.liveHr,
    this.liveSpo2,
    required this.deviceHealth,
    this.symptomsSummary,
    this.readingId,
    this.patientChatStatus,
  });

  /// True when session_id is missing or empty (patient hasn't started assessment yet)
  bool get hasSession => sessionId.isNotEmpty;

  factory DoctorAlertModel.fromJson(Map<String, dynamic> json) {
    return DoctorAlertModel(
      sessionId: json['session_id']?.toString() ?? '',
      patientId: json['patient_id']?.toString() ?? '',
      patientName: json['patient_name']?.toString() ?? 'Unknown Patient',
      triggerSource: json['trigger_source']?.toString() ?? '',
      currentStatus: json['current_status']?.toString() ?? 'Unknown',
      severityLevel: json['severity_level']?.toString() ?? 'Unknown',
      liveHr: json['live_hr'] != null ? int.tryParse(json['live_hr'].toString()) : null,
      liveSpo2: json['live_spo2'] != null ? double.tryParse(json['live_spo2'].toString()) : null,
      deviceHealth: json['device_health']?.toString() ?? 'Unknown',
      symptomsSummary: json['symptoms_summary']?.toString(),
      readingId: json['reading_id'] != null ? int.tryParse(json['reading_id'].toString()) : null,
      patientChatStatus: json['patient_chat_status']?.toString(),
    );
  }
}
