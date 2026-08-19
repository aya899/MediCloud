// lib/features/Patient/Patient Auth/presentation/views/widgets/health_profile_header.dart

import 'package:flutter/material.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/constant.dart';

class HealthProfileHeader extends StatelessWidget {
  // ✅ أضفنا الـ Callback هنا عشان نستقبله من الـ Step3
  final VoidCallback onSelectAll;

  const HealthProfileHeader({super.key, required this.onSelectAll});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Do You Have Any Of The Following Conditions?",
          style: Styles.textStyle16.copyWith(
            color: const Color(0xff0D1B34),
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: onSelectAll, // 👈 تنفيذ الأمر عند الضغط
          child: Text(
            "Select All That Apply",
            style: Styles.textStyle16.copyWith(
              color: kPrimaryColor,
              fontWeight: FontWeight.w500,
              decoration:
                  TextDecoration
                      .underline, // شكل لينك عشان اليوزر يعرف إنه بيدوس
            ),
          ),
        ),
      ],
    );
  }
}
