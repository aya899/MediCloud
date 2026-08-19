import 'package:flutter/material.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Doctor/Data/models/doctor_model.dart';

class DoctorProfileHeader extends StatelessWidget {
  final DoctorModel doctor;

  const DoctorProfileHeader({super.key, required this.doctor});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // --- Doctor Image (Network with Fallback) ---
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            color: kPrimaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: (doctor.photoUrl != null && doctor.photoUrl!.isNotEmpty)
                ? Image.network(
                    doctor.photoUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => const Center(
                      child: Icon(Icons.person_rounded, size: 50, color: kPrimaryColor),
                    ),
                  )
                : const Center(
                    child: Icon(Icons.person_rounded, size: 50, color: kPrimaryColor),
                  ),
          ),
        ),
        const SizedBox(height: 16),
        
        // --- Doctor Name ---
        Text(
          doctor.name,
          style: Styles.textStyle18Bold.copyWith(color: Colors.black87),
        ),
        const SizedBox(height: 4),
        
        // --- Hospital Name / Specialization ---
        Text(
          '${doctor.specialization} • ${doctor.hospitalName}',
          style: Styles.textStyle14.copyWith(color: kGreyColor),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}