import 'package:flutter/material.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custome_inner_app_bar.dart';
import 'package:medi_cloud_app/constant.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medi_cloud_app/Core/utils/app_router.dart';
import 'package:medi_cloud_app/features/Doctor/doctor_care_plans_history/data/models/doctor_care_plan_model.dart';
import 'package:medi_cloud_app/features/Doctor/doctor_care_plans_history/data/repos/doctor_care_plans_repo.dart';
import 'package:medi_cloud_app/features/Doctor/doctor_care_plans_history/presentation/view_model/doctor_care_plans_cubit.dart';

class DoctorCarePlansView extends StatelessWidget {
  const DoctorCarePlansView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create:
          (context) =>
              DoctorCarePlansCubit(DoctorCarePlansRepo())..fetchCarePlans(),
      child: const _DoctorCarePlansContent(),
    );
  }
}

class _DoctorCarePlansContent extends StatelessWidget {
  const _DoctorCarePlansContent();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackgroundColor,
      appBar: const CustomInnerAppBar(title: 'Care Plans History'),
      body: BlocBuilder<DoctorCarePlansCubit, DoctorCarePlansState>(
        builder: (context, state) {
          if (state is DoctorCarePlansLoading && !state.isPagination) {
            return const Center(
              child: CircularProgressIndicator(color: kPrimaryColor),
            );
          } else if (state is DoctorCarePlansFailure) {
            return Center(
              child: Text(
                state.error,
                style: const TextStyle(color: Colors.red),
              ),
            );
          } else if (state is DoctorCarePlansSuccess) {
            final plans = state.response.plans;
            if (plans.isEmpty) {
              return const Center(
                child: Text(
                  "No care plans mapped to your account.",
                  style: TextStyle(color: Colors.grey, fontSize: 16),
                ),
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: plans.length,
              separatorBuilder: (_, __) => const SizedBox(height: 14),
              itemBuilder: (context, index) {
                return _CarePlanCard(plan: plans[index]);
              },
            );
          }
          return const SizedBox();
        },
      ),
    );
  }
}

class _CarePlanCard extends StatelessWidget {
  final DoctorCarePlanModel plan;
  const _CarePlanCard({required this.plan});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: AppDecorations.borderRadius16,
        boxShadow: const [AppDecorations.defaultShadow],
      ),
      child: Row(
        children: [
          // Document icon
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: kPrimaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.description_outlined,
              color: kPrimaryColor,
              size: 24,
            ),
          ),
          const SizedBox(width: 14),

          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  plan.patient.fullName,
                  style: Styles.textStyle16SemiBold.copyWith(
                    color: kDarkTextColor,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Care Plan #${plan.planId}',
                  style: Styles.textStyle12.copyWith(color: kPrimaryColor),
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    Icon(
                      Icons.calendar_today_outlined,
                      size: 12,
                      color: kGreyColor,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      plan.createdAt.split('T').first,
                      style: Styles.textStyle12.copyWith(color: kGreyColor),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // View PDF button
          SizedBox(
            height: 38,
            child: OutlinedButton.icon(
              onPressed: () {
                if (plan.pdfUrl != null && plan.pdfUrl!.isNotEmpty) {
                  GoRouter.of(
                    context,
                  ).push(AppRouter.kCustomPdfView, extra: {'pdfUrl': plan.pdfUrl, 'title': 'Care Plan Document'});
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('No PDF associated with this plan.'),
                    ),
                  );
                }
              },
              icon: const Icon(Icons.picture_as_pdf_outlined, size: 16),
              label: const Text('View PDF'),
              style: OutlinedButton.styleFrom(
                foregroundColor: kSecondaryColor,
                side: const BorderSide(color: kSecondaryColor, width: 1.2),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                textStyle: Styles.textStyle12.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
