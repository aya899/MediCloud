import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medi_cloud_app/Core/utils/app_router.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Patient/Patient Home/Data/models/patient_home_model.dart';
import 'package:medi_cloud_app/features/Patient/Patient Home/Presentation/view_model/patient_home_cubit.dart';
import 'my_doc_hos_card.dart';

class MyHospitalSection extends StatelessWidget {
  final MyHospitalInfo hospital;

  const MyHospitalSection({super.key, required this.hospital});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // --- Section Title ---
        Text(
          'My Hospital',
          style: Styles.textStyle20Bold.copyWith(color: kShadePrimaryColor),
        ),
        const SizedBox(height: 15),

        // --- Hospital Card ---
        MyDocHosCard(
          isHospital: true,
          imageAsset: hospital.logoUrl ?? '',
          title: hospital.name,
          subtitle: '${hospital.address}, ${hospital.city}',
          onTap: () {
            GoRouter.of(context).push(
               AppRouter.kMyHospitalDashboardView,
               extra: context.read<PatientHomeCubit>(),
            );
          },
        ),
      ],
    );
  }
}
