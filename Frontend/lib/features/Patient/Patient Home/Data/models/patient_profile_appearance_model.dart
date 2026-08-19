class PatientProfileAppearanceModel {
  final String? id;
  final String fullName;
  final String email;
  final String phoneNumber;
  final String gender;
  final String birthDate;
  final double height;
  final double weight;
  final String bloodType;
  final Map<String, bool> healthConditions;
  final String? nationalId;
  final String? motherName;
  final String? emergencyContactInfo;
  final String? photoUrl; // 👈 1. أضفنا الحقل هنا

  PatientProfileAppearanceModel({
    this.id,
    required this.fullName,
    required this.email,
    required this.phoneNumber,
    required this.gender,
    required this.birthDate,
    required this.height,
    required this.weight,
    required this.bloodType,
    required this.healthConditions,
    this.nationalId,
    this.motherName,
    this.emergencyContactInfo,
    this.photoUrl, // 👈 2. أضفناه في الـ Constructor
  });

  PatientProfileAppearanceModel copyWith({
    String? id,
    String? fullName,
    String? email,
    String? phoneNumber,
    String? gender,
    String? birthDate,
    double? height,
    double? weight,
    String? bloodType,
    Map<String, bool>? healthConditions,
    String? nationalId,
    String? motherName,
    String? emergencyContactInfo,
    String? photoUrl, // 👈 3. أضفناه في الـ copyWith
  }) {
    return PatientProfileAppearanceModel(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      gender: gender ?? this.gender,
      birthDate: birthDate ?? this.birthDate,
      height: height ?? this.height,
      weight: weight ?? this.weight,
      bloodType: bloodType ?? this.bloodType,
      healthConditions: healthConditions ?? this.healthConditions,
      nationalId: nationalId ?? this.nationalId,
      motherName: motherName ?? this.motherName,
      emergencyContactInfo: emergencyContactInfo ?? this.emergencyContactInfo,
      photoUrl: photoUrl ?? this.photoUrl, // 👈 مررنا القيمة هنا
    );
  }

  factory PatientProfileAppearanceModel.fromJson(Map<String, dynamic> json) {
    return PatientProfileAppearanceModel(
      // 🚀 الحل هنا: خلينا الـ Model يقرا الـ ID من أكتر من مفتاح متوقع
      id:
          json['id']?.toString() ??
          json['patient_id']?.toString() ??
          json['user_id']?.toString(),
      fullName: "${json['first_name'] ?? ''} ${json['last_name'] ?? ''}".trim(),
      email: json['email'] ?? '',
      phoneNumber: json['phone_number'] ?? '',
      gender: json['gender'] ?? '',
      birthDate: json['birth_date'] ?? '',
      height: (json['height'] as num?)?.toDouble() ?? 0.0,
      weight: (json['weight'] as num?)?.toDouble() ?? 0.0,
      bloodType: json['blood_type'] ?? '',
      healthConditions: {
        "Diabetes": json['has_diabetes'] ?? false,
        "Hypertension": json['has_hypertension'] ?? false,
        "Smoker": json['is_smoker'] ?? false,
      },
      nationalId: json['national_id'],
      motherName: json['mother_name'],
      emergencyContactInfo: json['emergency_contact_info'],
      photoUrl: json['photo_url'],
    );
  }
}
