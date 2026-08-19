import 'package:bloc/bloc.dart';
import 'package:intl/intl.dart';
import 'package:medi_cloud_app/features/Patient/Chatbot/Presentation/view%20model/chat_bot_model.dart';
import 'package:medi_cloud_app/features/Patient/Chatbot/data/chatbot_repository.dart';
import 'package:meta/meta.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'chat_bot_cubit_state.dart';

class MessageModel {
  final String text;
  final bool isBot;
  final String time;
  MessageModel({required this.text, required this.isBot, required this.time});
}

class ChatbotCubit extends Cubit<ChatbotState> {
  final ChatbotRepository _repository;

  // ── Session state ──────────────────────────────────────────────────────────
  String? currentSessionId;

  /// The trigger source we requested. Used as a fallback if the backend
  /// does not yet echo trigger_source in its response.
  // BACKEND-TODO: initialize_chatbot_session should return trigger_source
  String? _requestedTriggerSource;

  /// True when the current session was triggered by a wearable sensor.
  /// Derived from server response (preferred) or request arg (fallback).
  bool _isWearableCritical = false;

  /// Public read-only access for the UI layer.
  bool get isWearableCritical => _isWearableCritical;

  bool _isBootstrapping = false; // latch — prevents concurrent duplicate inits
  List<MessageModel> messages = [];

  ChatbotCubit(this._repository) : super(ChatbotWelcome());

  void _addMessage(String text, bool isBot) {
    final String formattedTime = DateFormat('jm').format(DateTime.now());
    messages.add(MessageModel(text: text, isBot: isBot, time: formattedTime));
  }

  void _handleSessionResponse(ChatbotSessionResponse response) {
    if (!response.success) {
      emit(ChatbotError(response.error ?? 'Unknown error'));
      return;
    }

    // Phase 2: Prefer server-echoed trigger_source; fall back to requested arg.
    // BACKEND-TODO: initialize_chatbot_session should return trigger_source
    final resolvedSource = response.triggerSource ?? _requestedTriggerSource;
    _isWearableCritical = resolvedSource?.contains('wearable') ?? false;

    // Phase 2: Trust canonical session id from the RPC (not the dialog hint).
    currentSessionId = response.sessionId ?? currentSessionId;

    // Phase 2: Honor is_resume — do NOT clear messages if resuming.
    // BACKEND-TODO: handle_chatbot_answer should return resume fields if needed
    // For a fresh session, messages were already cleared by the caller.

    switch (response.status) {
      case 'next_question':
        if (response.nextQuestion != null) {
          _addMessage(response.nextQuestion!.questionText, true);
          emit(ChatbotNewQuestionReceived(response.nextQuestion!));
        }
        break;

      case 'emergency_stop':
        // Phase 3: Branch into two distinct states based on flow type.
        final diagnosis = response.diagnosis ?? {};
        final sessionId = currentSessionId ?? '';
        _addMessage(
          "EMERGENCY: ${diagnosis['diagnosis_name'] ?? 'Critical Condition'}",
          true,
        );
        if (_isWearableCritical) {
          emit(WearableCriticalConfirmed(diagnosis: diagnosis, sessionId: sessionId));
        } else {
          emit(ManualAssessmentRecommendation(diagnosis: diagnosis, sessionId: sessionId));
        }
        break;

      case 'awaiting_ai':
        _addMessage("Symptom assessment complete. Running AI...", true);
        emit(ChatbotAwaitingAI());
        runAIDiagnosis();
        break;

      default:
        emit(ChatbotError("Unexpected session status: ${response.status}"));
    }
  }

  /// 🏥 Start a session triggered by an external wearable alert.
  Future<void> startTriggeredSession({
    required String sessionId,
    required String triggerSource,
    required String triggerReadingId,
  }) async {
    // Guard: prevent stacking a new triggered session if already bootstrapping.
    if (_isBootstrapping) return;
    _isBootstrapping = true;

    emit(ChatbotLoading());
    messages.clear();
    // Treat the passed sessionId as a hint only; the RPC response is canonical.
    currentSessionId = sessionId;
    _requestedTriggerSource = triggerSource;

    _addMessage("Emergency Assessment Triggered: Heart reading status CRITICAL.", true);

    try {
      final response = await _repository.initializeSession(
        triggerSource: triggerSource,
        triggerReadingId: triggerReadingId,
      );
      // Phase 2: canonical session id from RPC overrides the hint.
      if (response.sessionId != null) {
        currentSessionId = response.sessionId;
      }
      _handleSessionResponse(response);
    } catch (e) {
      emit(ChatbotError(e.toString()));
    } finally {
      _isBootstrapping = false;
    }
  }

  /// Manual session — called only on explicit user tap in the welcome screen.
  Future<void> initSession() async {
    // Guard: prevent concurrent duplicate manual inits.
    if (_isBootstrapping) return;
    _isBootstrapping = true;
    _requestedTriggerSource = 'manual';
    emit(ChatbotLoading());
    try {
      final response = await _repository.initializeSession(
        triggerSource: 'manual',
      );
      // Phase 2: Honor is_resume — do not clear messages if this is a resume.
      if (!response.isResume) {
        messages.clear();
      }
      _handleSessionResponse(response);
    } catch (e) {
      emit(ChatbotError("Connection error: ${e.toString()}"));
    } finally {
      _isBootstrapping = false;
    }
  }

  Future<void> sendAnswer(int questionId, bool answer) async {
    if (currentSessionId == null) return;

    _addMessage(answer ? "Yes" : "No", false);
    emit(ChatbotLoading());

    try {
      final response = await _repository.handleAnswer(
        sessionId: currentSessionId!,
        questionId: questionId,
        answer: answer,
      );
      _handleSessionResponse(response);
    } catch (e) {
      emit(ChatbotError(e.toString()));
    }
  }

  Future<void> resetChat() async {
    if (_isBootstrapping) return;
    emit(ChatbotLoading());
    try {
      if (currentSessionId != null) {
        await _repository.cancelSession(currentSessionId!);
      }
      messages.clear();
      currentSessionId = null;
      _requestedTriggerSource = null;
      _isWearableCritical = false;
      emit(ChatbotWelcome());
    } catch (e) {
      emit(ChatbotError("Reset failed"));
    }
  }

  Future<void> runAIDiagnosis() async {
    if (currentSessionId == null) {
      emit(ChatbotError("Cannot run AI: invalid session."));
      return;
    }

    try {
      // AI diagnosis edge function call is kept in the cubit as it is an
      // edge function invocation rather than a standard RPC.
      final supabase = Supabase.instance.client;
      await supabase.functions.invoke(
        'ai-diagnosis',
        body: {
          'session_id': currentSessionId,
          'patient_id': supabase.auth.currentUser?.id,
        },
      );
      await getSessionFinalResult();
    } catch (e) {
      emit(ChatbotError("AI Analysis failed"));
    }
  }

  Future<void> getSessionFinalResult() async {
    try {
      final data = await _repository.getSessionResult(currentSessionId!);

      if (data['success'] == true) {
        emit(
          ChatbotDiagnosisResult(
            diagnosis: data['diagnosis'] != null
                ? Map<String, dynamic>.from(data['diagnosis'])
                : {},
            riskScore: (data['probability_score'] as num?)?.toDouble(),
          ),
        );
      } else {
        emit(ChatbotError(data['error']?.toString() ?? "Error fetching final results"));
      }
    } catch (e) {
      emit(ChatbotError("Error fetching final results: $e"));
    }
  }
}
