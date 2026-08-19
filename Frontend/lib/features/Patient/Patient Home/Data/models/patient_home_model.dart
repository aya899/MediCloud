// ══════════════════════════════════════════════════════════════
// PatientHomeModel — parses the full JSON from get_patient_home()
// ══════════════════════════════════════════════════════════════

// ─── Patient core info ───────────────────────────────────────
class PatientInfo {
  final String firstName;
  final String lastName;
  final String gender;
  final String? photoUrl;

  PatientInfo({
    required this.firstName,
    required this.lastName,
    required this.gender,
    this.photoUrl,
  });

  factory PatientInfo.fromJson(Map<String, dynamic> json) {
    return PatientInfo(
      firstName: json['first_name'] ?? '',
      lastName: json['last_name'] ?? '',
      gender: json['gender'] ?? '',
      photoUrl: json['photo_url'],
    );
  }

  String get fullName => '$firstName $lastName';
}

// ─── Latest heart-health reading ─────────────────────────────
class LatestReading {
  final num? heartRate;
  final num? bloodOxygen;
  final String? readingStatus;
  final bool? isAcknowledged;
  final DateTime? recordedAt;

  LatestReading({
    this.heartRate,
    this.bloodOxygen,
    this.readingStatus,
    this.isAcknowledged,
    this.recordedAt,
  });

  factory LatestReading.fromJson(Map<String, dynamic> json) {
    return LatestReading(
      heartRate: json['heart_rate'],
      bloodOxygen: json['blood_oxygen'],
      readingStatus: json['reading_status'],
      isAcknowledged: json['is_acknowledged'] == true || json['is_acknowledged'] == 'true',
      recordedAt: json['recorded_at'] != null
          ? DateTime.tryParse(json['recorded_at'].toString())
          : null,
    );
  }
}

// ─── Wearable device ────────────────────────────────────────
class DeviceInfo {
  final String deviceId;
  final String deviceName;
  final String status;
  final String? manufacturer;
  final String? modelNumber;
  final DateTime? lastSyncAt;

  DeviceInfo({
    required this.deviceId,
    required this.deviceName,
    required this.status,
    this.manufacturer,
    this.modelNumber,
    this.lastSyncAt,
  });

  factory DeviceInfo.fromJson(Map<String, dynamic> json) {
    return DeviceInfo(
      deviceId: json['device_id'] ?? '',
      deviceName: json['device_name'] ?? '',
      status: json['status'] ?? '',
      manufacturer: json['manufacturer'],
      modelNumber: json['model_number'],
      lastSyncAt: json['last_sync_at'] != null
          ? DateTime.tryParse(json['last_sync_at'].toString())
          : null,
    );
  }
}

// ─── Assigned hospital ──────────────────────────────────────
class MyHospitalInfo {
  final String hospitalId;
  final String name;
  final String address;
  final String city;
  final String phone;
  final String email;
  final String? logoUrl;
  final String description;
  final String locationUrl;

  MyHospitalInfo({
    required this.hospitalId,
    required this.name,
    required this.address,
    required this.city,
    required this.phone,
    required this.email,
    this.logoUrl,
    required this.description,
    required this.locationUrl,
  });

  factory MyHospitalInfo.fromJson(Map<String, dynamic> json) {
    return MyHospitalInfo(
      hospitalId: json['hospital_id'] ?? '',
      name: json['name'] ?? '',
      address: json['address'] ?? '',
      city: json['city'] ?? '',
      phone: json['phone'] ?? '',
      email: json['email'] ?? '',
      logoUrl: json['logo_url'],
      description: json['description'] ?? '',
      locationUrl: json['location_url'] ?? '',
    );
  }
}

// ─── Assigned doctor ────────────────────────────────────────
class MyDoctorInfo {
  final String doctorId;
  final String name;
  final String? photoUrl;
  final String gender;
  final String bio;
  final String workingDays;
  final String workingHours;
  final String specialization;
  final int yearsOfExperience;
  final num? performanceScore;
  final String hospitalName;

  MyDoctorInfo({
    required this.doctorId,
    required this.name,
    this.photoUrl,
    required this.gender,
    required this.bio,
    required this.workingDays,
    required this.workingHours,
    required this.specialization,
    required this.yearsOfExperience,
    this.performanceScore,
    required this.hospitalName,
  });

