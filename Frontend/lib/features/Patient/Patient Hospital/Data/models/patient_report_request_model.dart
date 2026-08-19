class PatientReportRequestModel {
  final int requestId;
  final String status;
  final DateTime requestedAt;
  final String? reportPdfUrl;
  final String hospitalName;

  PatientReportRequestModel({
    required this.requestId,
    required this.status,
    required this.requestedAt,
    this.reportPdfUrl,
    required this.hospitalName,
  });

  factory PatientReportRequestModel.fromJson(Map<String, dynamic> json) {
    try {
      String? pdfUrl;
      if (json['report'] != null && json['report'] is Map) {
        pdfUrl = json['report']['pdf_url']?.toString();
      }

      return PatientReportRequestModel(
        requestId: json['request_id'] is int
            ? json['request_id']
            : int.tryParse(json['request_id']?.toString() ?? '0') ?? 0,
        status: json['status']?.toString() ?? 'pending',
        requestedAt: json['created_at'] != null
            ? DateTime.tryParse(json['created_at'].toString()) ?? DateTime.now()
            : DateTime.now(),
        reportPdfUrl: pdfUrl,
        hospitalName: json['hospital_name']?.toString() ?? 'My Hospital',
      );
    } catch (e) {
      print('Error parsing PatientReportRequestModel: $e\nJSON: $json');
      rethrow;
    }
  }
}
