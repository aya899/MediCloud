import 'package:flutter/material.dart';
// استدعاء الموديل
import 'package:medi_cloud_app/features/Patient/Patient%20Hospital/Data/models/hospital_model.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Hospital/Presentation/view/widgets/explore/success_hospital_join_view_body.dart';

class SuccessHospitalJoinView extends StatelessWidget {
  final HospitalModel hospital; // 1. ضفنا الموديل هنا

  const SuccessHospitalJoinView({super.key, required this.hospital});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        // 2. بنباصي الموديل للـ Body
        child: SuccessHospitalJoinViewBody(hospital: hospital), 
      ),
    );
  }
}