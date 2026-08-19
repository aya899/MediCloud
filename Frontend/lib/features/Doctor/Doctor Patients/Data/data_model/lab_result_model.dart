/// Model for a single lab result returned by `get_patient_lab_results` RPC.
class LabResultModel {
  final String resultId;
  final String testName;
  final String category;
  final String unit;
  final String pdfUrl;
  final String testedAt;
  final LabResultHospitalModel? hospital;

  LabResultModel({
    required this.resultId,
    required this.testName,
    required this.category,
    required this.unit,
    required this.pdfUrl,
    required this.testedAt,
    this.hospital,
  });

  factory LabResultModel.fromJson(Map<String, dynamic> json) {
    return LabResultModel(
      resultId: json['resultId']?.toString() ?? '',
      testName: json['testName']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      unit: json['unit']?.toString() ?? '',
      pdfUrl: json['pdfUrl']?.toString() ?? '',
      testedAt: json['testedAt']?.toString() ?? '',
      hospital: json['hospital'] != null
          ? LabResultHospitalModel.fromJson(
              json['hospital'] as Map<String, dynamic>)
          : null,
    );
  }
}

/// Lightweight hospital model nested inside a lab result.
class LabResultHospitalModel {
  final String hospitalId;
  final String name;

  LabResultHospitalModel({required this.hospitalId, required this.name});

  factory LabResultHospitalModel.fromJson(Map<String, dynamic> json) {
    return LabResultHospitalModel(
      hospitalId: json['hospitalId']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
    );
  }
}

/// Response envelope for `get_patient_lab_results` RPC.
class LabResultsResponse {
  final bool success;
  final int total;
  final List<LabResultModel> results;
  final String? error;

  LabResultsResponse({
    required this.success,
    required this.total,
    required this.results,
    this.error,
  });

  factory LabResultsResponse.fromJson(Map<String, dynamic> json) {
    return LabResultsResponse(
      success: json['success'] as bool? ?? false,
      total: (json['total'] is int)
          ? json['total'] as int
          : int.tryParse(json['total']?.toString() ?? '0') ?? 0,
      results: (json['results'] as List<dynamic>? ?? [])
          .map((e) => LabResultModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      error: json['error']?.toString(),
    );
  }
}
