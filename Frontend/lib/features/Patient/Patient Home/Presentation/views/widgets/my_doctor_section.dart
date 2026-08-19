import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medi_cloud_app/Core/utils/app_router.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Patient/Patient Home/Data/models/patient_home_model.dart';
import 'package:medi_cloud_app/features/Patient/Patient Doctor/Data/models/doctor_model.dart';
import 'package:medi_cloud_app/features/Patient/Patient Home/Presentation/view_model/patient_home_cubit.dart';
import 'my_doc_hos_card.dart';

class MyDoctorSection extends StatelessWidget {
  final MyDoctorInfo doctor;

  const MyDoctorSection({super.key, required this.doctor});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // --- Section Title ---
        Text(
          'My Doctor',
          style: Styles.textStyle20Bold.copyWith(color: kShadePrimaryColor),
        ),
        const SizedBox(height: 15),

        // --- Doctor Card ---
        MyDocHosCard(
          imageAsset: doctor.photoUrl ?? '',
          title: doctor.name,
          subtitle: '${doctor.specialization} | ${doctor.hospitalName}',
          onTap: () {
            // Convert MyDoctorInfo to DoctorModel for the details page
            final doctorModel = DoctorModel(
              doctorId: doctor.doctorId,
              name: doctor.name,
              gender: doctor.gender,
              photoUrl: doctor.photoUrl,
              bio: doctor.bio,
              workingDays: doctor.workingDays,
              workingHours: doctor.workingHours,
              specialization: doctor.specialization,
              yearsOfExperience: doctor.yearsOfExperience,
              performanceScore: doctor.performanceScore,
              hospitalId: '',
              hospitalName: doctor.hospitalName,
            );

            GoRouter.of(context).push(
              AppRouter.kDoctorDetailsView,
              extra: {
                 'doctor': doctorModel,
                 'homeCubit': context.read<PatientHomeCubit>(),
              },
            );
          },
        ),
      ],
    );
  }
}