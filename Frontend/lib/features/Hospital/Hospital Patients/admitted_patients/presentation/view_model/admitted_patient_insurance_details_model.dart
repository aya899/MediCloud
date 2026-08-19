class AdmittedPatientsInsuranceModel {
  final String patientId;
  final String firstName;
  final String lastName;
  final bool hasInsurance;
  final AdmittedInsuranceCoverage? coverage;
  final AdmittedInsuranceProvider? provider;
  final List<AdmittedInsuranceBenefit> benefits;

  AdmittedPatientsInsuranceModel({
    required this.patientId,
    required this.firstName,
    required this.lastName,
    required this.hasInsurance,
    this.coverage,
    this.provider,
    required this.benefits,
  });

  factory AdmittedPatientsInsuranceModel.fromJson(Map<String, dynamic> json) {
    return AdmittedPatientsInsuranceModel(
      patientId: json['patientId']?.toString() ?? '',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      hasInsurance: json['hasInsurance'] ?? false,
      coverage:
          json['coverage'] != null
              ? AdmittedInsuranceCoverage.fromJson(json['coverage'])
              : null,
      provider:
          json['provider'] != null
              ? AdmittedInsuranceProvider.fromJson(json['provider'])
              : null,
      benefits:
          (json['benefits'] as List? ?? [])
              .map((e) => AdmittedInsuranceBenefit.fromJson(e))
              .toList(),
    );
  }
}

class AdmittedInsuranceCoverage {
  final String insuranceNumber;
  final String planType;
  final String expiryDate;
  final bool isActive;

  AdmittedInsuranceCoverage({
    required this.insuranceNumber,
    required this.planType,
    required this.expiryDate,
    required this.isActive,
  });

  factory AdmittedInsuranceCoverage.fromJson(Map<String, dynamic> json) {
    return AdmittedInsuranceCoverage(
      insuranceNumber: json['insuranceNumber']?.toString() ?? 'N/A',
      planType: json['planType']?.toString() ?? 'N/A',
      expiryDate: json['coverageEndDate']?.toString() ?? 'N/A',
      isActive: json['isActive'] ?? false,
    );
  }
}

class AdmittedInsuranceProvider {
  final String name;
  final String contactPhone;

  AdmittedInsuranceProvider({required this.name, required this.contactPhone});

  factory AdmittedInsuranceProvider.fromJson(Map<String, dynamic> json) {
    return AdmittedInsuranceProvider(
      name: json['name']?.toString() ?? 'Unknown Provider',
      contactPhone: json['contactPhone']?.toString() ?? 'N/A',
    );
  }
}

class AdmittedInsuranceBenefit {
  final String benefitName;
  final String description;
  final dynamic coveragePercentage;

  AdmittedInsuranceBenefit({
    required this.benefitName,
    required this.description,
    this.coveragePercentage,
  });

  factory AdmittedInsuranceBenefit.fromJson(Map<String, dynamic> json) {
    return AdmittedInsuranceBenefit(
      benefitName: json['benefitName']?.toString() ?? 'Benefit',
      description: json['description']?.toString() ?? 'No description',
      coveragePercentage: json['coveragePercentage'] ?? 0,
    );
  }
}
