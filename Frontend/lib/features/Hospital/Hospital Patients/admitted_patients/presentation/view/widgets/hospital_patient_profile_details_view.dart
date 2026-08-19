import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:medi_cloud_app/Core/utils/app_router.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Doctors/presentation/view%20model/hospital_doctor_profile_model.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Doctors/presentation/view%20model/hospital_patient_profile_model.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Patients/admitted_patients/presentation/view/widgets/doctor_card.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Patients/admitted_patients/presentation/view/widgets/admitted_patient_info_header.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Patients/admitted_patients/presentation/view/widgets/admitted_details_card.dart';

class HospitalPatientProfileDetailsView extends StatelessWidget {
  final HospitalPatientProfileModel profile;
  const HospitalPatientProfileDetailsView({super.key, required this.profile});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: SingleChildScrollView(
        child: Column(
          children: [
            AdmittedPatientInfoHeader(profile: profile),
            const SizedBox(height: 20),
            AdmittedDetailsCard(profile: profile),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.only(left: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Text(
                    "Attending Doctors",
                    style: Styles.textStyle22Bold.copyWith(
                      color: kSecondaryColor,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            DoctorCard(
              // الاسم من الموديل
              name:
                  profile.assignedDoctor != null
                      ? "Dr. ${profile.assignedDoctor!['firstName']} ${profile.assignedDoctor!['lastName']}"
                      : "No assigned doctor",
              photoUrl: profile.assignedDoctor?['photoUrl'],

              confirmButton: InkWell(
                onTap: () {
                  if (profile.assignedDoctor != null) {
                    // ✅ بنحول الـ Map اللي جوه بروفايل المريض لموديل الدكتور
                    final doctorModel = HospitalDoctorProfileModel.fromJson(
                      profile.assignedDoctor!,
                    );

                    GoRouter.of(context).push(
                      AppRouter.kDoctorInfoDetailsView,
                      extra:
                          doctorModel, // دلوقتِ الإيرور هيختفي والراوتر هيستلمه صح
                    );
                  }
                },
                child: Container(
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xff415FA6),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    "View",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 50),
          ],
        ),
      ),
    );
  }
}
