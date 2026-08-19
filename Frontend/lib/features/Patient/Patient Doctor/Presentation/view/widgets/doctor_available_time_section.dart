import 'package:flutter/material.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Doctor/Data/models/doctor_model.dart';

class DoctorAvailableTimeSection extends StatelessWidget {
  final DoctorModel doctor;

  const DoctorAvailableTimeSection({super.key, required this.doctor});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: AppDecorations.borderRadius25,
        boxShadow: [AppDecorations.defaultShadow],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Available Time',
            style: Styles.textStyle16Bold.copyWith(color: Colors.black87),
          ),
          const SizedBox(height: 12),
          Text(
            'Working Days : ${doctor.workingDays}\nWorking Hours : ${doctor.workingHours}',
            style: Styles.textStyle14.copyWith(color: kGreyColor, height: 1.6),
          ),
        ],
      ),
    );
  }
}