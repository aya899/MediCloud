import 'package:supabase_flutter/supabase_flutter.dart';

class DoctorMedicalRequestModel {
  final int requestId;
  final String status;
  final String requestedAt;
  final String? respondedAt;
  final String? rejectionReason;
  final bool hasReport;
  final String? reportUrl;
  final String? reportPreview;
  final RequestHospital hospital;
  final RequestPatient patient;

  DoctorMedicalRequestModel({
    required this.requestId,
    required this.status,
    required this.requestedAt,
    this.respondedAt,
    this.rejectionReason,
    required this.hasReport,
    this.reportUrl,
    this.reportPreview,
    required this.hospital,
    required this.patient,
  });

  factory DoctorMedicalRequestModel.fromJson(Map<String, dynamic> json) {
    String? rawUrl = json['reportUrl']?.toString();
    String? finalUrl = rawUrl;
    
    if (rawUrl != null && rawUrl.isNotEmpty && !rawUrl.startsWith('http')) {
      // 2. Explicitly generate the URL from the correct bucket using the full raw path
      finalUrl = Supabase.instance.client.storage.from('medical-reports').getPublicUrl(rawUrl);
    }

    return DoctorMedicalRequestModel(
      requestId: int.tryParse(json['requestId']?.toString() ?? '0') ?? 0,
      status: json['status']?.toString() ?? '',
      requestedAt: json['requestedAt']?.toString() ?? '',
      respondedAt: json['respondedAt']?.toString(),
      rejectionReason: json['rejectionReason']?.toString(),
      hasReport: json['hasReport'] == true,
      reportUrl: finalUrl,
      reportPreview: json['reportPreview']?.toString(),
      hospital: RequestHospital.fromJson(json['hospital'] ?? {}),
      patient: RequestPatient.fromJson(json['patient'] ?? {}),
    );
  }
}

class RequestHospital {
  final String hospitalId;
  final String name;
  final String? city;
  final String? phone;

  RequestHospital({
    required this.hospitalId,
    required this.name,
    this.city,
    this.phone,
  });

  factory RequestHospital.fromJson(Map<String, dynamic> json) {
    return RequestHospital(
      hospitalId: json['hospitalId']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      city: json['city']?.toString(),
      phone: json['phone']?.toString(),
    );
  }
}

class RequestPatient {
  final String firstName;
  final String lastName;

  RequestPatient({required this.firstName, required this.lastName});

  String get fullName => '$firstName $lastName';

  factory RequestPatient.fromJson(Map<String, dynamic> json) {
    return RequestPatient(
      firstName: json['firstName']?.toString() ?? '',
      lastName: json['lastName']?.toString() ?? '',
    );
  }
}

class DoctorMedicalRequestsResponse {
  final int total;
  final List<DoctorMedicalRequestModel> requests;

  DoctorMedicalRequestsResponse({required this.total, required this.requests});

  factory DoctorMedicalRequestsResponse.fromJson(Map<String, dynamic> json) {
    return DoctorMedicalRequestsResponse(
      total: int.tryParse(json['total']?.toString() ?? '0') ?? 0,
      requests: (json['requests'] as List<dynamic>?)
              ?.map((e) => DoctorMedicalRequestModel.fromJson(e))
              .toList() ??
          [],
    );
  }
}
