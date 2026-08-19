/// Model for a single patient in the doctor's patient list.
/// Maps to the JSON returned by `get_doctor_patients` RPC.
class DoctorPatientModel {
  final String patientId;
  final String firstName;
  final String lastName;
  final String nationalId;
  final String phone;
  final String bloodType;
  final int age;
  final String gender;
  final bool hasDiabetes;
  final bool hasHypertension;
  final bool isSmoker;
  final String cholesterolLevel;
  final int restingBpSystolic;
  final String? latestLabResult;
  final int labResultsCount;
  final int carePlansCount;
  final HospitalShortModel? hospital;

  DoctorPatientModel({
    required this.patientId,
    required this.firstName,
    required this.lastName,
    required this.nationalId,
    required this.phone,
    required this.bloodType,
    required this.age,
    required this.gender,
    required this.hasDiabetes,
    required this.hasHypertension,
    required this.isSmoker,
    required this.cholesterolLevel,
    required this.restingBpSystolic,
    this.latestLabResult,
    required this.labResultsCount,
    required this.carePlansCount,
    this.hospital,
  });

  String get fullName => '$firstName $lastName';

  factory DoctorPatientModel.fromJson(Map<String, dynamic> json) {
    return DoctorPatientModel(
      patientId: json['patientId']?.toString() ?? '',
      firstName: json['firstName']?.toString() ?? '',
      lastName: json['lastName']?.toString() ?? '',
      nationalId: json['nationalId']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      bloodType: json['bloodType']?.toString() ?? '',
      age: (json['age'] is int)
          ? json['age'] as int
          : int.tryParse(json['age']?.toString() ?? '0') ?? 0,
      gender: json['gender']?.toString() ?? '',
      hasDiabetes: json['hasDiabetes'] as bool? ?? false,
      hasHypertension: json['hasHypertension'] as bool? ?? false,
      isSmoker: json['isSmoker'] as bool? ?? false,
      cholesterolLevel: json['cholesterolLevel']?.toString() ?? '',
      restingBpSystolic: (json['restingBpSystolic'] is int)
          ? json['restingBpSystolic'] as int
          : int.tryParse(json['restingBpSystolic']?.toString() ?? '0') ?? 0,
      latestLabResult: json['latestLabResult']?.toString(),
      labResultsCount: (json['labResultsCount'] is int)
          ? json['labResultsCount'] as int
          : int.tryParse(json['labResultsCount']?.toString() ?? '0') ?? 0,
      carePlansCount: (json['carePlansCount'] is int)
          ? json['carePlansCount'] as int
          : int.tryParse(json['carePlansCount']?.toString() ?? '0') ?? 0,
      hospital: json['hospital'] != null
          ? HospitalShortModel.fromJson(
              json['hospital'] as Map<String, dynamic>)
          : null,
    );
  }
}

/// Lightweight hospital model used inside the patient list card.
class HospitalShortModel {
  final String hospitalId;
  final String name;

  HospitalShortModel({required this.hospitalId, required this.name});

  factory HospitalShortModel.fromJson(Map<String, dynamic> json) {
    return HospitalShortModel(
      hospitalId: json['hospitalId']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
    );
  }
}

/// Response envelope for `get_doctor_patients` RPC.
class DoctorPatientsResponse {
  final bool success;
  final int total;
  final int limit;
  final int offset;
  final List<DoctorPatientModel> patients;
  final String? error;

  DoctorPatientsResponse({
    required this.success,
    required this.total,
    required this.limit,
    required this.offset,
    required this.patients,
    this.error,
  });

  factory DoctorPatientsResponse.fromJson(Map<String, dynamic> json) {
    return DoctorPatientsResponse(
      success: json['success'] as bool? ?? false,
      total: (json['total'] is int)
          ? json['total'] as int
          : int.tryParse(json['total']?.toString() ?? '0') ?? 0,
      limit: (json['limit'] is int)
          ? json['limit'] as int
          : int.tryParse(json['limit']?.toString() ?? '20') ?? 20,
      offset: (json['offset'] is int)
          ? json['offset'] as int
          : int.tryParse(json['offset']?.toString() ?? '0') ?? 0,
      patients: (json['patients'] as List<dynamic>? ?? [])
          .map((e) => DoctorPatientModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      error: json['error']?.toString(),
    );
  }
}
