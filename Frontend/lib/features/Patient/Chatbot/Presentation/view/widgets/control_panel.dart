import 'package:flutter/material.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Patient/Chatbot/Presentation/view/widgets/option_button.dart';
import 'package:medi_cloud_app/features/Patient/Chatbot/chatBot_cubit/cubit/chat_bot_cubit_cubit.dart';

class ChatbotControlPanel extends StatelessWidget {
  final ChatbotState state;

  const ChatbotControlPanel({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    // 1. حالة التحميل أو انتظار الـ AI
    if (state is ChatbotLoading || state is ChatbotAwaitingAI) {
      return const SizedBox(
        height: 60,
        child: Center(child: CircularProgressIndicator(color: kPrimaryColor)),
      );
    }

    // 2. حالة استقبال سؤال جديد (عرض الزراير)
    if (state is ChatbotNewQuestionReceived) {
      // بنستخدم (state as ChatbotNewQuestionReceived) عشان Dart يفهم إننا جوه الحالة دي ويقرأ questionId
      final questionId =
          (state as ChatbotNewQuestionReceived).question.questionId;

      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Row(
          children: [
            ChatbotOptionButton(
              label: "Yes",
              value: true,
              questionId: questionId,
            ),
            const SizedBox(width: 20),
            ChatbotOptionButton(
              label: "No",
              value: false,
              questionId: questionId,
            ),
          ],
        ),
      );
    }

    // 3. الحالة الافتراضية (لو مفيش سؤال أو خلصنا)
    return const SizedBox(height: 10);
  }
}
