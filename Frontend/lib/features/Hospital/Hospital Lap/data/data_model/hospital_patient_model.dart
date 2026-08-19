class HospitalPatientModel {
  final String patientId;
  final String firstName;
  final String lastName;
  final String nationalId;
  final dynamic age;
  final String? gender;
  final String? email;

  HospitalPatientModel({
    required this.patientId,
    required this.firstName,
    required this.lastName,
    required this.nationalId,
    required this.age,
    this.gender,
    this.email,
  });

  factory HospitalPatientModel.fromJson(Map<String, dynamic> json) {
    return HospitalPatientModel(
      patientId: json['patientId'] ?? json['patient_id'] ?? '',
      firstName: json['firstName'] ?? json['first_name'] ?? '',
      lastName: json['lastName'] ?? json['last_name'] ?? '',
      nationalId: json['nationalId'] ?? json['national_id'] ?? '',
      age: json['age'] ?? 0,
      gender: json['gender'],
      email: json['email'],
    );
  }

  String get fullName => '$firstName $lastName';
}
