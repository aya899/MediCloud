import 'package:flutter/material.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Doctor/Presentation/view/widgets/doctor_details_view_body.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Doctor/Data/models/doctor_model.dart'; // استدعاء الموديل

class DoctorDetailsView extends StatelessWidget {
  final DoctorModel doctor; // 1. استقبال الموديل

  const DoctorDetailsView({super.key, required this.doctor});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackgroundColor,
      body: DoctorDetailsViewBody(doctor: doctor), // 2. تمريره للـ Body
    );
  }
}