import 'package:flutter/material.dart';
import 'package:medi_cloud_app/Core/utils/app_images.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Doctors/presentation/view%20model/hospital_patient_profile_model.dart';

class AdmittedPatientInfoHeader extends StatelessWidget {
  final HospitalPatientProfileModel profile; // ✅ تم التغيير لموديل
  const AdmittedPatientInfoHeader({super.key, required this.profile});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 35,
            backgroundColor: kPrimaryColor.withOpacity(0.1),
            backgroundImage:
                profile.photoUrl.isNotEmpty
                    ? NetworkImage(profile.photoUrl)
                    : const AssetImage(Assets.imagesUser) as ImageProvider,
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                profile.fullName,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                profile.email,
                style: TextStyle(
                  color: kSecondaryColor.withOpacity(0.5),
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
