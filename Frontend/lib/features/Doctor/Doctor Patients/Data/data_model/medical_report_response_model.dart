/// Response model for `request_medical_report_by_doctor` RPC.
class MedicalReportResponse {
  final bool success;
  final int? requestId;
  final String? hospitalId;
  final String? hospitalName;
  final String? status;
  final String? requester;
  final String? error;

  MedicalReportResponse({
    required this.success,
    this.requestId,
    this.hospitalId,
    this.hospitalName,
    this.status,
    this.requester,
    this.error,
  });

  factory MedicalReportResponse.fromJson(Map<String, dynamic> json) {
    return MedicalReportResponse(
      success: json['success'] as bool? ?? false,
      requestId: (json['request_id'] is int)
          ? json['request_id'] as int
          : int.tryParse(json['request_id']?.toString() ?? ''),
      hospitalId: json['hospital_id']?.toString(),
      hospitalName: json['hospital_name']?.toString(),
      status: json['status']?.toString(),
      requester: json['requester']?.toString(),
      error: json['error']?.toString(),
    );
  }
}
