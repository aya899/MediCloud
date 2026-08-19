import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medi_cloud_app/Core/utils/app_router.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custom_button.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custome_inner_app_bar.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Patients/Presentation/view/widgets/care_plan_upload_sheet.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Patients/Presentation/view/widgets/patient_history_sheet.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Patients/Presentation/view/widgets/patient_profile_details.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Patients/Presentation/view/widgets/patient_profile_header.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Patients/Presentation/view_model/patient_access_cubit.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Patients/Presentation/view_model/patient_profile_cubit.dart';

class PatientDoctorProfileView extends StatelessWidget {
  final String patientId;
  const PatientDoctorProfileView({super.key, required this.patientId});

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        // Handle medical report action feedback
        BlocListener<PatientProfileCubit, PatientProfileState>(
          listener: (context, state) {
            if (state is MedicalReportRequested) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: kPrimaryColor,
                ),
              );
            } else if (state is MedicalReportFailed) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.errMessage),
                  backgroundColor: Colors.red,
                ),
              );
            }
          },
        ),
        // Handle access check navigation
        BlocListener<PatientAccessCubit, PatientAccessState>(
          listener: (context, state) {
            if (state is AccessGranted) {
              context.push(
                AppRouter.kPatientDoctorInsightMainView,
                extra: patientId,
              );
            } else if (state is AccessDenied) {
              context.push(
                AppRouter.kPatientDoctorInsightVerifyPinView,
                extra: patientId,
              );
            } else if (state is AccessError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.errMessage),
                  backgroundColor: Colors.red,
                ),
              );
            }
          },
        ),
      ],
      child: Scaffold(
        backgroundColor: kBackgroundColor,
        body: SafeArea(
          child: BlocBuilder<PatientProfileCubit, PatientProfileState>(
            builder: (context, state) {
              if (state is PatientProfileLoading) {
                return Column(
                  children: [
                    const CustomInnerAppBar(title: 'Patient Profile'),
                    const Expanded(
                      child: Center(
                        child: CircularProgressIndicator(
                          color: kSecondaryColor,
                        ),
                      ),
                    ),
                  ],
                );
              }

              if (state is PatientProfileFailure) {
                return Column(
                  children: [
                    const CustomInnerAppBar(title: 'Patient Profile'),
                    Expanded(
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.error_outline,
                                size: 48,
                                color: Colors.red.shade300,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                state.errMessage,
                                textAlign: TextAlign.center,
                                style: const TextStyle(color: Colors.red),
                              ),
                              const SizedBox(height: 16),
                              TextButton(
                                onPressed:
                                    () => context
                                        .read<PatientProfileCubit>()
                                        .fetchProfile(patientId),
                                child: const Text('Retry'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              }

              if (state is PatientProfileSuccess) {
                return _buildProfileContent(context, state);
              }

              // Initial / other transient states — keep showing content if possible
              return Column(
                children: [
                  const CustomInnerAppBar(title: 'Patient Profile'),
                  const Expanded(
                    child: Center(
                      child: CircularProgressIndicator(color: kSecondaryColor),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildProfileContent(
    BuildContext context,
    PatientProfileSuccess state,
  ) {
    final profile = state.profile;
    final emergencyContact =
        profile.relatives.isNotEmpty
            ? profile.relatives.first.relativePhone
            : 'N/A';

    return Column(
      children: [
        const CustomInnerAppBar(title: 'Patient Profile'),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // Header
                PatientProfileHeader(
                  name: profile.fullName,
                  patientId: profile.email,
                  imagePath: '', // Will show icon fallback
                ),
                const SizedBox(height: 20),

                // Details grid
                PatientProfileDetails(
                  email: profile.email,
                  phoneNumber: profile.phone,
                  nationalNumber: profile.nationalId,
                  emergencyContact: emergencyContact,
                  gender: profile.gender,
                  birthDate: profile.birthDate.split('T').first,
                  height: '${profile.height} cm',
                  weight: '${profile.weight} kg',
                  bloodType: profile.bloodType,
                  diabetes: profile.hasDiabetes ? 'yes' : 'no',
                  hypertension: profile.hasHypertension ? 'yes' : 'no',
                  smoker: profile.isSmoker ? 'yes' : 'no',
                ),
                const SizedBox(height: 20),

                // ── Action Buttons Row ──
                _buildActionButtons(context, state),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),

        // View Insights Button
        Padding(
          padding: const EdgeInsets.all(20.0),
          child: BlocBuilder<PatientAccessCubit, PatientAccessState>(
            builder: (context, accessState) {
              final isChecking = accessState is AccessChecking;
              return CustomButton(
                text: isChecking ? 'Checking...' : 'View Insights',
                width: 200,
                backgroundColor: kSecondaryColor,
                onPressed:
                    isChecking
                        ? () {}
                        : () => context.read<PatientAccessCubit>().checkAccess(
                          patientId,
                        ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons(
    BuildContext context,
    PatientProfileSuccess state,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kWhiteColor,
        borderRadius: AppDecorations.borderRadius20,
        boxShadow: const [AppDecorations.defaultShadow],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Patient Actions',
            style: Styles.textStyle16Bold.copyWith(color: kSecondaryColor),
          ),
          const SizedBox(height: 16),

          // Row 1: Medical Report + Care Plan
          Row(
            children: [
              Expanded(
                child: _ActionButton(
                  icon: Icons.assignment_outlined,
                  label:
                      state.isReportPending
                          ? 'Report Pending'
                          : 'Request Report',
                  color: state.isReportPending ? Colors.orange : kPrimaryColor,
                  onTap:
                      state.isReportPending
                          ? null
                          : () => context
                              .read<PatientProfileCubit>()
                              .requestMedicalReport(patientId),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ActionButton(
                  icon: Icons.upload_file_rounded,
                  label: 'Upload Care Plan',
                  color: kSecondaryColor,
                  onTap:
                      () => CarePlanUploadSheet.show(
                        context,
                        patientId: patientId,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Row 2: View History
          _ActionButton(
            icon: Icons.history_rounded,
            label: 'View History',
            color: const Color(0xff7C4DFF),
            onTap:
                () => PatientHistorySheet.show(context, patientId: patientId),
          ),
        ],
      ),
    );
  }
}

/// Styled action button for profile actions.
class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color.withOpacity(0.08),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  style: Styles.textStyle12.copyWith(
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
