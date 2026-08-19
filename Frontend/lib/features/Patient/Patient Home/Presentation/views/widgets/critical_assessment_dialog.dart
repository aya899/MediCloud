import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Patient/Chatbot/chatBot_cubit/cubit/chat_bot_cubit_cubit.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Presentation/view_model/critical_alert_cubit.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Presentation/view_model/patient_main_screen_cubit.dart';

class CriticalAssessmentDialog extends StatelessWidget {
  final String sessionId;
  final String readingId;
  final int heartRate;
  final int bloodOxygen;

  const CriticalAssessmentDialog({
    super.key,
    required this.sessionId,
    required this.readingId,
    required this.heartRate,
    required this.bloodOxygen,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: AppDecorations.borderRadius25,
      ),
      elevation: 0,
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: kWhiteColor,
          borderRadius: AppDecorations.borderRadius25,
          boxShadow: [AppDecorations.defaultShadow],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // --- Header Icon ---
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: kErrorColor.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.warning_amber_rounded,
                color: kErrorColor,
                size: 40,
              ),
            ),
            const SizedBox(height: 20),

            // --- Title ---
            Text(
              'Abnormal reading detected!',
              textAlign: TextAlign.center,
              style: Styles.textStyle20Bold.copyWith(color: kErrorColor),
            ),
            const SizedBox(height: 12),

            // --- Subtitle ---
            Text(
              'Your recent vitals show unusual activity. We recommend an immediate health assessment.',
              textAlign: TextAlign.center,
              style: Styles.textStyle14.copyWith(color: kGreyColor),
            ),
            const SizedBox(height: 24),

            // --- Vitals Display ---
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: kBackgroundColor,
                borderRadius: AppDecorations.borderRadius16,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildVitalInfo('Heart Rate', '$heartRate', 'bpm'),
                  Container(width: 1, height: 40, color: kGreyColor.withValues(alpha: 0.2)),
                  _buildVitalInfo('SpO2', '$bloodOxygen', '%'),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // --- Action Buttons ---
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                onPressed: () {
                  // 1. Start critical session in Chatbot
                  context.read<ChatbotCubit>().startTriggeredSession(
                    sessionId: sessionId,
                    triggerSource: 'wearable_critical',
                    triggerReadingId: readingId,
                  );
                  // 2. Switch to Chatbot tab (Index 1)
                  context.read<PatientMainScreenCubit>().changeIndex(1);
                  // 3. Close dialog
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: kPrimaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: AppDecorations.borderRadius16,
                  ),
                  elevation: 0,
                ),
                child: Text(
                  'Start Assessment',
                  style: Styles.textStyle16Bold.copyWith(color: kWhiteColor),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: OutlinedButton(
                onPressed: () {
                  context.read<CriticalAlertCubit>().declineAlert(readingId);
                  Navigator.pop(context);
                },
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: kGreyColor),
                  shape: RoundedRectangleBorder(
                    borderRadius: AppDecorations.borderRadius16,
                  ),
                ),
                child: Text(
                  'Decline',
                  style: Styles.textStyle16.copyWith(color: kGreyColor),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVitalInfo(String label, String value, String unit) {
    return Column(
      children: [
        Text(
          label,
          style: Styles.textStyle12.copyWith(color: kGreyColor),
        ),
        const SizedBox(height: 4),
        Row(
          textBaseline: TextBaseline.alphabetic,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          children: [
            Text(
              value,
              style: Styles.textStyle22Bold.copyWith(color: kDarkTextColor),
            ),
            const SizedBox(width: 4),
            Text(
              unit,
              style: Styles.textStyle12.copyWith(color: kGreyColor),
            ),
          ],
        ),
      ],
    );
  }
}
