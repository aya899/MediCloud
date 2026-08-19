import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:medi_cloud_app/Core/utils/app_router.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Data/models/patient_home_model.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Presentation/views/widgets/custom_outline_button.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Doctor/Data/models/doctor_model.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Presentation/views/widgets/custom_list_view.dart';

class RecommendDoctorSection extends StatelessWidget {
  final List<RecommendedDoctor> doctors;

  /// When false, "follow up" buttons show a SnackBar instead of navigating
  final bool canRequestDoctor;

  /// The hospital ID of the current patient (for "See all" navigation)
  final String? myHospitalId;

  const RecommendDoctorSection({
    super.key,
    required this.doctors,
    required this.canRequestDoctor,
    this.myHospitalId,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // --- Header: Title & See All ---
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Recommend Doctor',
              style: Styles.textStyle20Bold.copyWith(color: kShadePrimaryColor),
            ),
            TextButton(
              onPressed: () {
                GoRouter.of(context).push(
                  AppRouter.kExploreDoctorsView,
                  extra: myHospitalId,
                );
              },
              child: Text(
                'See all',
                style: Styles.textStyle16.copyWith(
                  color: kSecondaryColor,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 15),

        // --- Doctor cards ---
        if (doctors.isEmpty)
          SizedBox(
            height: 145,
            child: Center(
              child: Text(
                'No doctors available.',
                style: Styles.textStyle14.copyWith(color: kGreyColor),
              ),
            ),
          )
        else
          CustomHorizontalListView(
            height: 145,
            itemCount: doctors.length,
            itemBuilder: (context, index) {
              return _RecommendDoctorCardFromModel(
                doctor: doctors[index],
                canRequest: canRequestDoctor,
              );
            },
          ),
      ],
    );
  }
}

/// Internal card that maps RecommendedDoctor → existing card design
class _RecommendDoctorCardFromModel extends StatelessWidget {
  final RecommendedDoctor doctor;
  final bool canRequest;

  const _RecommendDoctorCardFromModel({
    required this.doctor,
    required this.canRequest,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 310,
      height: 140,
      decoration: BoxDecoration(
        color: kWhiteColor,
        borderRadius: AppDecorations.borderRadius25,
        boxShadow: [AppDecorations.defaultShadow],
      ),
      child: Row(
        children: [
          // --- Doctor photo ---
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Container(
              width: 105,
              decoration: BoxDecoration(
                color: kPrimaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.only(
                  topLeft: AppDecorations.borderRadius25.topLeft,
                  bottomLeft: AppDecorations.borderRadius25.bottomLeft,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.only(
                  topLeft: AppDecorations.borderRadius25.topLeft,
                  bottomLeft: AppDecorations.borderRadius25.bottomLeft,
                ),
                child: (doctor.photoUrl != null && doctor.photoUrl!.isNotEmpty)
                    ? Image.network(
                        doctor.photoUrl!,
                        width: 105,
                        height: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => const Center(
                          child: Icon(Icons.person_rounded, size: 40, color: kPrimaryColor),
                        ),
                      )
                    : const Center(
                        child: Icon(Icons.person_rounded, size: 40, color: kPrimaryColor),
                      ),
              ),
            ),
          ),

          const SizedBox(width: 16),

          // --- Info & follow up button ---
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(
                top: 16.0,
                bottom: 16.0,
                right: 16.0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    doctor.name,
                    style: Styles.textStyle18Bold.copyWith(
                      color: kShadePrimaryColor,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    doctor.hospitalName,
                    style: Styles.textStyle14.copyWith(color: kGreyColor),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 38,
                    width: 100,
                    child: CustomOutlinedButton(
                      text: 'follow up',
                      onPressed: () {
                        if (!canRequest) {
                          // Show SnackBar: must join a hospital first
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text(
                                'You must join a hospital first.',
                              ),
                              behavior: SnackBarBehavior.floating,
                              backgroundColor: kShadePrimaryColor,
                              shape: RoundedRectangleBorder(
                                borderRadius: AppDecorations.borderRadius12,
                              ),
                            ),
                          );
                          return;
                        }

                        // Convert to DoctorModel for the details view
                        final doctorModel = DoctorModel(
                          doctorId: doctor.doctorId,
                          name: doctor.name,
                          gender: doctor.gender,
                          photoUrl: doctor.photoUrl,
                          workingDays: '',
                          workingHours: '',
                          specialization: doctor.specialization,
                          yearsOfExperience: doctor.yearsOfExperience,
                          performanceScore: doctor.performanceScore,
                          hospitalId: doctor.hospitalId,
                          hospitalName: doctor.hospitalName,
                        );

                        GoRouter.of(context).push(
                          AppRouter.kDoctorDetailsView,
                          extra: doctorModel,
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
