import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medi_cloud_app/Core/utils/app_router.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custom_search_bar.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custome_app_bar.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Requests/Presentation/view/widgets/new_patient_card_details.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Lap/presentation/manager/hospital_patients_cubit/hospital_patients_cubit.dart';

class HospitalPatientsListView extends StatefulWidget {
  const HospitalPatientsListView({super.key});

  @override
  State<HospitalPatientsListView> createState() =>
      _HospitalPatientsListViewState();
}

class _HospitalPatientsListViewState extends State<HospitalPatientsListView> {
  @override
  void initState() {
    super.initState();
    context.read<HospitalPatientsCubit>().fetchPatients();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF8F9FB),
      body: Column(
        children: [
          const CustomAppBar(
            title: "Lab Results - Patients",
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: CustomSearchBar(
              hintText: "Search by Name or National ID",
              onChanged: (value) {
                context.read<HospitalPatientsCubit>().fetchPatients(
                  search: value,
                );
              },
            ),
          ),
          Expanded(
            child: BlocBuilder<HospitalPatientsCubit, HospitalPatientsState>(
              builder: (context, state) {
                if (state is HospitalPatientsLoading) {
                  return const Center(child: CircularProgressIndicator());
                } else if (state is HospitalPatientsSuccess) {
                  if (state.patients.isEmpty) {
                    return const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.person_off, size: 64, color: kGreyColor),
                          SizedBox(height: 16),
                          Text(
                            "No patients found.",
                            style: TextStyle(color: kGreyColor),
                          ),
                        ],
                      ),
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 8,
                    ),
                    itemCount: state.patients.length,
                    separatorBuilder:
                        (context, index) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final patient = state.patients[index];
                      return NewPatientCard(
                        name: patient.fullName, // أو الاسم اللي عندك
                        subTitle:
                            "ID: ${patient.nationalId}", // ✅ غيرنا email لـ subTitle
                        imagePath: 'assets/images/user.png',
                        buttonText: 'Select',
                        onTap: () {
                          GoRouter.of(context).push(
                            AppRouter.kUploadingReportView,
                            extra: patient.patientId,
                          );
                        },
                      );
                    },
                  );
                } else if (state is HospitalPatientsFailure) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Text(
                        "Error: ${state.errMessage}",
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                  );
                }
                return const Center(
                  child: Text("Start searching for patients."),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
