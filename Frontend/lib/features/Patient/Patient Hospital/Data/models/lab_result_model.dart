class LabResultModel {
  final String id;
  final String docType;
  final String testName;
  final String testCategory;
  final String? testDescription;
  final String pdfUrl;
  final DateTime testedAt;
  final LabHospitalModel hospital;
  final LabDoctorModel doctor;

  LabResultModel({
    required this.id,
    required this.docType,
    required this.testName,
    required this.testCategory,
    this.testDescription,
    required this.pdfUrl,
    required this.testedAt,
    required this.hospital,
    required this.doctor,
  });

  factory LabResultModel.fromJson(Map<String, dynamic> json) {
    return LabResultModel(
      id: json['id'] ?? '',
      docType: json['doc_type'] ?? 'lab_result',
      testName: json['test_name'] ?? 'Unknown Test',
      testCategory: json['test_category'] ?? 'Laboratory',
      testDescription: json['test_description'],
      pdfUrl: json['pdf_url'] ?? '',
      testedAt: json['tested_at'] != null 
          ? DateTime.parse(json['tested_at']).toLocal() 
          : DateTime.now(),
      hospital: LabHospitalModel.fromJson(json['hospital'] ?? {}),
      doctor: LabDoctorModel.fromJson(json['doctor'] ?? {}),
    );
  }
}

class LabHospitalModel {
  final String hospitalId;
  final String name;

  LabHospitalModel({required this.hospitalId, required this.name});

  factory LabHospitalModel.fromJson(Map<String, dynamic> json) {
    return LabHospitalModel(
      hospitalId: json['hospital_id'] ?? '',
      name: json['name'] ?? 'Unknown Hospital',
    );
  }
}

class LabDoctorModel {
  final String doctorId;
  final String fullName;

  LabDoctorModel({required this.doctorId, required this.fullName});

  factory LabDoctorModel.fromJson(Map<String, dynamic> json) {
    return LabDoctorModel(
      doctorId: json['doctor_id'] ?? '',
      fullName: json['full_name'] ?? 'Unknown Doctor',
    );
  }
}
