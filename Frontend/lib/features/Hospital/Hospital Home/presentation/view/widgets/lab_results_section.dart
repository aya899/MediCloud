import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:medi_cloud_app/Core/utils/app_router.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/constant.dart';

class LabResultsSection extends StatelessWidget {
  const LabResultsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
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
          // Title row with icon
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Lab Results',
                      style: Styles.textStyle18Bold.copyWith(
                        color: kSecondaryColor,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Securely upload and send certified lab reports directly to the patient\'s file',
                      style: Styles.textStyle12.copyWith(color: kGreyColor),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Icon(
                Icons.biotech_rounded,
                size: 48,
                color: kSecondaryColor,
              ),
            ],
          ),
          const SizedBox(height: 20),
          // Upload button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                GoRouter.of(context).push(AppRouter.kHospitalPatientsListView);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: kSecondaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: AppDecorations.borderRadius16,
                ),
                elevation: 0,
              ),
              child: Text(
                'Upload',
                style: Styles.textStyle16Bold.copyWith(color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
