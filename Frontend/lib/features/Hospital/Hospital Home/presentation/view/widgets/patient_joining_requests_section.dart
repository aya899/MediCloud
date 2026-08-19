import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:medi_cloud_app/Core/utils/app_router.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/constant.dart';

class PatientJoiningRequestsSection extends StatelessWidget {
  const PatientJoiningRequestsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Navigation logic moved from hosptial_home_view_body.dart
        GoRouter.of(context).push(AppRouter.kPatientJoiningRequestView);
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
              'Patient Joining Requests',
              style: Styles.textStyle18Bold.copyWith(color: kSecondaryColor),
            ),
            const SizedBox(height: 6),
            Text(
              'Review and process new patient registration requests.',
              style: Styles.textStyle12.copyWith(color: kGreyColor),
            ),
            const SizedBox(height: 24),
            Align(
              alignment: Alignment.bottomRight,
              child: Icon(
                Icons.person_add_alt_1_rounded,
                size: 40,
                color: kSecondaryColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
