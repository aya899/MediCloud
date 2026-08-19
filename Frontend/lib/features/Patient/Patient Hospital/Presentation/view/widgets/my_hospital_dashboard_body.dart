import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medi_cloud_app/Core/utils/app_router.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custom_button.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/constant.dart'; 
import 'package:medi_cloud_app/features/Patient/Patient%20Hospital/Presentation/view/widgets/dashboard/care_plan_tab.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Hospital/Presentation/view/widgets/dashboard/health_report_tab.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Hospital/Presentation/view/widgets/dashboard/hospital_profile_tab.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Hospital/Presentation/view/widgets/dashboard/test_results_tab.dart'; 

import 'package:medi_cloud_app/features/Patient/Patient%20Home/Presentation/view_model/patient_home_cubit.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Presentation/view_model/patient_home_state.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Requests/Presentation/view_model/requests_cubit.dart';

class MyHospitalDashboardBody extends StatelessWidget {
  const MyHospitalDashboardBody({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PatientHomeCubit, PatientHomeState>(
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
             )
           );
           // Force Requests to re-sync
           context.read<RequestsCubit>().fetchAllRequests();
           
           // If it was the leave action, blast the user back home
           if (state.message.toLowerCase().contains('left')) {
              GoRouter.of(context).go(AppRouter.kPatientMainScreen);
           }
        } else if (state is PatientHomeError) {
           ScaffoldMessenger.of(context).showSnackBar(
             SnackBar(
               content: Text(state.message),
               behavior: SnackBarBehavior.floating,
               backgroundColor: kErrorColor,
               shape: RoundedRectangleBorder(
                 borderRadius: AppDecorations.borderRadius12,
               ),
             )
           );
        }
      },
      builder: (context, state) {
        
        // 1. Loading state
        if (state is PatientHomeLoading) {
          return const Center(child: CircularProgressIndicator(color: kPrimaryColor));
        }

        // 2. Error state
        if (state is PatientHomeError) {
          return Center(
            child: Text(
              state.message, 
              style: Styles.textStyle14.copyWith(color: kErrorColor),
            ),
          );
        }

        // 3. Success (Data fetched)
        dynamic currentModel;
        bool isActionLoading = false;
        
        if (state is PatientHomeLoaded) {
           currentModel = state.model;
        } else if (state is PatientHomeActionLoading) {
           currentModel = state.model;
           isActionLoading = true;
        }

        if (currentModel != null) {
          final hospital = currentModel.myHospital;

          // scenario 1: No Hospital
          if (hospital == null || currentModel.state == 'no_hospital') {
            return Stack(
              children: [
                _buildEmptyState(context),
                if (isActionLoading)
                  const Center(child: CircularProgressIndicator(color: kPrimaryColor)),
              ]
            );
          }

          // Scenario 2: Hospital Joined 
          return Stack(
            children: [
              TabBarView(
                children: [
                  HospitalProfileTab(hospital: hospital), 
                  const CarePlanTab(),        
                  const TestResultsTab(),     
                  const HealthReportTab(),    
                ],
              ),
              if (isActionLoading)
                 Container(
                    color: Colors.black12,
                    child: const Center(child: CircularProgressIndicator(color: kPrimaryColor)),
                 )
            ],
          );
        }

        return const SizedBox.shrink();
      },
    );
  }

  // Helper method for the Empty State
  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.local_hospital_outlined, size: 100, color: kGreyColor.withValues(alpha: 0.4)),
            const SizedBox(height: 24),
            Text(
              'No Hospital Joined Yet!',
              style: Styles.textStyle22Bold.copyWith(color: kShadePrimaryColor),
            ),
            const SizedBox(height: 12),
            Text(
              'You are not connected to any hospital at the moment. Explore available hospitals to get started.',
              textAlign: TextAlign.center,
              style: Styles.textStyle14.copyWith(color: kGreyColor),
            ),
            const SizedBox(height: 32),
            CustomButton(
              text: 'Explore Hospitals',
              onPressed: () {
                GoRouter.of(context).push(AppRouter.kExploreHospitalView);
              },
            ),
          ],
        ),
      ),
    );
  }
}