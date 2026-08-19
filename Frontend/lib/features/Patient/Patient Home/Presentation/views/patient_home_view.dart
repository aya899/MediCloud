import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Data/repos/patient_home_repo.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Presentation/view_model/patient_home_cubit.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Presentation/views/widgets/custome_drawer.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Presentation/views/widgets/patient_home_view_body.dart';

class PatientHomeView extends StatelessWidget {
  const PatientHomeView({super.key});

  static final GlobalKey<ScaffoldState> scaffoldKey =
      GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      // 1. تعريف الكيوبيت
      create: (context) => PatientHomeCubit(PatientHomeRepo())..fetchHome(),
      child: Scaffold(
        key: scaffoldKey,
        drawer: const CustomDrawer(),
        body: const PatientHomeViewBody(),
      ),
    );
  }
}
