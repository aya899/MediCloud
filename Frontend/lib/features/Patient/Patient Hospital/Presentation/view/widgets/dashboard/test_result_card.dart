import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Hospital/Data/models/lab_result_model.dart';

class TestResultCard extends StatelessWidget {
  final LabResultModel model;
  final VoidCallback onTap;
  final bool isHospitalStyle;

  const TestResultCard({
    super.key,
    required this.model,
    required this.onTap,
    this.isHospitalStyle = false,
  });

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'blood test':
        return Icons.science;
      case 'genetic test':
        return Icons.biotech;
      default:
        return Icons.medical_services_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final IconData categoryIcon = _getCategoryIcon(model.testCategory);

    return GestureDetector(
      onTap: onTap,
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
                // --- Left Side: Medical Icon ---
                CircleAvatar(
                  radius: 28,
                  backgroundColor: kPrimaryColor.withValues(alpha: 0.1),
                  child: Icon(
                    categoryIcon,
                    color: kPrimaryColor,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),

                // --- Middle Section: Test Name & Hospital ---
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        model.testName,
                        style: Styles.textStyle18Bold.copyWith(color: kDarkTextColor),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.local_hospital_outlined,
                            size: 14,
                            color: kSecondaryColor,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              model.hospital.name,
                              style: Styles.textStyle14.copyWith(
                                color: kSecondaryColor,
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // --- Right Side: PDF Icon ---
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: kPrimaryColor.withValues(alpha: 0.15),
                    borderRadius: AppDecorations.borderRadius16,
                  ),
                  child: const Icon(
                    Icons.picture_as_pdf_rounded,
                    color: kPrimaryColor,
                    size: 24,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Divider(color: kGreyColor.withValues(alpha: 0.2), height: 1),
            const SizedBox(height: 16),

            // --- Bottom Section: Date & View Action ---
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_month_rounded,
                      size: 16,
                      color: kLightPrimaryColor,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      DateFormat('MMM dd, yyyy').format(model.testedAt),
                      style: Styles.textStyle14Bold.copyWith(color: kLightPrimaryColor),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Text(
                      'View Report',
                      style: Styles.textStyle14Bold.copyWith(color: kPrimaryColor),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 12,
                      color: kPrimaryColor,
                    ),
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
