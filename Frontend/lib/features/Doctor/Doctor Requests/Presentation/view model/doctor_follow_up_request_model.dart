class DoctorFollowUpRequestModel {
  final String requestId;
  final String patientId;
  final String patientName;
  final String gender;
  final int age;
  final String phone;
  final String bloodType;
  final bool hasDiabetes;
  final bool hasHypertension;
  final bool isSmoker;
  final String requestedAt;

  DoctorFollowUpRequestModel({
    required this.requestId,
    required this.patientId,
    required this.patientName,
    required this.gender,
    required this.age,
    required this.phone,
    required this.bloodType,
    required this.hasDiabetes,
    required this.hasHypertension,
    required this.isSmoker,
    required this.requestedAt,
  });

  factory DoctorFollowUpRequestModel.fromJson(Map<String, dynamic> json) {
    return DoctorFollowUpRequestModel(
      requestId: json['request_id']?.toString() ?? '',
      patientId: json['patient_id']?.toString() ?? '',
      patientName: json['patient_name']?.toString() ?? 'Unknown Patient',
      gender: json['patient_gender']?.toString() ?? 'N/A',
      age: (json['patient_age'] as num?)?.toInt() ?? 0,
      phone: json['patient_phone']?.toString() ?? 'N/A',
      bloodType: json['patient_blood_type']?.toString() ?? 'N/A',
      hasDiabetes: json['has_diabetes'] == true,
      hasHypertension: json['has_hypertension'] == true,
      isSmoker: json['is_smoker'] == true,
      requestedAt: json['requested_at']?.toString() ?? '',
    );
  }
}

class DoctorHistoryRequestModel {
  final String requestId;
  final String patientName;
  final String status;
  final String requestedAt;

  DoctorHistoryRequestModel({
    required this.requestId,
    required this.patientName,
    required this.status,
    required this.requestedAt,
  });

  factory DoctorHistoryRequestModel.fromJson(Map<String, dynamic> json) {
    return DoctorHistoryRequestModel(
      requestId: json['request_id']?.toString() ?? '',
      patientName: json['patient_name']?.toString() ?? 'Unknown Patient',
      status: json['status']?.toString() ?? 'pending',
      requestedAt:
          json['requested_at']?.toString() ?? DateTime.now().toIso8601String(),
    );
  }
}
