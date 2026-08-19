import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:medi_cloud_app/Core/utils/app_router.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Home/Presentation/view/widgets/info_field.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Doctors/presentation/view%20model/hospital_patient_profile_model.dart';

class AdmittedDetailsCard extends StatelessWidget {
  final HospitalPatientProfileModel profile; // ✅ تم التغيير لموديل
  const AdmittedDetailsCard({super.key, required this.profile});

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
                        "Patient Details",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xff415FA6),
                        ),
                      ),
                      const SizedBox(height: 20),
                      InfoField(label: "Email", value: profile.email),
                      InfoField(label: "Phone", value: profile.phoneNumber),
                      InfoField(label: "Birth Date", value: profile.birthDate),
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
                        "Clinical Snapshot",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xff415FA6),
                        ),
                      ),
                      const SizedBox(height: 20),
                      InfoField(
                        label: "Blood Type",
                        value: profile.bloodType.toUpperCase(),
                      ),
                      InfoField(
                        label: "Diabetes",
                        value: profile.hasDiabetes ? "Yes" : "No",
                      ),
                      InfoField(
                        label: "Hypertension",
                        value: profile.hasHypertension ? "Yes" : "No",
                      ),
                      InfoField(
                        label: "Smoker",
                        value: profile.isSmoker ? "Yes" : "No",
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Align(
            alignment: Alignment.centerLeft,
            child: InkWell(
              onTap: () {
                if (profile.isInsuranceVerified) {
                  GoRouter.of(context).push(
                    AppRouter.kInsuranceDetailsView,
                    extra: profile.patientId, // ✅ لازم نبعت الـ ID هنا كـ extra
                  );
                }
              },
              child: Text(
                profile.isInsuranceVerified
                    ? "View Insurance Details"
                    : "There is no verified insurance",
                style: TextStyle(
                  color:
                      profile.isInsuranceVerified
                          ? Colors.green
                          : kPrimaryColor,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  decoration:
                      profile.isInsuranceVerified
                          ? TextDecoration.underline
                          : TextDecoration.none,
                  decorationColor: Colors.green,
                  decorationThickness: 2,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
