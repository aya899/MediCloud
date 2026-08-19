import 'package:flutter/material.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Home/Presentation/view/widgets/info_field.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Patients/join_requests/data/models/join_request_model.dart';

class JoinRequestDetailsCard extends StatelessWidget {
  final DetailedPatientProfile? profile;
  const JoinRequestDetailsCard({super.key, this.profile});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
      ),
      child: Column(
        children: [
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    children: [
                      const Text(
                        "Personal Details",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xff415FA6),
                        ),
                      ),
                      const SizedBox(height: 20),
                      InfoField(label: "Email", value: profile?.email ?? "N/A"),
                      InfoField(label: "Phone", value: profile?.phone ?? "N/A"),
                      InfoField(label: "National ID", value: profile?.nationalId ?? "N/A"),
                      InfoField(label: "Birth Date", value: profile?.birthDate ?? "N/A"),
                      InfoField(label: "Gender", value: profile?.gender ?? "N/A"),
                      InfoField(label: "Emergency", value: profile?.emergencyContact ?? "N/A"),
                    ],
                  ),
                ),
                VerticalDivider(
                  color: Colors.blue.shade100,
                  thickness: 1,
                  indent: 40,
                ),
                Expanded(
                  child: Column(
                    children: [
                      const Text(
                        "Health Profile",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xff415FA6),
                        ),
                      ),
                      const SizedBox(height: 20),
                      InfoField(label: "Height", value: profile?.height != null ? "${profile!.height} cm" : "N/A"),
                      InfoField(label: "Weight", value: profile?.weight != null ? "${profile!.weight} kg" : "N/A"),
                      InfoField(label: "Blood Type", value: profile?.bloodType?.toUpperCase() ?? "N/A"),
                      InfoField(label: "Diabetes", value: profile?.hasDiabetes == true ? "Yes" : "No"),
                      InfoField(label: "Hypertension", value: profile?.hasHypertension == true ? "Yes" : "No"),
                      InfoField(label: "Smoker", value: profile?.isSmoker == true ? "Yes" : "No"),
                      InfoField(label: "Resting BP", value: profile?.restingBpSystolic != null ? "${profile!.restingBpSystolic} mmHg" : "N/A"),
                      InfoField(label: "Cholesterol", value: profile?.cholesterolLevel != null ? "${profile!.cholesterolLevel} mg/dL" : "N/A"),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              profile?.isInsuranceVerified == true ? "Insurance Verified ✅" : "Insurance Not Verified",
              style: TextStyle(
                color: profile?.isInsuranceVerified == true ? Colors.green : Colors.red,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
