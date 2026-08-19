import 'package:supabase_flutter/supabase_flutter.dart';
import '../Presentation/view model/chat_bot_model.dart';

class ChatbotException implements Exception {
  final String message;
  ChatbotException(this.message);

  @override
  String toString() => message;
}

class ChatbotRepository {
  final SupabaseClient _client;

  ChatbotRepository({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  Future<ChatbotSessionResponse> initializeSession({
    required String triggerSource,
    String? triggerReadingId,
  }) async {
    try {
      final response = await _client.rpc(
        'initialize_chatbot_session',
        params: {
          'p_trigger_source': triggerSource,
          'p_trigger_reading_id':
              triggerReadingId != null ? int.tryParse(triggerReadingId) : null,
        },
      );

      final data = Map<String, dynamic>.from(response);
      return ChatbotSessionResponse.fromJson(data);
    } catch (e) {
      throw ChatbotException('Failed to initialize session: $e');
    }
  }

  Future<ChatbotSessionResponse> handleAnswer({
    required String sessionId,
    required int questionId,
    required bool answer,
  }) async {
    try {
      final response = await _client.rpc(
        'handle_chatbot_answer',
        params: {
          'p_session_id': sessionId,
          'p_question_id': questionId,
          'p_answer': answer,
        },
      );

      final data = Map<String, dynamic>.from(response);
      return ChatbotSessionResponse.fromJson(data);
    } catch (e) {
      throw ChatbotException('Failed to handle answer: $e');
    }
  }

  Future<bool> declineRecommendation(String readingId) async {
    try {
      final response = await _client.rpc(
        'decline_chatbot_recommendation',
        params: {'p_reading_id': readingId},
      );
      return response['success'] == true;
    } catch (e) {
      throw ChatbotException('Failed to decline recommendation: $e');
    }
  }

  Future<void> cancelSession(String sessionId) async {
    try {
      await _client.rpc(
        'cancel_chatbot_session',
        params: {'p_session_id': sessionId},
      );
    } catch (e) {
      throw ChatbotException('Failed to cancel session: $e');
    }
  }

  Future<Map<String, dynamic>> getSessionResult(String sessionId) async {
    try {
      final response = await _client.rpc(
        'get_session_result',
        params: {'p_session_id': sessionId},
      );
      return Map<String, dynamic>.from(response);
    } catch (e) {
      throw ChatbotException('Failed to get session result: $e');
    }
  }
}
