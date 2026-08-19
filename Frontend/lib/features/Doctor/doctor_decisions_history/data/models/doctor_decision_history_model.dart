class DoctorDecisionHistoryModel {
  final String sessionId;
  final String decision;
  final String? notes;
  final String triggerSource;
  final String severity;
  final String decidedAt;
  final String startedAt;
  final int? heartRate;
  final double? bloodOxygen;
  final DecisionPatient patient;

  DoctorDecisionHistoryModel({
    required this.sessionId,
    required this.decision,
    this.notes,
    required this.triggerSource,
    required this.severity,
    required this.decidedAt,
    required this.startedAt,
    this.heartRate,
    this.bloodOxygen,
    required this.patient,
  });

  factory DoctorDecisionHistoryModel.fromJson(Map<String, dynamic> json) {
    return DoctorDecisionHistoryModel(
      sessionId: json['sessionId']?.toString() ?? '',
      decision: json['decision']?.toString() ?? '',
      notes: json['notes']?.toString(),
      triggerSource: json['triggerSource']?.toString() ?? '',
      severity: json['severity']?.toString() ?? '',
      decidedAt: json['decidedAt']?.toString() ?? '',
      startedAt: json['startedAt']?.toString() ?? '',
      heartRate: json['heartRate'] != null ? int.tryParse(json['heartRate'].toString()) : null,
      bloodOxygen: json['bloodOxygen'] != null ? double.tryParse(json['bloodOxygen'].toString()) : null,
      patient: DecisionPatient.fromJson(json['patient'] ?? {}),
    );
  }
}

class DecisionPatient {
  final String patientId;
  final String name;
  final int age;
  final String? bloodType;

  DecisionPatient({
    required this.patientId,
    required this.name,
    required this.age,
    this.bloodType,
  });

  factory DecisionPatient.fromJson(Map<String, dynamic> json) {
    return DecisionPatient(
      patientId: json['patientId']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      age: int.tryParse(json['age']?.toString() ?? '0') ?? 0,
      bloodType: json['bloodType']?.toString(),
    );
  }
}

class DoctorDecisionResponse {
  final int total;
  final int totalER;
  final int totalNoER;
  final List<DoctorDecisionHistoryModel> decisions;

  DoctorDecisionResponse({
    required this.total,
    required this.totalER,
    required this.totalNoER,
    required this.decisions,
  });

  factory DoctorDecisionResponse.fromJson(Map<String, dynamic> json) {
    final stats = json['stats'] as Map<String, dynamic>? ?? {};
    return DoctorDecisionResponse(
      total: int.tryParse(json['total']?.toString() ?? '0') ?? 0,
      totalER: int.tryParse(stats['totalER']?.toString() ?? '0') ?? 0,
      totalNoER: int.tryParse(stats['totalNoER']?.toString() ?? '0') ?? 0,
      decisions: (json['decisions'] as List<dynamic>?)
              ?.map((e) => DoctorDecisionHistoryModel.fromJson(e))
              .toList() ??
          [],
    );
  }
}
