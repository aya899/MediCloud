import 'package:flutter/material.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/constant.dart';

class MedicalReportRequestsSection extends StatelessWidget {
  const MedicalReportRequestsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // TODO: Navigate to Medical Report Requests screen when route is created
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: AppDecorations.borderRadius16,
          boxShadow: const [AppDecorations.defaultShadow],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Medical Report Requests',
              style: Styles.textStyle18Bold.copyWith(color: kSecondaryColor),
            ),
            const SizedBox(height: 6),
            Text(
              'Review and process patient requests for comprehensive hospital stay reports',
              style: Styles.textStyle12.copyWith(color: kGreyColor),
            ),
            const SizedBox(height: 24),
            Align(
              alignment: Alignment.bottomRight,
              child: Icon(
                Icons.arrow_forward_rounded,
                size: 36,
                color: kSecondaryColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
