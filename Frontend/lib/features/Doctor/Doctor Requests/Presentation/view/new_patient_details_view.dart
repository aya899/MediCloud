import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medi_cloud_app/Core/utils/app_images.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custome_inner_app_bar.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Patients/Presentation/view/widgets/patient_profile_details.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Patients/Presentation/view/widgets/patient_profile_header.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Requests/cubit/doctor_follow_up_cubit.dart';

class NewPatientFollowUpRequestDetailsView extends StatelessWidget {
  final String requestId;

  const NewPatientFollowUpRequestDetailsView({
    super.key,
    required this.requestId,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create:
          (context) =>
              DoctorFollowUpCubit()..fetchPatientDetails(requestId: requestId),
      child: BlocListener<DoctorFollowUpCubit, DoctorFollowUpState>(
        listener: (context, state) {
          if (state is DoctorActionSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.green,
                behavior: SnackBarBehavior.floating,
              ),
            );
            GoRouter.of(context).pop(); // الرجوع للخلف تلقائياً
          }
          if (state is DoctorFollowUpFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errMessage),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        child: Scaffold(
          backgroundColor: kBackgroundColor,
          appBar: const CustomInnerAppBar(title: 'Patient Profile'),
          body: BlocBuilder<DoctorFollowUpCubit, DoctorFollowUpState>(
            builder: (context, state) {
              if (state is DoctorFollowUpLoading) {
                return const Center(
                  child: CircularProgressIndicator(color: kSecondaryColor),
                );
              }

              if (state is PatientDetailsSuccess) {
                final p = state.patientData;

                return SafeArea(
                  child: Column(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            children: [
                              PatientProfileHeader(
                                name:
                                    '${p['first_name'] ?? ''} ${p['last_name'] ?? ''}',
                                patientId:
                                    p['patient_id']?.toString().substring(
                                      0,
                                      8,
                                    ) ??
                                    'N/A',
                                imagePath:
                                    p['photo_url'] ?? Assets.imagesNewPatient,
                              ),
                              const SizedBox(height: 20),
                              PatientProfileDetails(
                                email: p['email'] ?? 'N/A',
                                phoneNumber: p['phone_number'] ?? 'N/A',
                                nationalNumber: p['national_id'] ?? 'N/A',
                                emergencyContact:
                                    p['emergency_contact_info'] ?? 'N/A',
                                gender: p['gender'] ?? 'N/A',
                                birthDate: p['birth_date']?.toString() ?? 'N/A',
                                height: '${p['height'] ?? '0'} cm',
                                weight: '${p['weight'] ?? '0'} kg',
                                bloodType:
                                    p['blood_type']?.toString().toUpperCase() ??
                                    'N/A',
                                diabetes:
                                    (p['has_diabetes'] == true) ? 'Yes' : 'No',
                                hypertension:
                                    (p['has_hypertension'] == true)
                                        ? 'Yes'
                                        : 'No',
                                smoker: (p['is_smoker'] == true) ? 'Yes' : 'No',
                              ),
                            ],
                          ),
                        ),
                      ),
                      _buildActionButtons(context),
                    ],
                  ),
                );
              }
              return const Center(child: Text("Loading Patient Data..."));
            },
          ),
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return BlocBuilder<DoctorFollowUpCubit, DoctorFollowUpState>(
      builder: (context, actionState) {
        final bool isActionLoading = actionState is DoctorActionLoading;

        return Padding(
          padding: const EdgeInsets.all(20.0),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed:
                      isActionLoading
                          ? null
                          : () =>
                              context.read<DoctorFollowUpCubit>().reviewRequest(
                                requestId: requestId,
                                decision: 'rejected',
                              ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.red),
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: const Text(
                    "Reject",
                    style: TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: ElevatedButton(
                  onPressed:
                      isActionLoading
                          ? null
                          : () =>
                              context.read<DoctorFollowUpCubit>().reviewRequest(
                                requestId: requestId,
                                decision: 'approved',
                              ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    elevation: 0,
                  ),
                  child:
                      isActionLoading
                          ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                          : const Text(
                            "Approve",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
