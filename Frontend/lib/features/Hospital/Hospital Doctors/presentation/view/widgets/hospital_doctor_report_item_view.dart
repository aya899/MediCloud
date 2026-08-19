import 'package:flutter/material.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Patients/admitted_patients/presentation/view/widgets/medical_report_card.dart';

class HospitalDoctorReportItemView extends StatelessWidget {
  const HospitalDoctorReportItemView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          scrollDirection: Axis.vertical,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 8.0),
                child: Text(
                  "Request to send report",
                  style: Styles.textStyle20Bold,
                ),
              ),
              SizedBox(height: 10),
              MedicalReportCard(
                reportTitle: "VEST",
                doctorName: "Priya Sharma",
                patientName: "Abdulrhman Ghandour",
                date: "20/2/2025",
                onViewPressed: () {},
                cardColor: Color(0xffdadfeb),
              ),
              SizedBox(height: 10),
              MedicalReportCard(
                reportTitle: "VEST",
                doctorName: "Priya Sharma",
                patientName: "Abdulrhman Ghandour",
                date: "20/2/2025",
                onViewPressed: () {},
                cardColor: Color(0xffdadfeb),
              ),
              SizedBox(height: 21),
              Padding(
                padding: const EdgeInsets.only(left: 8.0),
                child: Text("Approved", style: Styles.textStyle20Bold),
              ),
              SizedBox(height: 10),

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
            ],
          ),
        ),
      ),
    );
  }
}
