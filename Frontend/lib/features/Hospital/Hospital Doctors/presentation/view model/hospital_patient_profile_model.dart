class HospitalPatientProfileModel {
  final String patientId;
  final String fullName;
  final String email;
  final String photoUrl;
  final String phoneNumber;
  final String bloodType;
  final String gender;
  final String birthDate;
  final bool hasDiabetes;
  final bool hasHypertension;
  final bool isSmoker;
  final bool isInsuranceVerified;
  final dynamic height;
  final dynamic weight;

  // بيانات الطبيب المتابع
  final Map<String, dynamic>? assignedDoctor;
  // الإحصائيات (التقارير والتحاليل)
  final Map<String, dynamic> summary;

  HospitalPatientProfileModel({
    required this.patientId,
    required this.fullName,
    required this.email,
    required this.photoUrl,
    required this.phoneNumber,
    required this.bloodType,
    required this.gender,
    required this.birthDate,
    required this.hasDiabetes,
    required this.hasHypertension,
    required this.isSmoker,
    required this.isInsuranceVerified,
    this.height,
    this.weight,
    this.assignedDoctor,
    required this.summary,
  });

  factory HospitalPatientProfileModel.fromJson(Map<String, dynamic> json) {
    return HospitalPatientProfileModel(
      patientId: json['patientId']?.toString() ?? '',
      // الـ SQL بيبعت firstName و lastName منفصلين
      fullName: '${json['firstName'] ?? ''} ${json['lastName'] ?? ''}'.trim(),
      email: json['email']?.toString() ?? 'N/A',
      photoUrl: json['photoUrl']?.toString() ?? '',
      phoneNumber: json['phoneNumber']?.toString() ?? 'N/A',
      bloodType: json['bloodType']?.toString() ?? 'N/A',
      gender: json['gender']?.toString() ?? 'N/A',
      birthDate: json['birthDate']?.toString() ?? 'N/A',
      hasDiabetes: json['hasDiabetes'] ?? false,
      hasHypertension: json['hasHypertension'] ?? false,
      isSmoker: json['isSmoker'] ?? false,
      isInsuranceVerified: json['isInsuranceVerified'] ?? false,
      height: json['height'],
      weight: json['weight'],
      assignedDoctor: json['assignedDoctor'],
      summary: json['summary'] ?? {},
    );
  }
}
