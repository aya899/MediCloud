/// Response model for `add_care_plan` RPC.
class CarePlanUploadResponse {
  final bool success;
  final String? planId;
  final String? patient;
  final String? doctor;
  final String? pdfUrl;
  final String? message;
  final String? error;

  CarePlanUploadResponse({
    required this.success,
    this.planId,
    this.patient,
    this.doctor,
    this.pdfUrl,
    this.message,
    this.error,
  });

  factory CarePlanUploadResponse.fromJson(Map<String, dynamic> json) {
    return CarePlanUploadResponse(
      success: json['success'] as bool? ?? false,
      planId: json['planId']?.toString(),
      patient: json['patient']?.toString(),
      doctor: json['doctor']?.toString(),
      pdfUrl: json['pdfUrl']?.toString(),
      message: json['message']?.toString(),
      error: json['error']?.toString(),
    );
  }
}
