import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/constant.dart'; // 👈 عشان لون الـ CircularProgressIndicator
import 'package:medi_cloud_app/features/Patient/Patient%20Requests/Presentation/view_model/requests_cubit.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Requests/Presentation/view_model/requests_state.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Requests/Presentation/views/widgets/doctor_request_item.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Requests/Presentation/views/widgets/hospital_request_item.dart';

class RequestsViewBody extends StatelessWidget {
  const RequestsViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<RequestsCubit, RequestsState>(
      listener: (context, state) {
        if (state is RequestCancelSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: kPrimaryColor,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: AppDecorations.borderRadius12),
            ),
          );
        } else if (state is RequestsError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: kErrorColor,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: AppDecorations.borderRadius12),
            ),
          );
        }
      },
      buildWhen: (previous, current) {
        return current is RequestsLoaded ||
            current is RequestsLoading ||
            current is RequestCancelLoading ||
            current is RequestsError;
      },
      builder: (context, state) {
        // Error state — show message with retry
        if (state is RequestsError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 48, color: kGreyColor),
                const SizedBox(height: 12),
                Text(
                  state.message,
                  textAlign: TextAlign.center,
                  style: Styles.textStyle14.copyWith(color: kGreyColor),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () =>
                      context.read<RequestsCubit>().fetchAllRequests(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kPrimaryColor,
                  ),
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        if (state is RequestsLoaded || state is RequestCancelLoading) {
          // ==========================================
          // 1. فلترة طلبات المستشفيات
          // ==========================================
          final allHospitals = state is RequestsLoaded 
              ? state.hospitalRequests 
              : (state as RequestCancelLoading).hospitalRequests;
          final pendingHospitals =
              allHospitals
                  .where((req) => req.status.toLowerCase() == 'pending')
                  .toList();
          final approvedHospitals =
              allHospitals
                  .where((req) => req.status.toLowerCase() == 'approved')
                  .toList();

          final cleanHospitalRequests = [
            if (approvedHospitals.isNotEmpty) approvedHospitals.first,
            ...pendingHospitals,
          ];

          // ==========================================
          // 2. فلترة طلبات الدكاترة
          // ==========================================
          final allDoctors = state is RequestsLoaded 
              ? state.doctorRequests 
              : (state as RequestCancelLoading).doctorRequests;
          final pendingDoctors =
              allDoctors
                  .where((req) => req.status.toLowerCase() == 'pending')
                  .toList();
          final approvedDoctors =
              allDoctors
                  .where((req) => req.status.toLowerCase() == 'approved')
                  .toList();

          final cleanDoctorRequests = [
            if (approvedDoctors.isNotEmpty) approvedDoctors.first,
            ...pendingDoctors,
          ];

          return Stack(
            children: [
              TabBarView(
                children: [
                  // --- Hospital Requests Tab ---
                  cleanHospitalRequests.isEmpty
                      ? Center(
                          child: Text(
                            'No hospital requests found',
                            style: Styles.textStyle14.copyWith(color: kGreyColor),
                          ),
                        )
                      : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: cleanHospitalRequests.length,
                        itemBuilder:
                            (context, index) => HospitalRequestItem(
                              request: cleanHospitalRequests[index],
                            ),
                      ),

                  // --- Doctor Requests Tab ---
                  cleanDoctorRequests.isEmpty
                      ? Center(
                          child: Text(
                            'No doctor requests found',
                            style: Styles.textStyle14.copyWith(color: kGreyColor),
                          ),
                        )
                      : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: cleanDoctorRequests.length,
                        itemBuilder:
                            (context, index) => DoctorRequestItem(
                              request: cleanDoctorRequests[index],
                            ),
                      ),
                ],
              ),
              if (state is RequestCancelLoading)
                Container(
                  color: Colors.black12,
                  child: const Center(
                    child: CircularProgressIndicator(color: kPrimaryColor),
                  ),
                ),
            ],
          );
        }

        // Default Loading State
        return const Center(
          child: CircularProgressIndicator(color: kPrimaryColor),
        );
      },
    );
  }
}

