class DoctorSessionDetailsModel {
  final String? sessionId;
  final String triggerSource;
  final String status;
  final String? severity;
  final String? startedAt;
  final String? completedAt;
  final String? doctorNotes;
  final String? doctorDecision;
  final bool patientDeclinedChat;
  final String? patientChatStatus;
  final String? symptomsSummary;
  final int? linkedReadingId;
  final List<String> availableActions;
  final SessionPatient? patient;
  final SessionLiveReading? triggerReading;
  final List<SessionLiveReading> liveReadings;
  final List<SessionChatMessage> chatMessages;
  final List<SessionRelative> relatives;
  final List<PatientSymptom> symptoms;
  final String? deviceHealth;
  final bool chatbotStarted;

  DoctorSessionDetailsModel({
    this.sessionId,
    required this.triggerSource,
    required this.status,
    this.severity,
    this.startedAt,
    this.completedAt,
    this.doctorNotes,
    this.doctorDecision,
    this.patientDeclinedChat = false,
    this.patientChatStatus,
    this.symptomsSummary,
    this.linkedReadingId,
    this.availableActions = const [],
    this.patient,
    this.triggerReading,
    this.liveReadings = const [],
    this.chatMessages = const [],
    this.relatives = const [],
    this.symptoms = const [],
    this.deviceHealth,
    this.chatbotStarted = false,
  });

  factory DoctorSessionDetailsModel.fromJson(Map<String, dynamic> json) {
    // Parse availableActions – can be a JSON string or a List
    List<String> actions = [];
    final rawActions = json['availableActions'];
    if (rawActions is List) {
      actions = rawActions.map((e) => e.toString()).toList();
    } else if (rawActions is String) {
      // Strip brackets and quotes, then split
      final cleaned = rawActions.replaceAll(RegExp(r'[\[\]"]'), '');
      actions = cleaned.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    }

    return DoctorSessionDetailsModel(
      sessionId: json['sessionId']?.toString(),
      triggerSource: json['triggerSource']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      severity: json['overallSeverity']?.toString(),
      startedAt: json['startedAt']?.toString(),
      completedAt: json['completedAt']?.toString(),
      doctorNotes: json['doctorNotes']?.toString(),
      doctorDecision: json['doctorDecision']?.toString(),
      patientDeclinedChat: json['patientDeclinedChat'] == true,
      patientChatStatus: json['patientChatStatus']?.toString(),
      symptomsSummary: json['symptomsSummary']?.toString(),
      linkedReadingId: json['linkedReadingId'] != null
          ? int.tryParse(json['linkedReadingId'].toString())
          : null,
      availableActions: actions,
      patient: json['patient'] != null
          ? SessionPatient.fromJson(json['patient'])
          : null,
      triggerReading: json['triggerReading'] != null
          ? SessionLiveReading.fromJson(json['triggerReading'])
          : null,
      liveReadings: (json['liveReadings'] as List<dynamic>?)
              ?.map((e) => SessionLiveReading.fromJson(e))
              .toList() ??
          [],
      chatMessages: (json['chatMessages'] as List<dynamic>?)
              ?.map((e) => SessionChatMessage.fromJson(e))
              .toList() ??
          [],
      relatives: (json['relatives'] as List<dynamic>?)
              ?.map((e) => SessionRelative.fromJson(e))
              .toList() ??
          [],
      symptoms: _parseSymptoms(json['symptoms']),
      deviceHealth: json['deviceHealth']?.toString() ?? json['device_health']?.toString(),
      chatbotStarted: json['chatbotStarted'] == true || json['chatbot_started'] == true,
    );
  }

  /// Safely parses the symptoms array from JSON.
  /// Handles cases where Supabase may return different collection types.
  static List<PatientSymptom> _parseSymptoms(dynamic raw) {
    if (raw == null) return [];
    if (raw is List) {
      return raw
          .where((e) => e != null)
          .map((e) {
            if (e is Map<String, dynamic>) {
              return PatientSymptom.fromJson(e);
            } else if (e is Map) {
              return PatientSymptom.fromJson(Map<String, dynamic>.from(e));
            }
            return null;
          })
          .where((e) => e != null)
          .cast<PatientSymptom>()
          .toList();
    }
    return [];
  }

