import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:medi_cloud_app/Core/utils/app_router.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custom_button.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custom_success_card.dart';
// استدعاء الموديل
import 'package:medi_cloud_app/features/Patient/Patient%20Hospital/Data/models/hospital_model.dart';

class SuccessHospitalJoinViewBody extends StatelessWidget {
  final HospitalModel hospital; // 1. نستقبل الموديل هنا

  const SuccessHospitalJoinViewBody({super.key, required this.hospital});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // --- 1. الكارت الكاستم بتاعنا ---
          CustomSuccessCard(
            // 2. خلينا الرسالة ديناميك باسم المستشفى
            message: 'Your request to join\n${hospital.name}\nhas been successful',
          ),
          
          const SizedBox(height: 15),
          
          // Subtitle explaining they must wait
          const Text(
            'You can select a doctor after the hospital approves your request.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey,
              fontSize: 14,
            ),
          ),
          
          const SizedBox(height: 35),
          
          // --- 2. الزرار ---
          SizedBox(
            width: 250, 
            child: CustomButton(
              text: 'Return to Home', // Changed text
              onPressed: () {
                 // Navigate completely back to Home
                 GoRouter.of(context).go(AppRouter.kPatientMainScreen);
              },
            ),
          ),
        ],
      ),
    );
  }
}