  factory MyDoctorInfo.fromJson(Map<String, dynamic> json) {
    return MyDoctorInfo(
      doctorId: json['doctor_id'] ?? '',
      name: json['name'] ?? '',
      photoUrl: json['photo_url'],
      gender: json['gender'] ?? '',
      bio: json['bio'] ?? '',
      workingDays: json['working_days'] ?? 'Sunday - Thursday',
      workingHours: json['working_hours'] ?? 'Not specified',
      specialization: json['specialization'] ?? 'General',
      yearsOfExperience: json['years_of_experience'] ?? 0,
      performanceScore: json['performance_score'],
      hospitalName: json['hospital_name'] ?? '',
    );
  }
}

// ─── Pending hospital request ───────────────────────────────
class PendingHospitalRequest {
  final String requestId;
  final String hospitalId;
  final String hospitalName;
  final String? hospitalLogo;
  final String hospitalCity;
  final String hospitalAddress;
  final DateTime? createdAt;

  PendingHospitalRequest({
    required this.requestId,
    required this.hospitalId,
    required this.hospitalName,
    this.hospitalLogo,
    required this.hospitalCity,
    required this.hospitalAddress,
    this.createdAt,
  });

  factory PendingHospitalRequest.fromJson(Map<String, dynamic> json) {
    return PendingHospitalRequest(
      requestId: json['request_id'] ?? '',
      hospitalId: json['hospital_id'] ?? '',
      hospitalName: json['hospital_name'] ?? '',
      hospitalLogo: json['hospital_logo'],
      hospitalCity: json['hospital_city'] ?? '',
      hospitalAddress: json['hospital_address'] ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
    );
  }
}

// ─── Pending doctor request ─────────────────────────────────
class PendingDoctorRequest {
  final String requestId;
  final String doctorId;
  final String doctorName;
  final String? doctorPhoto;
  final String specialization;
  final String hospitalName;
  final DateTime? createdAt;

  PendingDoctorRequest({
    required this.requestId,
    required this.doctorId,
    required this.doctorName,
    this.doctorPhoto,
    required this.specialization,
    required this.hospitalName,
    this.createdAt,
  });

  factory PendingDoctorRequest.fromJson(Map<String, dynamic> json) {
    return PendingDoctorRequest(
      requestId: json['request_id'] ?? '',
      doctorId: json['doctor_id'] ?? '',
      doctorName: json['doctor_name'] ?? '',
      doctorPhoto: json['doctor_photo'],
      specialization: json['specialization'] ?? 'General',
      hospitalName: json['hospital_name'] ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
    );
  }
}

// ─── Pending requests container ─────────────────────────────
class PendingRequests {
  final PendingHospitalRequest? hospital;
  final PendingDoctorRequest? doctor;

  PendingRequests({this.hospital, this.doctor});

  factory PendingRequests.fromJson(Map<String, dynamic> json) {
    return PendingRequests(
      hospital: json['hospital'] != null
          ? PendingHospitalRequest.fromJson(json['hospital'])
          : null,
      doctor: json['doctor'] != null
          ? PendingDoctorRequest.fromJson(json['doctor'])
          : null,
    );
  }
}

// ─── Recommended hospital (lightweight) ─────────────────────
class RecommendedHospital {
  final String hospitalId;
  final String name;
  final String address;
  final String city;
  final String? logoUrl;
  final String description;
  final String locationUrl;

  RecommendedHospital({
    required this.hospitalId,
    required this.name,
    required this.address,
    required this.city,
    this.logoUrl,
    required this.description,
    required this.locationUrl,
  });

  factory RecommendedHospital.fromJson(Map<String, dynamic> json) {
    return RecommendedHospital(
      hospitalId: json['hospital_id'] ?? '',
      name: json['name'] ?? '',
      address: json['address'] ?? '',
      city: json['city'] ?? '',
      logoUrl: json['logo_url'],
      description: json['description'] ?? '',
      locationUrl: json['location_url'] ?? '',
    );
  }
}

// ─── Recommended doctor (lightweight) ───────────────────────
class RecommendedDoctor {
  final String doctorId;
  final String name;
  final String? photoUrl;
  final String gender;
  final String specialization;
  final int yearsOfExperience;
  final num? performanceScore;
  final String hospitalId;
  final String hospitalName;

  RecommendedDoctor({
    required this.doctorId,
    required this.name,
    this.photoUrl,
    required this.gender,
    required this.specialization,
    required this.yearsOfExperience,
    this.performanceScore,
    required this.hospitalId,
    required this.hospitalName,
  });

