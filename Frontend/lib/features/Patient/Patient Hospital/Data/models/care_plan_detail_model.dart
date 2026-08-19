class CarePlanDetailModel {
  final String planId;
  final String? pdfUrl;
  final Map<String, dynamic>? doctor;
  final Map<String, dynamic>? hospital;
  final Map<String, dynamic>? latestDiagnosis;
  final DateTime createdAt;

  CarePlanDetailModel({
    required this.planId,
    this.pdfUrl,
    this.doctor,
    this.hospital,
    this.latestDiagnosis,
    required this.createdAt,
  });

  factory CarePlanDetailModel.fromJson(Map<String, dynamic> json) {
    return CarePlanDetailModel(
      planId: json['plan_id'] ?? '',
      pdfUrl: json['pdf_url'],
      doctor: json['doctor'] as Map<String, dynamic>?,
      hospital: json['hospital'] as Map<String, dynamic>?,
      latestDiagnosis: json['latest_diagnosis'] as Map<String, dynamic>?,
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at']).toLocal() 
          : DateTime.now(),
    );
  }
}
