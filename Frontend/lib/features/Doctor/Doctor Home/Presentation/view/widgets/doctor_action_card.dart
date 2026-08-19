import 'package:flutter/material.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/constant.dart';

class DoctorActionCard extends StatelessWidget {
  final String title;
  final String description;
  final String imagePath;
  final String?
  buttonText; // خليناه الاختياري عشان كارت الـ Follow-up مش محتاجه
  final VoidCallback? onPressed;

  const DoctorActionCard({
    super.key,
    required this.title,
    required this.description,
    required this.imagePath,
    this.buttonText,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: kWhiteColor,
        borderRadius: AppDecorations.borderRadius28,
        boxShadow: const [AppDecorations.defaultShadow],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // نصوص الكارت
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Styles.textStyle22Bold.copyWith(
                        color: kDoctorPrimaryColor,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      description,
                      style: Styles.textStyle14.copyWith(
                        fontWeight: FontWeight.w600,
                        color: kLightPrimaryColor,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 24),
              // الصورة
              Image.asset(
                imagePath,
                width: 70,
                height: 70,
                fit: BoxFit.contain,
              ),
            ],
          ),

          // هنا "السر" عشان الزرار يظهر في كارت Guidelines بس
          if (buttonText != null) ...[
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: onPressed,
                style: ElevatedButton.styleFrom(
                  backgroundColor: kDoctorPrimaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: AppDecorations.borderRadius30,
                  ),
                  elevation: 0,
                ),
                child: Text(
                  buttonText!,
                  style: Styles.textStyle20Bold.copyWith(color: kWhiteColor),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
