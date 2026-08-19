import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custome_app_bar.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Doctors/cubit/hospital_doctor_patient_profile_cubit.dart';

class HospitalDoctorPatientProfileView extends StatelessWidget {
  final String patientId;
  const HospitalDoctorPatientProfileView({super.key, required this.patientId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create:
          (context) =>
              HospitalDoctorPatientProfileCubit()
                ..fetchPatientProfile(patientId: patientId),
      child: Scaffold(
        backgroundColor: const Color(0xffF8F9FB),
        body: BlocBuilder<
          HospitalDoctorPatientProfileCubit,
          HospitalDoctorPatientProfileState
        >(
          builder: (context, state) {
            if (state is HospitalDoctorPatientProfileLoading) {
              return const Center(
                child: CircularProgressIndicator(color: kPrimaryColor),
              );
            } else if (state is HospitalDoctorPatientProfileFailure) {
              return Center(child: Text("Error: ${state.errMessage}"));
            } else if (state is HospitalDoctorPatientProfileSuccess) {
              final patient = state.patient;
              return Column(
                children: [
                  CustomAppBar(
                    title: "Patient Details",
                  ),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        // 1. الجزء العلوي (الاسم والايميل والصورة)
                        _buildPatientHeader(patient),
                        const SizedBox(height: 20),

                        // 2. كارت الإحصائيات (Summary) - جديد
                        _buildSummaryRow(patient.summary),
                        const SizedBox(height: 25),

                        const Text(
                          "Medical Overview",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: kSecondaryColor,
                          ),
                        ),

                        // 3. شبكة البيانات الصحية (تشمل الطول والوزن والضغط)
                        _buildMedicalGrid(patient),

                        // 4. بيانات الدكتور المتابع - جديد
                        if (patient.assignedDoctor != null) ...[
                          const Text(
                            "Assigned Doctor",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: kSecondaryColor,
                            ),
                          ),
                          const SizedBox(height: 12),
                          _buildDoctorCard(patient.assignedDoctor!),
                        ],
                      ],
                    ),
                  ),
                ],
              );
            }
            return const SizedBox();
          },
        ),
      ),
    );
  }

  // ويدجيت عرض الاسم والايميل
  Widget _buildPatientHeader(patient) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 35,
            backgroundImage:
                patient.photoUrl.isNotEmpty
                    ? NetworkImage(patient.photoUrl)
                    : null,
            child:
                patient.photoUrl.isEmpty
                    ? const Icon(Icons.person, size: 35)
                    : null,
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  patient.fullName,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                Text(
                  patient.email,
                  style: const TextStyle(color: Colors.grey, fontSize: 14),
                ), // الإيميل هنا
                Text(
                  patient.phoneNumber,
                  style: const TextStyle(color: kPrimaryColor, fontSize: 12),
                ), // رقم التليفون
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ويدجيت الإحصائيات (التحاليل، التقارير..)
  Widget _buildSummaryRow(Map<String, dynamic> summary) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _summaryItem(
          "Lab Results",
          summary['labResultsCount']?.toString() ?? "0",
          Colors.blue,
        ),
        _summaryItem(
          "Care Plans",
          summary['carePlansCount']?.toString() ?? "0",
          Colors.green,
        ),
        _summaryItem(
          "Pending",
          summary['pendingReports']?.toString() ?? "0",
          Colors.orange,
        ),
      ],
    );
  }

  Widget _summaryItem(String title, String count, Color color) {
    return Container(
      width: 100,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          Text(
            count,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(title, style: const TextStyle(fontSize: 10, color: Colors.grey)),
        ],
      ),
    );
  }

  // المربعات الطبية (تم إضافة الطول والوزن)
  Widget _buildMedicalGrid(patient) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      childAspectRatio: 2.2,
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      children: [
        _metricTile(
          "Blood Type",
          patient.bloodType,
          Icons.bloodtype,
          Colors.red,
        ),
        _metricTile(
          "Diabetes",
          patient.hasDiabetes ? "Positive" : "Negative",
          Icons.medication,
          Colors.orange,
        ),
        _metricTile(
          "Hypertension",
          patient.hasHypertension ? "Yes" : "No",
          Icons.monitor_heart,
          Colors.blue,
        ),
        _metricTile(
          "Weight",
          "${patient.weight ?? '--'} kg",
          Icons.fitness_center,
          Colors.blueGrey,
        ),
        _metricTile(
          "Height",
          "${patient.height ?? '--'} cm",
          Icons.height,
          Colors.indigo,
        ),
        _metricTile(
          "Insurance",
          patient.isInsuranceVerified ? "Verified" : "None",
          Icons.verified_user,
          Colors.green,
        ),
      ],
    );
  }

  // كارت الدكتور المتابع
  Widget _buildDoctorCard(Map<String, dynamic> doctor) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 25,
            backgroundImage:
                doctor['photoUrl'] != null
                    ? NetworkImage(doctor['photoUrl'])
                    : null,
            child:
                doctor['photoUrl'] == null
                    ? const Icon(Icons.person_pin)
                    : null,
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Dr. ${doctor['firstName']} ${doctor['lastName']}",
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                doctor['specialization'] ?? "General Physician",
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _metricTile(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 8),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  style: const TextStyle(fontSize: 10, color: Colors.grey),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
