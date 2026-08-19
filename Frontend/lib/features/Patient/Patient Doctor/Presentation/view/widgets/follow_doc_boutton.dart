import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:go_router/go_router.dart';
import 'package:medi_cloud_app/Core/utils/app_router.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custom_button.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custom_stop_follow_up_dialog.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Doctor/Presentation/view%20model/doctor_profile_cubit.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Doctor/Presentation/view%20model/doctor_profile_state.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Doctor/Data/models/doctor_model.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Requests/Presentation/view_model/requests_cubit.dart';
import 'package:medi_cloud_app/features/Patient/Patient Requests/Presentation/view_model/requests_state.dart'; 
import 'package:medi_cloud_app/features/Patient/Patient Home/Presentation/view_model/patient_home_cubit.dart';
import 'package:medi_cloud_app/features/Patient/Patient Home/Presentation/view_model/patient_home_state.dart';

class FollowDocB extends StatelessWidget {
  final DoctorModel doctor;

  const FollowDocB({super.key, required this.doctor});

  @override
  Widget build(BuildContext context) {
    // Read homeCubit once at the top level (may not be in tree)
    PatientHomeCubit? homeCubit;
    try {
      homeCubit = context.read<PatientHomeCubit>();
    } catch (_) {}

    // RequestsCubit is ALWAYS available — provided globally in main.dart
    final requestsCubit = context.read<RequestsCubit>();

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.only(
          left: 24.0, right: 24.0, bottom: 24.0, top: 8.0,
        ),
        // ──────────────────────────────────────────────
        // BlocListener at the TOP — can never be destroyed
        // by inner BlocBuilder rebuilds.
        // ──────────────────────────────────────────────
        child: BlocListener<RequestsCubit, RequestsState>(
          listenWhen: (prev, curr) =>
              curr is RequestSendSuccess || curr is RequestsError,
          listener: (context, reqState) {
            if (reqState is RequestSendSuccess) {
              // Update local UI state only — NO duplicate API call.
              // The backend select_doctor RPC was already called by
              // RequestsCubit.sendDoctorRequest.
              context.read<DoctorProfileCubit>().markAsFollowed();

              // Defer navigation to next frame so the BlocBuilder
              // rebuild from markAsFollowed() completes first.
              Future.delayed(const Duration(milliseconds: 100), () {
                if (!context.mounted) return;
                GoRouter.of(context).push(AppRouter.kSuccessDocComfView);
              });
            } else if (reqState is RequestsError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(reqState.message),
                  backgroundColor: Colors.red,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            }
          },
          // ──────────────────────────────────────────────
          // BlocBuilder INSIDE — rebuilds safely without
          // touching the listener above.
          // ──────────────────────────────────────────────
          child: BlocBuilder<DoctorProfileCubit, DoctorProfileState>(
            builder: (context, state) {
              bool isFollowed = false;
              if (state is DoctorFollowStatusChanged) {
                isFollowed = state.isFollowed;
              }

              // ===========================
              // CONDITION A: IT IS MY DOCTOR
              // ===========================
              bool isMyDoctor = false;
              bool isLeaveActionLoading = false;

              if (homeCubit != null) {
                final homeState = homeCubit.state;
                if (homeState is PatientHomeLoaded) {
                   isMyDoctor = homeState.model.myDoctor?.doctorId == doctor.doctorId;
                } else if (homeState is PatientHomeActionLoading) {
                   isMyDoctor = homeState.model.myDoctor?.doctorId == doctor.doctorId;
                   isLeaveActionLoading = true;
                }
              }

              if (isMyDoctor) {
                // Wrap with Consumer to listen to PatientHomeActionSuccess
                return BlocConsumer<PatientHomeCubit, PatientHomeState>(
                  listener: (context, homeStateListener) {
                     if (homeStateListener is PatientHomeActionSuccess) {
                        ScaffoldMessenger.of(context).showSnackBar(
                           SnackBar(
                             content: Text(homeStateListener.message),
                             backgroundColor: kPrimaryColor,
                           )
                        );
                        requestsCubit.fetchAllRequests();
                        GoRouter.of(context).go(AppRouter.kPatientMainScreen);
                     }
                  },
                  builder: (context, homeStateBuilder) {
                    return CustomButton(
                      text: isLeaveActionLoading ? 'Leaving...' : 'Leave Doctor',
                      backgroundColor: Colors.redAccent,
                      onPressed: isLeaveActionLoading ? () {} : () {
                        showDialog(
                          context: context,
                          builder: (dialogContext) => CustomStopFollowUpDialog(
                            title: 'Leave Doctor',
                            subtitle: 'Are you sure you want to stop following up with Dr. ${doctor.name}?',
                            confirmBtnText: 'Yes, Leave',
                            cancelBtnText: 'Cancel',
                            onConfirm: () {
                              Navigator.of(dialogContext).pop();
                              homeCubit?.leaveDoctor();
                            },
                          ),
                        );
                      },
                    );
                  }
                );
              }

              // ===========================
              // CONDITION B: NOT MY DOCTOR
              // ===========================
              if (isFollowed) {
                return CustomButton(
                  text: 'Cancel follow-up with the doctor',
                  backgroundColor: Colors.red,
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (dialogContext) => CustomStopFollowUpDialog(
                        title: 'Stop Follow-up',
                        subtitle: 'Are you sure you want to stop your follow-up with ${doctor.name}?',
                        confirmBtnText: 'Stop Follow-up',
                        cancelBtnText: 'Keep Follow-up',
                        onConfirm: () {
                          context.read<DoctorProfileCubit>().unfollowDoctor();
                        },
                      ),
                    );
                  },
                );
              } else {
                // ───────────────────────────────────────────────────────
                // "Request to follow up" button — uses the GLOBAL
                // RequestsCubit from main.dart for validation.
                // ───────────────────────────────────────────────────────
                return BlocBuilder<RequestsCubit, RequestsState>(
                  builder: (context, reqState) {
                    debugPrint('[TRACE] DoctorProfile Validation: reqState=${reqState.runtimeType}');

                    // While data is still loading, show a disabled button
                    // instead of the false "no hospital" error.
                    if (reqState is RequestsLoading || reqState is RequestsInitial) {
                      debugPrint('[TRACE] DoctorProfile Validation: data still loading, showing disabled button');
                      return CustomButton(
                        text: 'Loading...',
                        onPressed: () {},
                      );
                    }

                    // ── Determine hospital approval ──
                    bool hasApprovedHospital = false;

                    // Primary: check PatientHomeCubit
                    if (homeCubit != null) {
                      final homeState = homeCubit.state;
                      if (homeState is PatientHomeLoaded) {
                        hasApprovedHospital = homeState.model.myHospital != null;
                      } else if (homeState is PatientHomeActionLoading) {
                        hasApprovedHospital = homeState.model.myHospital != null;
                      }
                      debugPrint('[TRACE] DoctorProfile Validation: homeCubit check → hasApprovedHospital=$hasApprovedHospital');
                    }

                    // Fallback: check hospital requests list
                    if (!hasApprovedHospital && reqState is RequestsLoaded) {
                      hasApprovedHospital = reqState.hospitalRequests
                          .any((req) => req.status.toLowerCase() == 'approved');
                      debugPrint('[TRACE] DoctorProfile Validation: RequestsLoaded fallback → hospitalRequests.length=${reqState.hospitalRequests.length}, hasApprovedHospital=$hasApprovedHospital');
                    }

                    // ── Determine active doctor request ──
                    bool hasActiveDoctorRequest = false;
                    if (reqState is RequestsLoaded) {
                      hasActiveDoctorRequest = reqState.doctorRequests
                          .any((req) => req.status.toLowerCase() == 'pending' ||
                                       req.status.toLowerCase() == 'approved');
                      debugPrint('[TRACE] DoctorProfile Validation: doctorRequests.length=${reqState.doctorRequests.length}, hasActiveDoctorRequest=$hasActiveDoctorRequest');
                    }

                    return CustomButton(
                      text: 'Request to follow up',
                      onPressed: () {
                        debugPrint('[TRACE] "Request to follow up" PRESSED: hasApprovedHospital=$hasApprovedHospital, hasActiveDoctorRequest=$hasActiveDoctorRequest');

                        // 1. Block if no approved hospital
                        if (!hasApprovedHospital) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('You must join and be approved by a hospital before selecting a doctor.'),
                              backgroundColor: Colors.red,
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                          return;
                        }

                        // 2. Block if patient already has an active doctor request
                        if (hasActiveDoctorRequest) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('You already have an active doctor follow-up request. Cancel it first to request a new doctor.'),
                              backgroundColor: Colors.orange,
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                          return;
                        }

                        // 3. All good — send the request; listener above handles the rest
                        requestsCubit.sendDoctorRequest(
                          doctorId: doctor.doctorId,
                        );
                      },
                    );
                  },
                );
              }
            },
          ),
        ),
      ),
    );
  }
}