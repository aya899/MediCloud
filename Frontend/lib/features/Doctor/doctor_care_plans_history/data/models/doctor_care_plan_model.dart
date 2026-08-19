class DoctorCarePlanModel {
  final String planId;
  final String? pdfUrl;
  final String createdAt;
  final CarePlanPatient patient;

  DoctorCarePlanModel({
    required this.planId,
    this.pdfUrl,
    required this.createdAt,
    required this.patient,
  });

  factory DoctorCarePlanModel.fromJson(Map<String, dynamic> json) {
    return DoctorCarePlanModel(
      planId: json['planId']?.toString() ?? '',
      pdfUrl: json['pdfUrl']?.toString(),
      createdAt: json['createdAt']?.toString() ?? '',
      patient: CarePlanPatient.fromJson(json['patient'] ?? {}),
    );
  }
}

class CarePlanPatient {
  final String patientId;
  final String firstName;
  final String lastName;
  final String? phone;
  final int age;
  final String? bloodType;

  CarePlanPatient({
    required this.patientId,
    required this.firstName,
    required this.lastName,
    this.phone,
    required this.age,
    this.bloodType,
  });

  String get fullName => '$firstName $lastName';

  factory CarePlanPatient.fromJson(Map<String, dynamic> json) {
    return CarePlanPatient(
      patientId: json['patientId']?.toString() ?? '',
      firstName: json['firstName']?.toString() ?? '',
      lastName: json['lastName']?.toString() ?? '',
      phone: json['phone']?.toString(),
      age: int.tryParse(json['age']?.toString() ?? '0') ?? 0,
      bloodType: json['bloodType']?.toString(),
    );
  }
}

class DoctorCarePlansResponse {
  final int total;
  final List<DoctorCarePlanModel> plans;

  DoctorCarePlansResponse({
    required this.total,
    required this.plans,
  });

  factory DoctorCarePlansResponse.fromJson(Map<String, dynamic> json) {
    return DoctorCarePlansResponse(
      total: int.tryParse(json['total']?.toString() ?? '0') ?? 0,
      plans: (json['plans'] as List<dynamic>?)
              ?.map((e) => DoctorCarePlanModel.fromJson(e))
              .toList() ??
          [],
    );
  }
}
