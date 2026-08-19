/// Model for a single care plan returned by `get_patient_care_plans` RPC.
class CarePlanModel {
  final String planId;
  final String pdfUrl;
  final String createdAt;
  final CarePlanDoctorModel? doctor;

  CarePlanModel({
    required this.planId,
    required this.pdfUrl,
    required this.createdAt,
    this.doctor,
  });

  factory CarePlanModel.fromJson(Map<String, dynamic> json) {
    return CarePlanModel(
      planId: json['planId']?.toString() ?? '',
      pdfUrl: json['pdfUrl']?.toString() ?? '',
      createdAt: json['createdAt']?.toString() ?? '',
      doctor: json['doctor'] != null
          ? CarePlanDoctorModel.fromJson(
              json['doctor'] as Map<String, dynamic>)
          : null,
    );
  }
}

/// Doctor info nested inside a care plan.
class CarePlanDoctorModel {
  final String doctorId;
  final String firstName;
  final String lastName;

  CarePlanDoctorModel({
    required this.doctorId,
    required this.firstName,
    required this.lastName,
  });

  String get fullName => 'Dr. $firstName $lastName';

  factory CarePlanDoctorModel.fromJson(Map<String, dynamic> json) {
    return CarePlanDoctorModel(
      doctorId: json['doctorId']?.toString() ?? '',
      firstName: json['firstName']?.toString() ?? '',
      lastName: json['lastName']?.toString() ?? '',
    );
  }
}

/// Response envelope for `get_patient_care_plans` RPC.
class CarePlansResponse {
  final bool success;
  final int total;
  final int limit;
  final int offset;
  final List<CarePlanModel> plans;
  final String? error;

  CarePlansResponse({
    required this.success,
    required this.total,
    required this.limit,
    required this.offset,
    required this.plans,
    this.error,
  });

  factory CarePlansResponse.fromJson(Map<String, dynamic> json) {
    return CarePlansResponse(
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
      plans: (json['plans'] as List<dynamic>? ?? [])
          .map((e) => CarePlanModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      error: json['error']?.toString(),
    );
  }
}
