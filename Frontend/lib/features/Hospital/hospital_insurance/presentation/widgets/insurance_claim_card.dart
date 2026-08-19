import 'package:flutter/material.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/constant.dart';
import '../../data/models/insurance_claim_model.dart';
import 'review_claim_sheet.dart';

class InsuranceClaimCard extends StatelessWidget {
  final InsuranceClaimModel claim;

  const InsuranceClaimCard({super.key, required this.claim});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (sheetContext) => ReviewClaimSheet(claim: claim, originalContext: context),
        );
      },
      borderRadius: AppDecorations.borderRadius16,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: kWhiteColor,
          borderRadius: AppDecorations.borderRadius16,
          boxShadow: const [AppDecorations.defaultShadow],
        ),
        child: Column(
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: kBackgroundColor,
                  backgroundImage: claim.patientPhoto != null ? NetworkImage(claim.patientPhoto!) : null,
                  child: claim.patientPhoto == null ? const Icon(Icons.person, color: kGreyColor) : null,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        claim.patientName,
                        style: Styles.textStyle16Bold.copyWith(color: kDarkTextColor),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'ID: ${claim.patientId.substring(0, 8)}...',
                        style: Styles.textStyle12.copyWith(color: kGreyColor),
                      ),
                    ],
                  ),
                ),
                _StatusBadge(status: claim.approvalStatus),
              ],
            ),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'PROCEDURE',
                      style: Styles.textStyle10Bold.copyWith(color: kGreyColor, letterSpacing: 1),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      claim.procedureName,
                      style: Styles.textStyle14Bold.copyWith(color: kSecondaryColor),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'COST',
                      style: Styles.textStyle10Bold.copyWith(color: kGreyColor, letterSpacing: 1),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${claim.estimatedCost} EGP',
                      style: Styles.textStyle16Bold.copyWith(color: kDarkTextColor),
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

class _StatusBadge extends StatelessWidget {
  final String status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    Color bgColor;
    Color textColor;
    String label = status.toUpperCase();

    switch (status.toLowerCase()) {
      case 'approved':
        bgColor = Colors.green.withOpacity(0.1);
        textColor = Colors.green;
        break;
      case 'rejected':
        bgColor = kErrorColor.withOpacity(0.1);
        textColor = kErrorColor;
        break;
      case 'pending':
      default:
        bgColor = Colors.orange.withOpacity(0.1);
        textColor = Colors.orange;
        label = 'PENDING';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: Styles.textStyle10Bold.copyWith(color: textColor),
      ),
    );
  }
}
