import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medi_cloud_app/Core/utils/app_router.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Doctors/cubit/hospital_doctor_patient_cubit.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Patients/admitted_patients/presentation/view/widgets/admitted_patient_card.dart';

class HospitalDoctorPatientsListView extends StatelessWidget {
  const HospitalDoctorPatientsListView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HospitalDoctorPatientCubit, HospitalDoctorPatientState>(
      builder: (context, state) {
        if (state is HospitalDoctorPatientLoading) {
          return const Center(child: CircularProgressIndicator());
        } else if (state is HospitalDoctorPatientFailure) {
          return Center(child: Text(state.errMessage));
        } else if (state is HospitalDoctorPatientSuccess) {
          if (state.patients.isEmpty) {
            return const Center(
              child: Text("No patients assigned to this doctor."),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: state.patients.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final patient = state.patients[index];
              return AdmittedPatientCard(
                name: patient.fullName,
                email: patient.email,
                imageUrl: patient.photoUrl,
                onTap: () {
                  if (patient.patientId.isNotEmpty) {
                    GoRouter.of(context).push(
                      AppRouter.kHospitalDoctorPatientProfileView,
                      extra: patient.patientId,
                    );
                  } else {
                    print("Error: Patient ID is empty!");
                  }
                },
              );
            },
          );
        }
        return const SizedBox();
      },
    );
  }
}
