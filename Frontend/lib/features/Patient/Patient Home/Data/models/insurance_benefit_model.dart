class InsuranceBenefitModel {
  final String benefitName;
  final String benefitCategory;
  final num coveragePercentage;
  final num? annualLimit;
  final bool requiresPreauthorization;

  InsuranceBenefitModel({
    required this.benefitName,
    required this.benefitCategory,
    required this.coveragePercentage,
    this.annualLimit,
    required this.requiresPreauthorization,
  });

  factory InsuranceBenefitModel.fromJson(Map<String, dynamic> json) {
    return InsuranceBenefitModel(
      benefitName: json['benefit_name'] ?? 'Benefit',
      benefitCategory: json['benefit_category'] ?? 'General',
      coveragePercentage:
          num.tryParse(json['coverage_percentage']?.toString() ?? '') ?? 0,
      annualLimit:
          json['max_coverage_amount'] != null
              ? num.tryParse(json['max_coverage_amount'].toString())
              : (json['annual_limit'] != null
                  ? num.tryParse(json['annual_limit'].toString())
                  : null),
      requiresPreauthorization: json['requires_preauthorization'] ?? false,
    );
  }

  // ✅ الجزء ده هو اللي بيخلي الـ Dropdown ميكراشش لما الداتا تتحدث
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is InsuranceBenefitModel &&
          runtimeType == other.runtimeType &&
          benefitName == other.benefitName;

  @override
  int get hashCode => benefitName.hashCode;
}
