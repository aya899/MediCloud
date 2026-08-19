class ChatbotQuestion {
  final int questionId;
  final String questionText;
  final String category;
  final bool isGatekeeper;

  ChatbotQuestion({
    required this.questionId,
    required this.questionText,
    required this.category,
    required this.isGatekeeper,
  });

  factory ChatbotQuestion.fromJson(Map<String, dynamic> json) {
    return ChatbotQuestion(
      questionId: (json['question_id'] as num?)?.toInt() ?? 0,
      questionText: json['question_text']?.toString() ?? '',
      category: json['category']?.toString() ?? 'general',
      isGatekeeper: json['is_gatekeeper'] == true,
    );
  }
}

class ChatbotSessionResponse {
  final bool success;
  final String? sessionId;
  final bool isResume;
  final String status;

  /// Echo of trigger_source from the backend. Optional — may be null if the
  /// backend does not yet return this field.
  // BACKEND-TODO: initialize_chatbot_session should return trigger_source
  final String? triggerSource;

  final ChatbotQuestion? nextQuestion;
  final Map<String, dynamic>? diagnosis;
  final String? error;

  ChatbotSessionResponse({
    required this.success,
    this.sessionId,
    required this.isResume,
    required this.status,
    this.triggerSource,
    this.nextQuestion,
    this.diagnosis,
    this.error,
  });

  factory ChatbotSessionResponse.fromJson(Map<String, dynamic> json) {
    return ChatbotSessionResponse(
      success: json['success'] == true,
      sessionId: json['session_id']?.toString(),
      isResume: json['is_resume'] == true,
      // Defensive: default to 'next_question' when status is absent but a
      // question is present (backend omits status on fresh sessions).
      status: json['status']?.toString() ??
          (json['next_question'] != null ? 'next_question' : 'error'),
      // BACKEND-TODO: initialize_chatbot_session should return trigger_source
      triggerSource: json['trigger_source']?.toString(),
      nextQuestion: json['next_question'] != null
          ? ChatbotQuestion.fromJson(
              Map<String, dynamic>.from(json['next_question']))
          : null,
      diagnosis: json['diagnosis'] != null
          ? Map<String, dynamic>.from(json['diagnosis'])
          : null,
      error: json['error']?.toString(),
    );
  }
}
