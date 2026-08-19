import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medi_cloud_app/Core/utils/app_router.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custome_inner_app_bar.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Patients/admitted_patients/cubit/hospital_admitted_patients_cubit.dart';
import 'widgets/admitted_patient_card.dart';

class HospitalPatientsView extends StatefulWidget {
  final bool? showAppBar;
  const HospitalPatientsView({super.key, this.showAppBar});

  @override
  State<HospitalPatientsView> createState() => _HospitalPatientsViewState();
}

class _HospitalPatientsViewState extends State<HospitalPatientsView> {
  @override
  void initState() {
    super.initState();
    // نداء الـ RPC لجلب الداتا
    context.read<HospitalAdmittedPatientsCubit>().fetchHospitalPatients();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF8F9FB),
      appBar: widget.showAppBar == true
          ? const CustomInnerAppBar(
              title: "Admitted Patients",
              showBackButton: false,
            )
          : null,
      body: Column(
        children: [
          Expanded(
            child: BlocBuilder<
              HospitalAdmittedPatientsCubit,
              HospitalAdmittedPatientsState
            >(
              builder: (context, state) {
                if (state is HospitalAdmittedPatientsLoading) {
                  return const Center(
                    child: CircularProgressIndicator(color: kPrimaryColor),
                  );
                } else if (state is HospitalAdmittedPatientsFailure) {
                  return Center(child: Text("Error: ${state.errMessage}"));
                } else if (state is HospitalAdmittedPatientsSuccess) {
                  if (state.patients.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.people_outline, size: 64, color: Colors.grey.shade400),
                          const SizedBox(height: 16),
                          Text("No Patients Found", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey.shade600)),
                          const SizedBox(height: 8),
                          Text("There are currently no admitted patients.", style: TextStyle(color: Colors.grey.shade500)),
                        ],
                      ),
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 20,
                    ),
                    itemCount: state.patients.length,
                    separatorBuilder:
                        (context, index) => const SizedBox(height: 16),
                    itemBuilder: (context, index) {
                      final patient = state.patients[index];

                      // ✅ استخراج اسم الدكتور المتابع من الداتا الحقيقية
                      String? assignedDocName;
                      if (patient.assignedDoctor != null &&
                          patient.assignedDoctor!['firstName'] != null) {
                        assignedDocName =
                            "Dr. ${patient.assignedDoctor!['firstName']} ${patient.assignedDoctor!['lastName']}";
                      }

                      return AdmittedPatientCard(
                        name: patient.fullName,
                        email: patient.email,
                        imageUrl: patient.photoUrl,
                        doctorName: assignedDocName, // ✅ تمرير الاسم للدزاين
                        onTap: () {
                          GoRouter.of(context).push(
                            AppRouter.kHospitalPatientProfileScreen,
                            extra: patient.patientId,
                          );
                        },
                      );
                    },
                  );
                }
                return const SizedBox();
              },
            ),
          ),
        ],
      ),
    );
  }
}
