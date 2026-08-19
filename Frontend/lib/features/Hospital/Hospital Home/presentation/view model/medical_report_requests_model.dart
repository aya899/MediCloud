class MedicalReportRequestModel {
  final int requestId;
  final String requesterType;
  final String status;
  final DateTime requestedAt;
  final String? rejectionReason;
  final bool hasReport;
  final List<String> availableActions;
  final RequestUserInfo? doctor;
  final RequestUserInfo patient;
  final int labResultsCount;
  final int carePlansCount;
  final String? reportPdfUrl;

  MedicalReportRequestModel({
    required this.requestId,
    required this.requesterType,
    required this.status,
    required this.requestedAt,
    this.rejectionReason,
    required this.hasReport,
    required this.availableActions,
    this.doctor,
    required this.patient,
    required this.labResultsCount,
    required this.carePlansCount,
    this.reportPdfUrl,
  });

  factory MedicalReportRequestModel.fromJson(Map<String, dynamic> json) {
    return MedicalReportRequestModel(
      requestId: json['requestId'] ?? json['request_id'],
      requesterType: json['requesterType'] ?? json['requester_type'],
      status: json['status'],
      requestedAt: DateTime.parse(json['requestedAt'] ?? json['requested_at']),
      rejectionReason: json['rejectionReason'] ?? json['rejection_reason'],
      hasReport: json['hasReport'] ?? (json['report_pdf_url'] != null),
      availableActions: List<String>.from(json['availableActions'] ?? []),
      doctor:
          json['doctor'] != null
              ? RequestUserInfo.fromJson(json['doctor'])
              : null,
      patient: RequestUserInfo.fromJson(json['patient']),
      labResultsCount: json['availableData']?['labResultsCount'] ?? 0,
      carePlansCount: json['availableData']?['carePlansCount'] ?? 0,
      // ✅ التأكد من قراءة الحقل بالاسم اللي راجع من الـ RPC
      reportPdfUrl: json['report_pdf_url'] ?? json['reportPdfUrl'],
    );
  }
}

class RequestUserInfo {
  final String? id;
  final String firstName;
  final String lastName;
  final String phone;
  final String? bloodType;
  final int? age;

  RequestUserInfo({
    this.id,
    required this.firstName,
    required this.lastName,
    required this.phone,
    this.bloodType,
    this.age,
  });

  factory RequestUserInfo.fromJson(Map<String, dynamic> json) {
    return RequestUserInfo(
      id: json['doctorId'] ?? json['patientId'] ?? json['id'],
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      phone: json['phone'] ?? '',
      bloodType: json['bloodType'],
      age: json['age'],
    );
  }

  String get fullName => '$firstName $lastName';
}
