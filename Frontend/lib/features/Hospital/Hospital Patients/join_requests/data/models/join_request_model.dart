class JoinRequestModel {
  final String requestId;
  final String patientId;
  final String patientName;
  final String? patientPhoto;
  final String? patientEmail;
  final String patientGender;
  final String? patientPhone;
  final String? patientBloodType;
  final bool hasDiabetes;
  final bool hasHypertension;
  final bool isSmoker;
  final String requestedAt;

  JoinRequestModel({
    required this.requestId,
    required this.patientId,
    required this.patientName,
    this.patientPhoto,
    this.patientEmail,
    required this.patientGender,
    this.patientPhone,
    this.patientBloodType,
    required this.hasDiabetes,
    required this.hasHypertension,
    required this.isSmoker,
    required this.requestedAt,
  });

  factory JoinRequestModel.fromJson(Map<String, dynamic> json) {
    return JoinRequestModel(
      requestId: json['request_id']?.toString() ?? '',
      patientId: json['patient_id']?.toString() ?? '',
      patientName: json['patient_name']?.toString() ?? 'Unknown Patient',
      patientPhoto: json['patient_photo']?.toString(),
      patientEmail: json['patient_email']?.toString(),
      patientGender: json['patient_gender']?.toString() ?? 'Not specified',
      patientPhone: json['patient_phone']?.toString(),
      patientBloodType: json['patient_blood_type']?.toString(),
      hasDiabetes: json['has_diabetes'] == true,
      hasHypertension: json['has_hypertension'] == true,
      isSmoker: json['is_smoker'] == true,
      requestedAt: json['requested_at']?.toString() ?? '',
    );
  }
}

class DetailedPatientProfile {
  final String requestId;
  final String requestStatus;
  final String patientId;
  final String firstName;
  final String lastName;
  final String? photoUrl;
  final String? email;
  final String? phone;
  final String? nationalId;
  final String? gender;
  final String? birthDate;
  final String? emergencyContact;
  final double? height;
  final double? weight;
  final String? bloodType;
  final bool hasDiabetes;
  final bool hasHypertension;
  final bool isSmoker;
  final int? restingBpSystolic;
  final double? cholesterolLevel;
  final bool isInsuranceVerified;
  final String? currentHospitalName;
  final String? currentDoctorName;

  DetailedPatientProfile({
    required this.requestId,
    required this.requestStatus,
    required this.patientId,
    required this.firstName,
    required this.lastName,
    this.photoUrl,
    this.email,
    this.phone,
    this.nationalId,
    this.gender,
    this.birthDate,
    this.emergencyContact,
    this.height,
    this.weight,
    this.bloodType,
    required this.hasDiabetes,
    required this.hasHypertension,
    required this.isSmoker,
    this.restingBpSystolic,
    this.cholesterolLevel,
    required this.isInsuranceVerified,
    this.currentHospitalName,
    this.currentDoctorName,
  });

  factory DetailedPatientProfile.fromJson(Map<String, dynamic> json) {
    return DetailedPatientProfile(
      requestId: json['request_id']?.toString() ?? '',
      requestStatus: json['request_status']?.toString() ?? '',
      patientId: json['patient_id']?.toString() ?? '',
      firstName: json['first_name']?.toString() ?? '',
      lastName: json['last_name']?.toString() ?? '',
      photoUrl: json['photo_url']?.toString(),
      email: json['email']?.toString(),
      phone: json['phone_number']?.toString(),
      nationalId: json['national_id']?.toString(),
      gender: json['gender']?.toString(),
      birthDate: json['birth_date']?.toString(),
      emergencyContact: json['emergency_contact_info']?.toString(),
      height: (json['height'] as num?)?.toDouble(),
      weight: (json['weight'] as num?)?.toDouble(),
      bloodType: json['blood_type']?.toString(),
      hasDiabetes: json['has_diabetes'] == true,
      hasHypertension: json['has_hypertension'] == true,
      isSmoker: json['is_smoker'] == true,
      restingBpSystolic: (json['resting_bp_systolic'] as num?)?.toInt(),
      cholesterolLevel: (json['cholesterol_level'] as num?)?.toDouble(),
      isInsuranceVerified: json['is_insurance_verified'] == true,
      currentHospitalName: json['current_hospital']?['name']?.toString(),
      currentDoctorName: json['current_doctor']?['name']?.toString(),
    );
  }

  String get fullName => '$firstName $lastName';
}
