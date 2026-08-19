import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/constant.dart';
// تأكد من استيراد الملف الرئيسي للـ Cubit (اللي فيه كلاس ChatbotCubit)
import 'package:medi_cloud_app/features/Patient/Chatbot/chatBot_cubit/cubit/chat_bot_cubit_cubit.dart';

class ChatbotOptionButton extends StatelessWidget {
  final String label;
  final bool value;
  final int questionId;

  const ChatbotOptionButton({
    super.key,
    required this.label,
    required this.value,
    required this.questionId,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        // 💡 تأكد إن الـ Cubit متاح في الـ Context فوق الـ ChatbotView
        onTap: () {
          context.read<ChatbotCubit>().sendAnswer(questionId, value);
        },
        child: Container(
          alignment: Alignment.center,
          height: 55,
          decoration: BoxDecoration(
            color: kPrimaryColor,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: kPrimaryColor.withOpacity(0.2),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ),
      ),
    );
  }
}
