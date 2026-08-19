class InsuranceClaimModel {
  final String claimId;
  final String patientId;
  final String patientName;
  final String? patientPhoto;
  final String procedureName;
  final num estimatedCost;
  final String approvalStatus;
  final String? reasonCode;
  final String createdAt;
  final String? insuranceNumber;
  final String? planType;

  InsuranceClaimModel({
    required this.claimId,
    required this.patientId,
    required this.patientName,
    this.patientPhoto,
    required this.procedureName,
    required this.estimatedCost,
    required this.approvalStatus,
    this.reasonCode,
    required this.createdAt,
    this.insuranceNumber,
    this.planType,
  });

  factory InsuranceClaimModel.fromJson(Map<String, dynamic> json) {
    return InsuranceClaimModel(
      claimId: json['claim_id'] as String,
      patientId: json['patient_id'] as String,
      patientName: json['patient_name'] as String,
      patientPhoto: json['patient_photo'] as String?,
      procedureName: json['procedure_name'] as String,
      estimatedCost: json['estimated_cost'] as num,
      approvalStatus: json['approval_status'] as String,
      reasonCode: json['reason_code'] as String?,
      createdAt: json['created_at'] as String,
      insuranceNumber: json['insurance_number'] as String?,
      planType: json['plan_type'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'claim_id': claimId,
      'patient_id': patientId,
      'patient_name': patientName,
      'patient_photo': patientPhoto,
      'procedure_name': procedureName,
      'estimated_cost': estimatedCost,
      'approval_status': approvalStatus,
      'reason_code': reasonCode,
      'created_at': createdAt,
      'insurance_number': insuranceNumber,
      'plan_type': planType,
    };
  }
}
