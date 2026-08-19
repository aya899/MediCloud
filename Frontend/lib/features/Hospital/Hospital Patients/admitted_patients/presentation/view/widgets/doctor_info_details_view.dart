import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custome_app_bar.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Patients/admitted_patients/cubit/admitted_patient_doctor_profile_details_cubit.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Patients/admitted_patients/presentation/view/widgets/doctor_card.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Patients/admitted_patients/presentation/view/widgets/doctor_personal_details_card.dart';

class DoctorInfoDetailsView extends StatelessWidget {
  final String doctorId;

  const DoctorInfoDetailsView({super.key, required this.doctorId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create:
          (context) =>
              AdmittedPatientDoctorProfileDetailsCubit()
                ..fetchDoctorProfile(doctorId: doctorId),
      child: Scaffold(
        backgroundColor: const Color(0xffF8F9FB),
        body: Column(
          children: [
            const CustomAppBar(
              title: "Doctor Profile",
            ),
            Expanded(
              child: BlocBuilder<
                AdmittedPatientDoctorProfileDetailsCubit,
                AdmittedPatientDoctorProfileDetailsState
              >(
                builder: (context, state) {
                  if (state is AdmittedPatientDoctorProfileDetailsLoading) {
                    return const Center(
                      child: CircularProgressIndicator(color: kPrimaryColor),
                    );
                  } else if (state
                      is AdmittedPatientDoctorProfileDetailsFailure) {
                    return Center(child: Text("Error: ${state.errMessage}"));
                  } else if (state
                      is AdmittedPatientDoctorProfileDetailsSuccess) {
                    final profileData = state.profile;
                    return SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          DoctorCard(
                            name: profileData.fullName,
                            email: profileData.email,
                            photoUrl: profileData.photoUrl,
                          ),
                          const SizedBox(height: 20),
                          const Text(
                            "Full Professional Profile",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: kSecondaryColor,
                            ),
                          ),
                          const SizedBox(height: 10),
                          DoctorPersonalDetailsCard(profile: profileData),
                          const SizedBox(height: 20),
                          if (profileData.bio.isNotEmpty &&
                              profileData.bio != 'N/A') ...[
                            const Text(
                              "About Doctor",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: kSecondaryColor,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.all(12),
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                profileData.bio,
                                style: const TextStyle(
                                  color: Colors.grey,
                                  height: 1.5,
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(height: 30),
                        ],
                      ),
                    );
                  }
                  return const SizedBox();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
