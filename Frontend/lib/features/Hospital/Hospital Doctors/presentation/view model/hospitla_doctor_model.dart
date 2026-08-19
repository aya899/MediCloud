class HospitalDoctorModel {
  final String doctorId;
  final String firstName;
  final String lastName;
  final String phone;
  final String syndicateNumber;
  final int assignedPatients;
  final String photoUrl;

  HospitalDoctorModel({
    required this.doctorId,
    required this.firstName,
    required this.lastName,
    required this.phone,
    required this.syndicateNumber,
    required this.assignedPatients,
    required this.photoUrl,
  });

  factory HospitalDoctorModel.fromJson(Map<String, dynamic> json) {
    return HospitalDoctorModel(
      doctorId: json['doctorId'] ?? '',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      phone: json['phone'] ?? 'N/A',
      syndicateNumber: json['syndicateNumber'] ?? 'N/A',
      assignedPatients: json['assignedPatients'] ?? 0,
      photoUrl: json['photoUrl'] ?? json['photo_url'] ?? '',
    );
  }

  String get fullName => 'Dr. $firstName $lastName'.trim();
}
