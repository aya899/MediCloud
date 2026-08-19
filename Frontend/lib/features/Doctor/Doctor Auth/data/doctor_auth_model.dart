class DoctorAuthModel {
  final String? doctorId;
  final String firstName;
  final String lastName;
  final String email;
  final String syndicateNumber;
  final String hospitalId; // الكود المستخدم في العمليات (مثل HOSP-001)
  final String?
  hospitalName; // الاسم الذي يعرض في الواجهة (مثل مستشفى القصر العيني)
  final String gender;
  final String birthDate;
  final String phoneNumber;
  final String? photoUrl;

  DoctorAuthModel({
    this.doctorId,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.syndicateNumber,
    required this.hospitalId,
    this.hospitalName,
    required this.gender,
    required this.birthDate,
    required this.phoneNumber,
    this.photoUrl,
  });

  // 1️⃣ ميثود الـ copyWith (مهمة جداً للـ Cubit والـ Updates)
  DoctorAuthModel copyWith({
    String? doctorId,
    String? firstName,
    String? lastName,
    String? email,
    String? syndicateNumber,
    String? hospitalId,
    String? hospitalName,
    String? gender,
    String? birthDate,
    String? phoneNumber,
    String? photoUrl,
  }) {
    return DoctorAuthModel(
      doctorId: doctorId ?? this.doctorId,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      syndicateNumber: syndicateNumber ?? this.syndicateNumber,
      hospitalId: hospitalId ?? this.hospitalId,
      hospitalName: hospitalName ?? this.hospitalName,
      gender: gender ?? this.gender,
      birthDate: birthDate ?? this.birthDate,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      photoUrl: photoUrl ?? this.photoUrl,
    );
  }

  // 2️⃣ تحويل البيانات للـ RPC (دي اللي كانت مسببة الـ Error في الـ Repo)
  Map<String, dynamic> toRpcJson(String authId) {
    return {
      'p_auth_id': authId,
      'p_email': email,
      'p_first_name': firstName,
      'p_last_name': lastName,
      'p_syndicate_num': syndicateNumber,
      'p_hospital_id': hospitalId, // إرسال الـ ID فقط لقاعدة البيانات
      'p_gender': gender.toLowerCase(),
      'p_birth_date': birthDate,
      'p_phone': phoneNumber,
      'p_photo_url': photoUrl,
    };
  }

  // 3️⃣ جلب البيانات من JSON (متوافق مع الـ Table والـ RPC Functions)
  factory DoctorAuthModel.fromJson(Map<String, dynamic> json) {
    // منطق للتعامل مع الـ Hospital سواء كانت String ID أو Map Object
    var hospitalData = json['hospital'];
    String? hName;
    String? hId =
        json['hospital_id']?.toString() ?? json['hospitalId']?.toString();

    if (hospitalData is Map) {
      hName = hospitalData['name']?.toString();
      hId = hospitalData['hospitalId']?.toString();
    }

    return DoctorAuthModel(
      doctorId: json['doctor_id']?.toString() ?? json['doctorId']?.toString(),
      firstName: json['first_name'] ?? json['firstName'] ?? '',
      lastName: json['last_name'] ?? json['lastName'] ?? '',
      email: json['email'] ?? '',
      syndicateNumber:
          json['syndicate_number']?.toString() ??
          json['syndicateNumber']?.toString() ??
          '',
      hospitalId: hId ?? '',
      hospitalName: hName ?? 'N/A',
      gender: json['gender'] ?? '',
      birthDate: json['birth_date'] ?? json['birthDate'] ?? '',
      phoneNumber: json['phone_number'] ?? json['phoneNumber'] ?? '',
      photoUrl: json['photo'] ?? json['photo_url'] ?? json['photoUrl'],
    );
  }
}
