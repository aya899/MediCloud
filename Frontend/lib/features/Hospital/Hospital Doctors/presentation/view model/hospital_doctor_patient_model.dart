class HospitalDoctorPatientModel {
  final String patientId;
  final String fullName;
  final String email;
  final String phoneNumber;
  final String photoUrl;
  final String gender;
  final String bloodType;
  final bool hasDiabetes;
  final bool hasHypertension;
  final bool isSmoker;
  final bool isInsuranceVerified;

  HospitalDoctorPatientModel({
    required this.patientId,
    required this.fullName,
    required this.email,
    required this.phoneNumber,
    required this.photoUrl,
    required this.gender,
    required this.bloodType,
    required this.hasDiabetes,
    required this.hasHypertension,
    required this.isSmoker,
    required this.isInsuranceVerified,
  });

  factory HospitalDoctorPatientModel.fromJson(Map<String, dynamic> json) {
    return HospitalDoctorPatientModel(
      patientId: json['patient_id']?.toString() ?? '',
      fullName: json['full_name']?.toString() ?? 'Unknown',
      email: json['email']?.toString() ?? '',
      phoneNumber: json['phone_number']?.toString() ?? '',
      photoUrl: json['photo_url']?.toString() ?? '',
      gender: json['gender']?.toString() ?? '',
      bloodType: json['blood_type']?.toString() ?? 'N/A',
      hasDiabetes: json['has_diabetes'] ?? false,
      hasHypertension: json['has_hypertension'] ?? false,
      isSmoker: json['is_smoker'] ?? false,
      isInsuranceVerified: json['is_insurance_verified'] ?? false,
    );
  }
}
