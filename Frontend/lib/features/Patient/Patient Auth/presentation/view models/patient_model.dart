class PatientModel {
  final String? id;
  final String fullName;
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
  final String? relativeEmail; // ✅ إضافة الحقل الجديد

  PatientModel({
    this.id,
    required this.fullName,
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
    this.relativeEmail, // ✅ ضفناه في الـ Constructor
  });

  // --- التحويل للـ RPC (الأسامي لازم تبدأ بـ p_ عشان الـ SQL يفهمها) ---
  Map<String, dynamic> toRpcJson() {
    List<String> nameParts = fullName.trim().split(' ');
    String firstName = nameParts.first;
    String lastName =
        nameParts.length > 1 ? nameParts.sublist(1).join(' ') : firstName;

    return {
      'p_first_name': firstName,
      'p_last_name': lastName,
      'p_national_id': nationalId,
      'p_mother_name': motherName,
      'p_gender': gender,
      'p_birth_date': birthDate,
      'p_phone_number': phoneNumber,
      'p_blood_type': bloodType,
      'p_height': height,
      'p_weight': weight,
      'p_has_diabetes': healthConditions['Diabetes'] ?? false,
      'p_has_hypertension': healthConditions['Hypertension'] ?? false,
      'p_is_smoker': healthConditions['Smoker'] ?? false,

      // ✅ بيانات الـ Relatives المحدثة
      'p_relative_name': "Emergency Contact",
      'p_relative_phone': emergencyContactInfo,
      'p_relative_relation': "Emergency",
      'p_relative_email':
          relativeEmail, // ✅ دلوقتي بنبعت الإيميل الحقيقي مش null
    };
  }

  // --- التحويل من السيرفر للموبايل (لما يرجع لنا داتا في الـ Login) ---
  factory PatientModel.fromJson(Map<String, dynamic> json) {
    return PatientModel(
      id: json['id'],
      fullName: "${json['first_name'] ?? ''} ${json['last_name'] ?? ''}".trim(),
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
      relativeEmail: json['relative_email'], // ✅ استلام الحقل من السيرفر
    );
  }
}
