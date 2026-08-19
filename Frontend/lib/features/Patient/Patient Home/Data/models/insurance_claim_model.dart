class InsuranceClaimModel {
  final String claimId; // تم التغيير من id لـ claimId
  final String procedureName; // تم التغيير من procedure لـ procedureName
  final num estimatedCost; // تم التغيير من cost لـ estimatedCost
  final String approvalStatus; // تم التغيير من status لـ approvalStatus

  InsuranceClaimModel({
    required this.claimId,
    required this.procedureName,
    required this.estimatedCost,
    required this.approvalStatus,
  });

  factory InsuranceClaimModel.fromJson(Map<String, dynamic> json) {
    return InsuranceClaimModel(
      claimId: json['claim_id']?.toString() ?? '',
      procedureName: json['procedure_name'] ?? '',
      // ✅ استخدام num.tryParse يضمن إن لو الرقم جه "100.0" كـ String يتحول صح
      estimatedCost:
          num.tryParse(json['estimated_cost']?.toString() ?? '') ?? 0,
      approvalStatus: json['approval_status'] ?? 'pending',
    );
  }
}
