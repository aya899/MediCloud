import 'package:flutter/material.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Patient/Chatbot/chatBot_cubit/cubit/chat_bot_cubit_cubit.dart';

class ChatbotResultSummary extends StatelessWidget {
  final ChatbotDiagnosisResult state;

  const ChatbotResultSummary({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final diagnosisName = state.diagnosis['diagnosis_name'] ?? "Unknown";
    final severity = state.diagnosis['severity'] ?? "N/A";
    final recommendation =
        state.diagnosis['recommendation'] ??
        "Please consult a doctor for further advice.";

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
        border: Border.all(
          color:
              severity == 'critical'
                  ? Colors.red
                  : kPrimaryColor.withOpacity(0.3),
          width: 2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.assignment_turned_in, color: kPrimaryColor),
              const SizedBox(width: 10),
              Text("Medical Assessment", style: Styles.textStyle18Bold),
            ],
          ),
          const Divider(height: 30),

          _buildResultRow("Diagnosis:", diagnosisName, isBold: true),

          _buildResultRow(
            "Severity:",
            severity.toUpperCase(),
            textColor: severity == 'critical' ? Colors.red : Colors.orange,
          ),

          if (state.riskScore != null)
            _buildResultRow(
              "Confidence:",
              "${(state.riskScore! * 100).toStringAsFixed(1)}%",
            ),

          const SizedBox(height: 15),

          Text(
            "Recommendation:",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.grey[700],
            ),
          ),
          const SizedBox(height: 5),
          Text(
            recommendation,
            style: const TextStyle(fontSize: 14, color: Colors.black87),
          ),
        ],
      ),
    );
  }

  Widget _buildResultRow(
    String label,
    String value, {
    Color? textColor,
    bool isBold = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey[600])),
          Text(
            value,
            style: TextStyle(
              color: textColor ?? Colors.black,
              fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
