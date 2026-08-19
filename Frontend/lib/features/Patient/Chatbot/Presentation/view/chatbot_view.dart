import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:medi_cloud_app/features/Patient/Chatbot/Presentation/view/widgets/control_panel.dart';
import 'package:medi_cloud_app/features/Patient/Chatbot/Presentation/view/widgets/chat_bot_header.dart';
import 'package:medi_cloud_app/features/Patient/Chatbot/Presentation/view/widgets/chat_bot_result_summary.dart';
import 'package:medi_cloud_app/features/Patient/Chatbot/Presentation/view/widgets/chat_bot_welcome_screen.dart';
import 'package:medi_cloud_app/features/Patient/Chatbot/Presentation/view/widgets/chat_bubble.dart';
import 'package:medi_cloud_app/features/Patient/Chatbot/chatBot_cubit/cubit/chat_bot_cubit_cubit.dart';

class ChatbotView extends StatefulWidget {
  const ChatbotView({super.key});

  @override
  State<ChatbotView> createState() => _ChatbotViewState();
}

class _ChatbotViewState extends State<ChatbotView> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF8F9FB),
      body: SafeArea(
        child: BlocConsumer<ChatbotCubit, ChatbotState>(
          listener: (context, state) {
            if (state is ChatbotNewQuestionReceived ||
                state is ChatbotLoading ||
                state is WearableCriticalConfirmed ||
                state is ManualAssessmentRecommendation) {
              WidgetsBinding.instance.addPostFrameCallback(
                (_) => _scrollToBottom(),
              );
            }
            if (state is ChatbotError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: Colors.red,
                ),
              );
            }
          },
          builder: (context, state) {
            final cubit = context.read<ChatbotCubit>();

            if (state is ChatbotWelcome) {
              return ChatbotWelcomeScreen(
                onStart: () => context.read<ChatbotCubit>().initSession(),
              );
            }

            // Phase 3: Wearable safety notice — driven by cubit's public getter
            // (which itself derives from server response). Shown during active Q&A.
            final bool isWearableSession = cubit.isWearableCritical;
            final bool isTerminalState = state is WearableCriticalConfirmed ||
                state is ManualAssessmentRecommendation;

            return Column(
              children: [
                const SizedBox(height: 10),
                ChatbotHeader(onReset: () => _showResetConfirmation(context)),

                // Wearable safety banner (only during active Q&A, not terminal)
                if (isWearableSession && !isTerminalState) ...[
                  const SizedBox(height: 10),
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade50,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.orange.shade300),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.warning_amber_rounded,
                            color: Colors.orange.shade800, size: 24),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            "Please complete this assessment for your safety.",
                            style: TextStyle(
                              color: Colors.orange.shade900,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 20),
                Expanded(
                  child: ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: cubit.messages.length,
                    itemBuilder: (context, index) {
                      final msg = cubit.messages[index];
                      return ChatBubble(
                        message: msg.text,
                        isBot: msg.isBot,
                        time: msg.time,
                      );
                    },
                  ),
                ),

                if (state is ChatbotDiagnosisResult)
                  ChatbotResultSummary(state: state),

                // Phase 3: WEARABLE emergency — full red informative panel.
                // Doctor already notified by backend. No action required.
                if (state is WearableCriticalConfirmed)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      border: Border(
                        top: BorderSide(color: Colors.red.shade200, width: 2),
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.warning_amber_rounded,
                          color: Colors.red,
                          size: 48,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          "EMERGENCY",
                          style: TextStyle(
                            color: Colors.red,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "Your doctor has been notified automatically.\nPlease remain calm, do not move, and chew aspirin if available.",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.red.shade900,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  )

                // Phase 3: MANUAL advisory — calmer styling, no ambulance framing.
                else if (state is ManualAssessmentRecommendation)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade50,
                      border: Border(
                        top: BorderSide(color: Colors.orange.shade300, width: 2),
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.health_and_safety_outlined,
                          color: Colors.orange.shade700,
                          size: 48,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          "Medical Attention Recommended",
                          style: TextStyle(
                            color: Colors.orange.shade900,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "Based on your answers, we recommend contacting your doctor or seeking medical care as soon as possible.",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.orange.shade800,
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  )

                // Normal Q&A controls
                else
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.8),
                      border: Border(
                        top: BorderSide(color: Colors.grey.shade200),
                      ),
                    ),
                    child: ChatbotControlPanel(state: state),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent + 200,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  void _showResetConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Reset Assessment?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<ChatbotCubit>().resetChat();
            },
            child: const Text("Reset", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
