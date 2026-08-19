import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Hospital/Presentation/view%20model/hospital_details_cubit.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Hospital/Presentation/view/widgets/explore/explore_hospital_body.dart';

// Import the Cubit and the Repos
import 'package:medi_cloud_app/features/Patient/Patient%20Hospital/Data/repos/hospital_repo.dart';
// --- 1. ضفنا استدعاء ريبو الدكاترة هنا ---
import 'package:medi_cloud_app/features/Patient/Patient%20Doctor/Data/repos/doctor_repo.dart';

class ExploreHospitalView extends StatelessWidget {
  const ExploreHospitalView({super.key});

  @override
  Widget build(BuildContext context) {
    // Wrap the Scaffold with BlocProvider
    return BlocProvider(
      // --- 2. التعديل هنا: ضفنا DoctorRepo() جوه الأقواس ---
      create:
          (context) =>
              HospitalDetailsCubit(HospitalRepo(), DoctorRepo())
                ..getHospitals(),
      child: const Scaffold(
        backgroundColor: kBackgroundColor,
        body: SafeArea(child: ExploreHospitalBody()),
      ),
    );
  }
}
