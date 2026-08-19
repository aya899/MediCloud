class HospitalDoctorProfileModel {
  final String doctorId;
  final String firstName;
  final String lastName;
  final String fullName;
  final String email;
  final String phoneNumber;
  final String gender;
  final String birthDate;
  final String photoUrl;
  final String bio;
  final String status;
  final String syndicateNumber;
  final String specialization;
  final int yearsOfExperience;
  final num performanceScore;
  final String workingDays;
  final String workingHoursStart;
  final String workingHoursEnd;
  final int patientCount;

  HospitalDoctorProfileModel({
    required this.doctorId,
    required this.firstName,
    required this.lastName,
    required this.fullName,
    required this.email,
    required this.phoneNumber,
    required this.gender,
    required this.birthDate,
    required this.photoUrl,
    required this.bio,
    required this.status,
    required this.syndicateNumber,
    required this.specialization,
    required this.yearsOfExperience,
    required this.performanceScore,
    required this.workingDays,
    required this.workingHoursStart,
    required this.workingHoursEnd,
    required this.patientCount,
  });

  factory HospitalDoctorProfileModel.fromJson(Map<String, dynamic> json) {
    return HospitalDoctorProfileModel(
      // ✅ دعم الـ UUID بذكاء: يدور في doctorId (JSON مخصص) و doctor_id (SQL)
      doctorId:
          json['doctorId']?.toString() ?? json['doctor_id']?.toString() ?? '',
      firstName:
          json['firstName']?.toString() ?? json['first_name']?.toString() ?? '',
      lastName:
          json['lastName']?.toString() ?? json['last_name']?.toString() ?? '',
      fullName:
          json['fullName']?.toString() ??
          json['full_name']?.toString() ??
          'Unknown Doctor',
      email: json['email']?.toString() ?? 'N/A',
      phoneNumber:
          json['phoneNumber']?.toString() ??
          json['phone_number']?.toString() ??
          'N/A',
      gender: json['gender']?.toString() ?? 'N/A',
      birthDate:
          json['birthDate']?.toString() ??
          json['birth_date']?.toString() ??
          'N/A',
      photoUrl:
          json['photoUrl']?.toString() ?? json['photo_url']?.toString() ?? '',
      bio: json['bio']?.toString() ?? 'No bio available',
      status: json['status']?.toString() ?? 'Active',
      syndicateNumber:
          json['syndicateNumber']?.toString() ??
          json['syndicate_number']?.toString() ??
          'N/A',
      specialization:
          json['specialization']?.toString() ?? 'General Specialist',
      yearsOfExperience:
          (json['yearsOfExperience'] ?? json['years_of_experience'] as num?)
              ?.toInt() ??
          0,
      performanceScore:
          json['performanceScore'] ?? json['performance_score'] as num? ?? 0.0,
      workingDays:
          json['workingDays']?.toString() ??
          json['working_days']?.toString() ??
          'N/A',
      workingHoursStart:
          json['workingHoursStart']?.toString() ??
          json['working_hours_start']?.toString() ??
          'N/A',
      workingHoursEnd:
          json['workingHoursEnd']?.toString() ??
          json['working_hours_end']?.toString() ??
          'N/A',
      patientCount:
          (json['patientCount'] ?? json['patient_count'] as num?)?.toInt() ?? 0,
    );
  }
}
