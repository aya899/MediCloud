class HospitalAuthModel {
  final String hospitalId;
  final String name;
  final String? email;
  final String? city;
  final String? authId;

  HospitalAuthModel({
    required this.hospitalId,
    required this.name,
    this.email,
    this.city,
    this.authId,
  });

  factory HospitalAuthModel.fromJson(Map<String, dynamic> json) {
    return HospitalAuthModel(
      hospitalId: json['hospital_id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'],
      city: json['city'],
      authId: json['auth_id'],
    );
  }
}