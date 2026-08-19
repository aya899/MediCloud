import 'package:flutter/material.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Patients/Presentation/view/widgets/my_patients_view_body.dart';

class MyPatientsView extends StatelessWidget {
  const MyPatientsView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: kBackgroundColor,
      body: MyPatientsViewBody(),
    );
  }
}
