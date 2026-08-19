class InsuranceCoverageModel {
  final String insuranceNumber;
  final String planType;
  final String providerName;
  final bool isActive;

  InsuranceCoverageModel({
    required this.insuranceNumber,
    required this.planType,
    required this.providerName,
    required this.isActive,
  });

  factory InsuranceCoverageModel.fromJson(Map<String, dynamic> json) {
    // فك الـ Provider Object بأمان
    final providerData = json['provider'] as Map<String, dynamic>?;

    return InsuranceCoverageModel(
      insuranceNumber: json['insurance_number']?.toString() ?? 'N/A',
      planType: json['plan_type'] ?? 'Standard',
      providerName: providerData?['name'] ?? 'Unknown Provider',
      isActive: json['is_active'] ?? false,
    );
  }
}
