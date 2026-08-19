class CarePlanSummaryModel {
  final String planId;
  final String doctorName;
  final String? doctorPhoto;
  final String specialization;
  final bool hasPdf;
  final DateTime createdAt;

  CarePlanSummaryModel({
    required this.planId,
    required this.doctorName,
    this.doctorPhoto,
    required this.specialization,
    required this.hasPdf,
    required this.createdAt,
  });

  factory CarePlanSummaryModel.fromJson(Map<String, dynamic> json) {
    return CarePlanSummaryModel(
      planId: json['plan_id'] ?? '',
      doctorName: json['doctor_name'] ?? 'Unknown Doctor',
      doctorPhoto: json['doctor_photo'],
      specialization: json['specialization'] ?? '',
      hasPdf: json['has_pdf'] ?? false,
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at']).toLocal() 
          : DateTime.now(),
    );
  }
}
