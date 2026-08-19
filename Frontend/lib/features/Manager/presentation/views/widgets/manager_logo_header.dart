import 'package:flutter/material.dart';

class ManagerLogosHeader extends StatelessWidget {
  const ManagerLogosHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Image.asset('assets/images/uni_logo_for_report.jpeg', height: 60, width: 60, fit: BoxFit.contain),
        Image.asset('assets/images/medi_cloud_logo_for_report.jpeg', height: 70, width: 70, fit: BoxFit.contain),
        Image.asset('assets/images/faculty_logo_for_report.jpeg', height: 60, width: 60, fit: BoxFit.contain),
      ],
    );
  }
}