  /// Whether the trigger source is from a wearable device
  bool get isWearable => triggerSource.toLowerCase().contains('wearable');

  /// Whether the trigger source is manual (patient-initiated)
  bool get isManual => triggerSource.toLowerCase() == 'manual';
}

class SessionLiveReading {
  final int heartRate;
  final double? spO2;
  final String status;
  final String recordedAt;

  SessionLiveReading({
    required this.heartRate,
    this.spO2,
    required this.status,
    required this.recordedAt,
  });

  factory SessionLiveReading.fromJson(Map<String, dynamic> json) {
    return SessionLiveReading(
      heartRate: int.tryParse(json['heartRate']?.toString() ?? '0') ?? 0,
      spO2: json['spO2'] != null
          ? double.tryParse(json['spO2'].toString())
          : null,
      status: json['status']?.toString() ?? '',
      recordedAt: json['recordedAt']?.toString() ?? '',
    );
  }

  /// Returns true if heart rate is outside the normal range (60-100 bpm)
  bool get isHeartRateAbnormal => heartRate < 60 || heartRate > 100;

  /// Returns true if SpO2 is below 95%
  bool get isSpO2Abnormal => spO2 != null && spO2! < 95;
}

class SessionPatient {
  final String patientId;
  final String firstName;
  final String lastName;
  final String? bloodType;
  final int age;
  final String? gender;
  final String? phone;
  final bool hasDiabetes;
  final bool hasHypertension;
  final bool isSmoker;

  SessionPatient({
    required this.patientId,
    required this.firstName,
    required this.lastName,
    this.bloodType,
    required this.age,
    this.gender,
    this.phone,
    required this.hasDiabetes,
    required this.hasHypertension,
    required this.isSmoker,
  });

  String get fullName => '$firstName $lastName'.trim();

  factory SessionPatient.fromJson(Map<String, dynamic> json) {
    return SessionPatient(
      patientId: json['patientId']?.toString() ?? '',
      firstName: json['firstName']?.toString() ?? '',
      lastName: json['lastName']?.toString() ?? '',
      bloodType: json['bloodType']?.toString(),
      age: int.tryParse(json['age']?.toString() ?? '0') ?? 0,
      gender: json['gender']?.toString(),
      phone: json['phone']?.toString(),
      hasDiabetes: json['hasDiabetes'] == true,
      hasHypertension: json['hasHypertension'] == true,
      isSmoker: json['isSmoker'] == true,
    );
  }
}

class SessionChatMessage {
  final String? responseId;
  final String? questionId;
  final String answer;
  final String createdAt;

  SessionChatMessage({
    this.responseId,
    this.questionId,
    required this.answer,
    required this.createdAt,
  });

  factory SessionChatMessage.fromJson(Map<String, dynamic> json) {
    return SessionChatMessage(
      responseId: json['responseId']?.toString(),
      questionId: json['questionId']?.toString(),
      answer: json['answer']?.toString() ?? '',
      createdAt: json['createdAt']?.toString() ?? '',
    );
  }
}

class SessionRelative {
  final String name;
  final String phone;
  final String relationship;

  SessionRelative({
    required this.name,
    required this.phone,
    required this.relationship,
  });

  factory SessionRelative.fromJson(Map<String, dynamic> json) {
    return SessionRelative(
      name: json['name']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      relationship: json['relationship']?.toString() ?? '',
    );
  }
}

class PatientSymptom {
  final String symptom;
  final String? answeredAt;

  PatientSymptom({
    required this.symptom,
    this.answeredAt,
  });

  factory PatientSymptom.fromJson(Map<String, dynamic> json) {
    return PatientSymptom(
      symptom: json['symptom']?.toString() ?? '',
      answeredAt: json['answeredAt']?.toString(),
    );
  }
}
