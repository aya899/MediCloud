import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:medi_cloud_app/Core/utils/app_router.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custom_button.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custome_inner_app_bar.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Hospital/Data/repos/care_plan_repo.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Hospital/Presentation/view%20model/care_plan_detail_cubit.dart';

class CarePlanDetailView extends StatelessWidget {
  final String planId;

  const CarePlanDetailView({super.key, required this.planId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create:
          (context) =>
              CarePlanDetailCubit(CarePlanRepo())..fetchCarePlanDetail(planId),
      child: const Scaffold(
        backgroundColor: kBackgroundColor,
        appBar: CustomInnerAppBar(title: 'Care Plan Details'),
        body: CarePlanDetailBody(),
      ),
    );
  }
}

class CarePlanDetailBody extends StatelessWidget {
  const CarePlanDetailBody({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CarePlanDetailCubit, CarePlanDetailState>(
      builder: (context, state) {
        if (state is CarePlanDetailLoading || state is CarePlanDetailInitial) {
          return const Center(
            child: CircularProgressIndicator(color: kPrimaryColor),
          );
        } else if (state is CarePlanDetailError) {
          return Center(
            child: Text(
              state.message,
              style: Styles.textStyle14.copyWith(color: kErrorColor),
            ),
          );
        } else if (state is CarePlanDetailLoaded) {
          final detail = state.carePlan;

          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // --- 1. Doctor Information Card ---
                if (detail.doctor != null) ...[
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: kWhiteColor,
                      borderRadius: AppDecorations.borderRadius16,
                      boxShadow: [AppDecorations.defaultShadow],
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 28,
                          backgroundColor: kPrimaryColor.withValues(alpha: 0.1),
                          child: const Icon(
                            Icons.person,
                            color: kPrimaryColor,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                detail.doctor?['name'] ?? 'Doctor',
                                style: Styles.textStyle18Bold.copyWith(
                                  color: kDarkTextColor,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                detail.hospital?['name'] ?? '',
                                style: Styles.textStyle14.copyWith(
                                  color: kGreyColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                ],

                // --- 2. Action Buttons ---
                if (detail.pdfUrl != null && detail.pdfUrl!.isNotEmpty) ...[
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: OutlinedButton.icon(
                      icon: const Icon(
                        Icons.picture_as_pdf_outlined,
                        color: kErrorColor,
                      ),
                      label: Text(
                        'Open PDF Report',
                        style: Styles.textStyle16Bold.copyWith(
                          color: kPrimaryColor,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(
                          color: kPrimaryColor,
                          width: 1.5,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: AppDecorations.borderRadius16,
                        ),
                      ),
                      onPressed: () {
                        GoRouter.of(context).push(
                          AppRouter.kCustomPdfView,
                          extra: {'pdfUrl': detail.pdfUrl!, 'title': 'Care Plan Document'},
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                CustomButton(
                  text: 'I have read this plan',
                  onPressed: () {
                    context.read<CarePlanDetailCubit>().acknowledgeCarePlan(
                      detail.planId,
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Text('Plan Acknowledged'),
                        behavior: SnackBarBehavior.floating,
                        backgroundColor: kPrimaryColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: AppDecorations.borderRadius12,
                        ),
                      ),
                    );
                    GoRouter.of(context).pop();
                  },
                ),
              ],
            ),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }
}