  factory RecommendedDoctor.fromJson(Map<String, dynamic> json) {
    return RecommendedDoctor(
      doctorId: json['doctor_id'] ?? '',
      name: json['name'] ?? '',
      photoUrl: json['photo_url'],
      gender: json['gender'] ?? '',
      specialization: json['specialization'] ?? 'General',
      yearsOfExperience: json['years_of_experience'] ?? 0,
      performanceScore: json['performance_score'],
      hospitalId: json['hospital_id'] ?? '',
      hospitalName: json['hospital_name'] ?? '',
    );
  }
}

// ══════════════════════════════════════════════════════════════
// ROOT MODEL
// ══════════════════════════════════════════════════════════════
class PatientHomeModel {
  final String state; // no_hospital | hospital_pending | hospital_assigned | doctor_pending | fully_assigned
  final PatientInfo patient;
  final LatestReading? latestReading;
  final DeviceInfo? device;
  final MyHospitalInfo? myHospital;
  final MyDoctorInfo? myDoctor;
  final PendingRequests pendingRequests;
  final List<RecommendedHospital> recommendedHospitals;
  final List<RecommendedDoctor> recommendedDoctors;
  final int unreadNotifications;

  PatientHomeModel({
    required this.state,
    required this.patient,
    this.latestReading,
    this.device,
    this.myHospital,
    this.myDoctor,
    required this.pendingRequests,
    required this.recommendedHospitals,
    required this.recommendedDoctors,
    required this.unreadNotifications,
  });

  factory PatientHomeModel.fromJson(Map<String, dynamic> json) {
    final state = json['state'] ?? 'no_hospital';

    final MyHospitalInfo? myHospital;
    if (['hospital_assigned', 'doctor_pending', 'fully_assigned'].contains(state) &&
        json['my_hospital'] != null) {
      myHospital = MyHospitalInfo.fromJson(json['my_hospital']);
    } else {
      myHospital = null;
    }

    // Client-side guard: only parse myDoctor when state is fully_assigned
    // This prevents stale data from bleeding into earlier states
    final MyDoctorInfo? myDoctor;
    if (state == 'fully_assigned' && json['my_doctor'] != null) {
      myDoctor = MyDoctorInfo.fromJson(json['my_doctor']);
    } else {
      myDoctor = null;
    }

    return PatientHomeModel(
      state: state,
      patient: PatientInfo.fromJson(json['patient'] ?? {}),
      latestReading: json['latest_reading'] != null
          ? LatestReading.fromJson(json['latest_reading'])
          : null,
      device: json['device'] != null
          ? DeviceInfo.fromJson(json['device'])
          : null,
      myHospital: myHospital,
      myDoctor: myDoctor,
      pendingRequests: PendingRequests.fromJson(
        json['pending_requests'] ?? {},
      ),
      recommendedHospitals: _parseList<RecommendedHospital>(
        json['recommended_hospitals'],
        RecommendedHospital.fromJson,
      ),
      recommendedDoctors: _parseList<RecommendedDoctor>(
        json['recommended_doctors'],
        RecommendedDoctor.fromJson,
      ),
      unreadNotifications: json['unread_notifications'] ?? 0,
    );
  }

  /// Creates a shallow copy with selective field overrides.
  /// Used by the cubit to immutably update only the vitals reading
  /// without reconstructing the entire model.
  PatientHomeModel copyWith({
    String? state,
    PatientInfo? patient,
    LatestReading? latestReading,
    DeviceInfo? device,
    MyHospitalInfo? myHospital,
    MyDoctorInfo? myDoctor,
    PendingRequests? pendingRequests,
    List<RecommendedHospital>? recommendedHospitals,
    List<RecommendedDoctor>? recommendedDoctors,
    int? unreadNotifications,
  }) {
    return PatientHomeModel(
      state: state ?? this.state,
      patient: patient ?? this.patient,
      latestReading: latestReading ?? this.latestReading,
      device: device ?? this.device,
      myHospital: myHospital ?? this.myHospital,
      myDoctor: myDoctor ?? this.myDoctor,
      pendingRequests: pendingRequests ?? this.pendingRequests,
      recommendedHospitals: recommendedHospitals ?? this.recommendedHospitals,
      recommendedDoctors: recommendedDoctors ?? this.recommendedDoctors,
      unreadNotifications: unreadNotifications ?? this.unreadNotifications,
    );
  }

  /// Safe list parser – handles null / non-list gracefully
  static List<T> _parseList<T>(
    dynamic data,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    if (data == null || data is! List) return [];
    return data
        .whereType<Map<String, dynamic>>()
        .map((e) => fromJson(e))
        .toList();
  }
}
