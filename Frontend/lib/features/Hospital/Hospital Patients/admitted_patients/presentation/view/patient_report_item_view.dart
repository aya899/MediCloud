import 'package:flutter/material.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Patients/admitted_patients/presentation/view/widgets/medical_report_card.dart';

class PatientReportItemView extends StatelessWidget {
  const PatientReportItemView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            MedicalReportCard(
              reportTitle: "VEST",
              doctorName: "Priya Sharma",
              patientName: "Abdulrhman Ghandour",
              date: "20/2/2025",
              onViewPressed: () {},
            ),
            SizedBox(height: 10),
            MedicalReportCard(
              reportTitle: "VEST",
              doctorName: "Priya Sharma",
              patientName: "Abdulrhman Ghandour",
              date: "20/2/2025",
              onViewPressed: () {},
            ),
            const SizedBox(height: 50),
          ],
        ),
      ),
    );
  }
}
