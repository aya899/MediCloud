import 'package:flutter/material.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Home/Presentation/view/widgets/info_field.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Doctors/presentation/view%20model/hospital_doctor_profile_model.dart';

class DoctorPersonalDetailsCard extends StatelessWidget {
  final HospitalDoctorProfileModel profile;
  const DoctorPersonalDetailsCard({super.key, required this.profile});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: InfoField(
                  label: "Specialization",
                  value: profile.specialization,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: InfoField(
                  label: "Experience",
                  value: "${profile.yearsOfExperience} Years",
                ),
              ),
            ],
          ),
          Row(
            children: [
              Expanded(
                child: InfoField(
                  label: "Phone Number",
                  value: profile.phoneNumber,
                ),
              ), // ✅ جديد
              const SizedBox(width: 12),
              Expanded(
                child: InfoField(label: "Birth Date", value: profile.birthDate),
              ), // ✅ جديد
            ],
          ),
          Row(
            children: [
              Expanded(
                child: InfoField(
                  label: "Syndicate No.",
                  value: profile.syndicateNumber,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: InfoField(label: "Status", value: profile.status),
              ), // ✅ جديد
            ],
          ),
          Row(
            children: [
              Expanded(
                child: InfoField(label: "Gender", value: profile.gender),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: InfoField(
                  label: "Performance",
                  value: "${profile.performanceScore}/5",
                ),
              ),
            ],
          ),
          InfoField(
            label: "Working Schedule",
            value:
                "${profile.workingHoursStart} - ${profile.workingHoursEnd} (${profile.workingDays})",
          ),
        ],
      ),
    );
  }
}
