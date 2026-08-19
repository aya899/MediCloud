import 'package:flutter/material.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Doctors/presentation/view%20model/hospital_doctor_profile_model.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Patients/admitted_patients/presentation/view/widgets/doctor_card.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Patients/admitted_patients/presentation/view/widgets/doctor_personal_details_card.dart';

class HospitalDoctorProfileItemView extends StatelessWidget {
  final HospitalDoctorProfileModel profile; // ✅ استلام الموديل

  const HospitalDoctorProfileItemView({super.key, required this.profile});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(12.0),
      child: Column(
        children: [
          // كارت الدكتور العلوي (الاسم، الايميل، الصورة)
          DoctorCard(name: profile.fullName, email: profile.email),

          const SizedBox(height: 15),

          // كارت التفاصيل الشخصية والمهنية
          DoctorPersonalDetailsCard(profile: profile),
        ],
      ),
    );
  }
}
