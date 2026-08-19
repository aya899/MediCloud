import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medi_cloud_app/Core/utils/app_router.dart';
import 'package:medi_cloud_app/features/reports/presentation/view_model/system_reports_cubit.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Home/cubit/hospital_home_cubit.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Home/presentation/view/widgets/custome_hospital_app_bar.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Home/presentation/view/widgets/hospital_action_card.dart';

class HosptialHomeViewBody extends StatelessWidget {
  const HosptialHomeViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => HospitalHomeCubit()..loadData(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 15.0),
        child: Column(
          children: [
            const CustomeHospitalAppBar(),
            const SizedBox(height: 24),
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 0.85,
                children: [
                  HospitalActionCard(
                    title: 'Lab Results',
                    subtitle: 'Upload and send certified lab reports directly.',
                    icon: Icons.biotech_rounded,
                    onTap: () {
                      GoRouter.of(
                        context,
                      ).push(AppRouter.kHospitalPatientsListView);
                    },
                  ),
                  HospitalActionCard(
                    title: 'Joining Requests',
                    subtitle:
                        'Review and process new patient registration requests.',
                    icon: Icons.person_add_alt_1_rounded,
                    onTap: () {
                      GoRouter.of(
                        context,
                      ).push(AppRouter.kPatientJoiningRequestView);
                    },
                  ),
                  HospitalActionCard(
                    title: 'Medical Reports',
                    subtitle:
                        'Review patient requests for comprehensive stay reports.',
                    icon: Icons.assignment_rounded,
                    onTap: () {
                      // Future development: AppRouter.kMedicalReportRequestsView
                      GoRouter.of(
                        context,
                      ).push(AppRouter.kMedicalReportRequestsView);
                    },
                  ),
                  HospitalActionCard(
                    title: 'Insurance Claims',
                    subtitle:
                        'Manage and review patient insurance approval requests.',
                    icon: Icons.health_and_safety_rounded,
                    onTap: () {
                      GoRouter.of(
                        context,
                      ).push(AppRouter.kHospitalInsuranceView);
                    },
                  ),
                  HospitalActionCard(
                    title: 'Management Insights',
                    subtitle:
                        'Strategic reports and performance data from management.',
                    icon: Icons.insights_rounded,
                    onTap: () {
                      GoRouter.of(
                        context,
                      ).push(AppRouter.kHospitalSharedInsightsView);
                    },
                  ),
                  HospitalActionCard(
                    title: 'System Reports',
                    subtitle:
                        'View auto-generated health, audit, and analytics reports.',
                    icon: Icons.assessment_rounded,
                    onTap: () {
                      GoRouter.of(context).push(
                        AppRouter.kReportsCategoriesScreen,
                        extra: UserRole.hospital,
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
