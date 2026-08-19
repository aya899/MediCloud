import 'package:flutter/material.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custom_expandable_section.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custome_app_bar.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Doctor/Data/models/doctor_model.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Doctor/Presentation/view/widgets/follow_doc_boutton.dart';
import 'doctor_profile_header.dart';
import 'doctor_available_time_section.dart';

class DoctorDetailsViewBody extends StatelessWidget {
  final DoctorModel doctor; // 1. استقبال الموديل

  const DoctorDetailsViewBody({super.key, required this.doctor});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const CustomAppBar(
          title: 'Doctor Profile',
          iconColor: kShadePrimaryColor,
          textColor: kShadePrimaryColor,
        ),
        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              children: [
                const SizedBox(height: 24),
                // 2. تمرير الموديل للهيدر
                DoctorProfileHeader(doctor: doctor), 
                const SizedBox(height: 12),
                // 3. تمرير الـ Bio
                CustomExpandableSection(
                  title: 'About Me',
                  fullText: doctor.bio ?? 'No biography available for this doctor.',
                ),
                const SizedBox(height: 16),
                // 4. تمرير أوقات العمل
                DoctorAvailableTimeSection(doctor: doctor),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
        // 5. تمرير الموديل لزرار المتابعة عشان نعرض اسمه في الـ Dialog
        FollowDocB(doctor: doctor),
      ],
    );
  }
}