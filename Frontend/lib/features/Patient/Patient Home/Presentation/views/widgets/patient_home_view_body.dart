import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Data/models/patient_home_model.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Presentation/view_model/patient_home_cubit.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Presentation/view_model/patient_home_state.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Presentation/views/widgets/connect_wearable_device.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Presentation/views/widgets/custom_home_appbar.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Presentation/views/widgets/heart_rate_card.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Presentation/views/widgets/my_doctor_section.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Presentation/views/widgets/my_hospital_section.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Presentation/views/widgets/pending_request_card.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Presentation/views/widgets/recommend_doc_section.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Presentation/views/widgets/recommend_hospital_section.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Requests/Presentation/view_model/requests_cubit.dart';

class PatientHomeViewBody extends StatelessWidget {
  const PatientHomeViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: BlocConsumer<PatientHomeCubit, PatientHomeState>(
        // ─── Listener: SnackBar on action success/error ──────
        listener: (context, state) {
          if (state is PatientHomeActionSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                behavior: SnackBarBehavior.floating,
                backgroundColor: kPrimaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: AppDecorations.borderRadius12,
                ),
              ),
            );
            // Synchronize the requests feature anytime an action succeeds
            context.read<RequestsCubit>().fetchAllRequests();
          }
          if (state is PatientHomeError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                behavior: SnackBarBehavior.floating,
                backgroundColor: Colors.redAccent,
                shape: RoundedRectangleBorder(
                  borderRadius: AppDecorations.borderRadius12,
                ),
              ),
            );
          }
        },

        // ─── Builder: Conditional rendering ──────────────────
        builder: (context, state) {
          debugPrint('🖼️ [HomeView] BlocBuilder rebuilt — state: ${state.runtimeType}');
          
          // Loading
          if (state is PatientHomeLoading) {
            return const Center(
              child: CircularProgressIndicator(color: kPrimaryColor),
            );
          }

          // Error (with retry)
          if (state is PatientHomeError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.cloud_off_rounded,
                    size: 64,
                    color: kGreyColor.withValues(alpha: 0.5),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    state.message,
                    style: Styles.textStyle14.copyWith(color: kGreyColor),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () =>
                        context.read<PatientHomeCubit>().fetchHome(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kPrimaryColor,
                    ),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          // Get the model from loaded or action-loading states
          PatientHomeModel? model;
          bool isActionLoading = false;

          if (state is PatientHomeLoaded) {
            model = state.model;
          } else if (state is PatientHomeActionLoading) {
            model = state.model;
            isActionLoading = true;
          }

          if (model == null) {
            return const SizedBox.shrink();
          }

          // ─── Build the UI based on state string ────────────
          final currentState = model.state;

          // Determine what sections are visible
          final bool showMyHospital = currentState == 'hospital_assigned' ||
              currentState == 'doctor_pending' ||
              currentState == 'fully_assigned';

          final bool showMyDoctor =
              currentState == 'fully_assigned' && model.myDoctor != null;

          final bool showPendingHospital = currentState == 'hospital_pending' &&
              model.pendingRequests.hospital != null;

          final bool showPendingDoctor = currentState == 'doctor_pending' &&
              model.pendingRequests.doctor != null;

          final bool showRecommendHospitals = currentState == 'no_hospital' &&
              model.recommendedHospitals.isNotEmpty;

          final bool showRecommendDoctors = model.recommendedDoctors.isNotEmpty;

          // Can patient request a doctor? Only when hospital is assigned
          final bool canRequestDoctor = currentState == 'hospital_assigned' ||
              currentState == 'fully_assigned';

          return RefreshIndicator(
            color: kShadePrimaryColor,
            onRefresh: () async {
              await context.read<PatientHomeCubit>().fetchHome();
            },
            child: Stack(
              children: [
                SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20.0,
                      vertical: 15.0,
                    ),
                    child: Column(
                      children: [
                        // ═══ Always visible sections ═══
                        const CustomHomeAppbar(),
                        const SizedBox(height: 30),
                        HeartRateCard(reading: model.latestReading),
                        const SizedBox(height: 30),
                        ConnectWerableDevice(
                          device: model.device,
                          onDeviceLinked: () {
                            context.read<PatientHomeCubit>().fetchHome();
                          },
                        ),
                        const SizedBox(height: 30),

                        // ═══ Pending Hospital Request ═══
                        if (showPendingHospital) ...[
                          PendingRequestCard(
                            requestType: 'hospital',
                            entityName:
                                model.pendingRequests.hospital!.hospitalName,
                            imageUrl:
                                model.pendingRequests.hospital!.hospitalLogo,
                            subtitle:
                                '${model.pendingRequests.hospital!.hospitalAddress}, ${model.pendingRequests.hospital!.hospitalCity}',
                            requestId:
                                model.pendingRequests.hospital!.requestId,
                            createdAt:
                                model.pendingRequests.hospital!.createdAt,
                          ),
                          const SizedBox(height: 20),
                        ],

                        // ═══ Pending Doctor Request ═══
                        if (showPendingDoctor) ...[
                          PendingRequestCard(
                            requestType: 'doctor',
                            entityName:
                                'Dr. ${model.pendingRequests.doctor!.doctorName}',
                            imageUrl: model.pendingRequests.doctor!.doctorPhoto,
                            subtitle:
                                '${model.pendingRequests.doctor!.specialization} | ${model.pendingRequests.doctor!.hospitalName}',
                            requestId: model.pendingRequests.doctor!.requestId,
                            createdAt: model.pendingRequests.doctor!.createdAt,
                          ),
                          const SizedBox(height: 20),
                        ],

                        // ═══ My Hospital (when assigned) ═══
                        if (showMyHospital && model.myHospital != null) ...[
                          MyHospitalSection(hospital: model.myHospital!),
                          const SizedBox(height: 12),
                        ],

                        // ═══ My Doctor (when fully assigned) ═══
                        if (showMyDoctor && model.myDoctor != null) ...[
                          MyDoctorSection(doctor: model.myDoctor!),
                          const SizedBox(height: 12),
                        ],

                        // ═══ Recommend Hospitals (no_hospital state) ═══
                        if (showRecommendHospitals) ...[
                          RecommendHospitalSection(
                            hospitals: model.recommendedHospitals,
                          ),
                          const SizedBox(height: 12),
                        ],

                        // ═══ Recommend Doctors (always, with conditional button) ═══
                        if (showRecommendDoctors) ...[
                          RecommendDoctorSection(
                            doctors: model.recommendedDoctors,
                            canRequestDoctor: canRequestDoctor,
                            myHospitalId: model.myHospital?.hospitalId,
                          ),
                          const SizedBox(height: 12),
                        ],

                        // Bottom padding
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),

                // ─── Loading overlay during actions ──────────
                if (isActionLoading)
                  Container(
                    color: Colors.black12,
                    child: const Center(
                      child: CircularProgressIndicator(color: kPrimaryColor),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}