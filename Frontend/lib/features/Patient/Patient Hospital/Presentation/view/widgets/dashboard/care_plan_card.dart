import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/Core/utils/app_router.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Hospital/Data/models/care_plan_summary_model.dart';
import 'package:intl/intl.dart';

class CarePlanCard extends StatelessWidget {
  final CarePlanSummaryModel plan;

  const CarePlanCard({super.key, required this.plan});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        GoRouter.of(context).push(AppRouter.kCarePlanDetailView, extra: plan.planId);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: kWhiteColor,
          borderRadius: AppDecorations.borderRadius16,
          boxShadow: [AppDecorations.defaultShadow],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: kPrimaryColor.withValues(alpha: 0.1),
                  backgroundImage: plan.doctorPhoto != null && plan.doctorPhoto!.isNotEmpty
                      ? NetworkImage(plan.doctorPhoto!)
                      : null,
                  child: plan.doctorPhoto == null || plan.doctorPhoto!.isEmpty
                      ? const Icon(Icons.person, color: kPrimaryColor, size: 28)
                      : null,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        plan.doctorName,
                        style: Styles.textStyle18Bold.copyWith(color: kDarkTextColor),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        plan.specialization,
                        style: Styles.textStyle14.copyWith(
                          color: kSecondaryColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                if (plan.hasPdf)
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: kPrimaryColor.withValues(alpha: 0.15),
                      borderRadius: AppDecorations.borderRadius16,
                    ),
                    child: const Icon(Icons.picture_as_pdf_rounded, color: kPrimaryColor, size: 24),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Divider(color: kGreyColor.withValues(alpha: 0.2), height: 1),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.calendar_month_rounded, size: 16, color: kLightPrimaryColor),
                    const SizedBox(width: 6),
                    Text(
                      DateFormat('MMM dd, yyyy').format(plan.createdAt),
                      style: Styles.textStyle14Bold.copyWith(color: kLightPrimaryColor),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Text(
                      'View Details',
                      style: Styles.textStyle14Bold.copyWith(color: kPrimaryColor),
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.arrow_forward_ios_rounded, size: 12, color: kPrimaryColor),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
