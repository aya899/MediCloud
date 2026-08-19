import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:medi_cloud_app/Core/utils/app_router.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Presentation/views/widgets/custom_outline_button.dart';
// 1. استيراد الموديل
import 'package:medi_cloud_app/features/Patient/Patient%20Doctor/Data/models/doctor_model.dart';

class RecommendDoctorCard extends StatelessWidget {
  // 2. إضافة متغير الدكتور
  final DoctorModel doctor;

  const RecommendDoctorCard({super.key, required this.doctor});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 310, 
      height: 140, 
      decoration: BoxDecoration(
        color: kWhiteColor,
        borderRadius: AppDecorations.borderRadius25,
        boxShadow: [AppDecorations.defaultShadow],
      ),
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Container(
              width: 105,
              decoration: BoxDecoration(
                color: kPrimaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.only(
                  topLeft: AppDecorations.borderRadius25.topLeft,
                  bottomLeft: AppDecorations.borderRadius25.bottomLeft,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.only(
                  topLeft: AppDecorations.borderRadius25.topLeft,
                  bottomLeft: AppDecorations.borderRadius25.bottomLeft,
                ),
                child: (doctor.photoUrl != null && doctor.photoUrl!.isNotEmpty)
                    ? Image.network(
                        doctor.photoUrl!,
                        width: 105,
                        height: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => const Center(
                          child: Icon(Icons.person_rounded, size: 40, color: kPrimaryColor),
                        ),
                      )
                    : const Center(
                        child: Icon(Icons.person_rounded, size: 40, color: kPrimaryColor),
                      ),
              ),
            ),
          ),
          
          const SizedBox(width: 16),
          
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 16.0, bottom: 16.0, right: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    doctor.name, // 3. اسم الدكتور ديناميك
                    style: Styles.textStyle18Bold.copyWith(color: kShadePrimaryColor),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    doctor.hospitalName, // 4. اسم المستشفى ديناميك
                    style: Styles.textStyle14.copyWith(color: kGreyColor),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 38,
                    width: 100,
                    child: CustomOutlinedButton(
                      text: 'follow up',
                      onPressed: () {
                        // 5. الحل السحري: نبعت الموديل كامل للراوتر
                        GoRouter.of(context).push(
                          AppRouter.kDoctorDetailsView,
                          extra: doctor, 
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}