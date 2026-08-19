class DoctorModel {
  final String doctorId;
  final String name;
  final String gender;
  final String? photoUrl;
  final String? bio;
  final String workingDays;
  final String workingHours;
  final String specialization;
  final int yearsOfExperience;
  final num? performanceScore; // num عشان ممكن يرجع int أو double
  final String hospitalId;
  final String hospitalName;

  DoctorModel({
    required this.doctorId,
    required this.name,
    required this.gender,
    this.photoUrl,
    this.bio,
    required this.workingDays,
    required this.workingHours,
    required this.specialization,
    required this.yearsOfExperience,
    this.performanceScore,
    required this.hospitalId,
    required this.hospitalName,
  });

  factory DoctorModel.fromJson(Map<String, dynamic> json) {
    return DoctorModel(
      doctorId: json['doctor_id'] ?? '',
      // 👈 التعديل هنا: بندور على الاسم الأول والأخير الأول، لو مفيش بندور على name، لو مفيش بنكتب Unknown
      name: (json['first_name'] != null && json['last_name'] != null)
          ? '${json['first_name']} ${json['last_name']}'
          : (json['name'] ?? 'Unknown Doctor'),
      gender: json['gender'] ?? 'Unknown',
      photoUrl: json['photo_url'], // بيقرا من photo_url
      bio: json['bio'],
      workingDays: json['working_days'] ?? '',
      workingHours: json['working_hours'] ?? '',
      specialization: json['specialization'] ?? 'General',
      yearsOfExperience: json['years_of_experience'] ?? 0,
      performanceScore: json['performance_score'],
      hospitalId: json['hospital_id'] ?? '',
      hospitalName: json['hospital_name'] ?? '',
    );
  }
}