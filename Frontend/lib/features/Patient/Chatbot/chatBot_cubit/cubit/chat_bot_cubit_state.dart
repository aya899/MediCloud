part of 'chat_bot_cubit_cubit.dart';

@immutable
abstract class ChatbotState {}

// حالة شاشة الترحيب قبل البداية
class ChatbotWelcome extends ChatbotState {}

class ChatbotInitial extends ChatbotState {}

class ChatbotLoading extends ChatbotState {}

class ChatbotNewQuestionReceived extends ChatbotState {
  final ChatbotQuestion question;
  ChatbotNewQuestionReceived(this.question);
}

class ChatbotAwaitingAI extends ChatbotState {}

class ChatbotDiagnosisResult extends ChatbotState {
  final Map<String, dynamic> diagnosis;
  final double? riskScore;
  ChatbotDiagnosisResult({required this.diagnosis, this.riskScore});
}

// ─── Phase 3: Two distinct emergency-stop states ───────────────────────────

/// Emitted when a MANUAL self-assessment trips a gatekeeper.
/// The patient should see an advisory "we recommend seeking care" card —
/// NOT an ambulance/ER framing. The doctor may or may not have been notified
/// automatically depending on backend configuration.
class ManualAssessmentRecommendation extends ChatbotState {
  final Map<String, dynamic> diagnosis;
  final String sessionId;
  ManualAssessmentRecommendation({required this.diagnosis, required this.sessionId});
}

/// Emitted when a WEARABLE sensor alert session reaches emergency_stop.
/// The patient should see a calm informative panel confirming the doctor has
/// been notified by the backend automatically. No action buttons.
class WearableCriticalConfirmed extends ChatbotState {
  final Map<String, dynamic> diagnosis;
  final String sessionId;
  WearableCriticalConfirmed({required this.diagnosis, required this.sessionId});
}

class ChatbotError extends ChatbotState {
  final String message;
  ChatbotError(this.message);
}
