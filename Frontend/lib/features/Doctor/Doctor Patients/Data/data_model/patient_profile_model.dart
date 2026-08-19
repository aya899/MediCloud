/// Full patient profile model returned by `get_patient_profile_for_doctor` RPC.
class PatientProfileModel {
  // Basic info
  final String firstName;
  final String lastName;
  final String nationalId;
  final String phone;
  final String email;
  final String gender;
  final String birthDate;
  final int age;
  final String bloodType;

  // Physical
  final String height;
  final String weight;

  // Chronic conditions
  final bool hasDiabetes;
  final bool hasHypertension;
  final bool isSmoker;
  final String cholesterolLevel;
  final int restingBpSystolic;

  // Nested data
  final List<RelativeModel> relatives;
  final HospitalDetailModel? hospital;
  final List<RecentLabResultModel> recentLabResults;
  final List<RecentCarePlanModel> recentCarePlans;
  final ProfileSummaryModel summary;

  PatientProfileModel({
    required this.firstName,
    required this.lastName,
    required this.nationalId,
    required this.phone,
    required this.email,
    required this.gender,
    required this.birthDate,
    required this.age,
    required this.bloodType,
    required this.height,
    required this.weight,
    required this.hasDiabetes,
    required this.hasHypertension,
    required this.isSmoker,
    required this.cholesterolLevel,
    required this.restingBpSystolic,
    required this.relatives,
    this.hospital,
    required this.recentLabResults,
    required this.recentCarePlans,
    required this.summary,
  });

  String get fullName => '$firstName $lastName';

  factory PatientProfileModel.fromJson(Map<String, dynamic> json) {
    return PatientProfileModel(
      firstName: json['firstName']?.toString() ?? '',
      lastName: json['lastName']?.toString() ?? '',
      nationalId: json['nationalId']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      gender: json['gender']?.toString() ?? '',
      birthDate: json['birthDate']?.toString() ?? '',
      age: (json['age'] is int)
          ? json['age'] as int
          : int.tryParse(json['age']?.toString() ?? '0') ?? 0,
      bloodType: json['bloodType']?.toString() ?? '',
      height: json['height']?.toString() ?? '',
      weight: json['weight']?.toString() ?? '',
      hasDiabetes: json['hasDiabetes'] as bool? ?? false,
      hasHypertension: json['hasHypertension'] as bool? ?? false,
      isSmoker: json['isSmoker'] as bool? ?? false,
      cholesterolLevel: json['cholesterolLevel']?.toString() ?? '',
      restingBpSystolic: (json['restingBpSystolic'] is int)
          ? json['restingBpSystolic'] as int
          : int.tryParse(json['restingBpSystolic']?.toString() ?? '0') ?? 0,
      relatives: (json['relatives'] as List<dynamic>? ?? [])
          .map((e) => RelativeModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      hospital: json['hospital'] != null
          ? HospitalDetailModel.fromJson(
              json['hospital'] as Map<String, dynamic>)
          : null,
      recentLabResults: (json['recentLabResults'] as List<dynamic>? ?? [])
          .map((e) => RecentLabResultModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      recentCarePlans: (json['recentCarePlans'] as List<dynamic>? ?? [])
          .map((e) => RecentCarePlanModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      summary: json['summary'] != null
          ? ProfileSummaryModel.fromJson(
              json['summary'] as Map<String, dynamic>)
          : ProfileSummaryModel.empty(),
    );
  }
}

/// Patient relative info.
class RelativeModel {
  final String relativeName;
  final String relationshipToPatient;
  final String relativePhone;
  final String relativeEmail;

  RelativeModel({
    required this.relativeName,
    required this.relationshipToPatient,
    required this.relativePhone,
    required this.relativeEmail,
  });

  factory RelativeModel.fromJson(Map<String, dynamic> json) {
    return RelativeModel(
      relativeName: json['relativeName']?.toString() ?? '',
      relationshipToPatient: json['relationshipToPatient']?.toString() ?? '',
      relativePhone: json['relativePhone']?.toString() ?? '',
      relativeEmail: json['relativeEmail']?.toString() ?? '',
    );
  }
}

/// Full hospital details (used in patient profile).
class HospitalDetailModel {
  final String hospitalId;
  final String name;
  final String phone;
  final String city;

  HospitalDetailModel({
    required this.hospitalId,
    required this.name,
    required this.phone,
    required this.city,
  });

  factory HospitalDetailModel.fromJson(Map<String, dynamic> json) {
    return HospitalDetailModel(
      hospitalId: json['hospitalId']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
    );
  }
}

/// Recent lab result (latest 3 returned inline in profile).
class RecentLabResultModel {
  final String resultId;
  final String testName;
  final String category;
  final String pdfUrl;
  final String testedAt;

  RecentLabResultModel({
    required this.resultId,
    required this.testName,
    required this.category,
    required this.pdfUrl,
    required this.testedAt,
  });

  factory RecentLabResultModel.fromJson(Map<String, dynamic> json) {
    return RecentLabResultModel(
      resultId: json['resultId']?.toString() ?? '',
      testName: json['testName']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      pdfUrl: json['pdfUrl']?.toString() ?? '',
      testedAt: json['testedAt']?.toString() ?? '',
    );
  }
}

/// Recent care plan (latest 2 returned inline in profile).
class RecentCarePlanModel {
  final String planId;
  final String pdfUrl;
  final String createdAt;

  RecentCarePlanModel({
    required this.planId,
    required this.pdfUrl,
    required this.createdAt,
  });

  factory RecentCarePlanModel.fromJson(Map<String, dynamic> json) {
    return RecentCarePlanModel(
      planId: json['planId']?.toString() ?? '',
      pdfUrl: json['pdfUrl']?.toString() ?? '',
      createdAt: json['createdAt']?.toString() ?? '',
    );
  }
}

/// Summary counts for the patient profile.
class ProfileSummaryModel {
  final int totalLabResults;
  final int totalCarePlans;
  final int totalRelatives;
  final int pendingReports;

  ProfileSummaryModel({
    required this.totalLabResults,
    required this.totalCarePlans,
    required this.totalRelatives,
    required this.pendingReports,
  });

  factory ProfileSummaryModel.empty() => ProfileSummaryModel(
        totalLabResults: 0,
        totalCarePlans: 0,
        totalRelatives: 0,
        pendingReports: 0,
      );

  factory ProfileSummaryModel.fromJson(Map<String, dynamic> json) {
    return ProfileSummaryModel(
      totalLabResults: (json['totalLabResults'] is int)
          ? json['totalLabResults'] as int
          : int.tryParse(json['totalLabResults']?.toString() ?? '0') ?? 0,
      totalCarePlans: (json['totalCarePlans'] is int)
          ? json['totalCarePlans'] as int
          : int.tryParse(json['totalCarePlans']?.toString() ?? '0') ?? 0,
      totalRelatives: (json['totalRelatives'] is int)
          ? json['totalRelatives'] as int
          : int.tryParse(json['totalRelatives']?.toString() ?? '0') ?? 0,
      pendingReports: (json['pendingReports'] is int)
          ? json['pendingReports'] as int
          : int.tryParse(json['pendingReports']?.toString() ?? '0') ?? 0,
    );
  }
}
