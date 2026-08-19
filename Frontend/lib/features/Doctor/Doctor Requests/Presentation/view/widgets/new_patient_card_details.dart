import 'package:flutter/material.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/constant.dart';

class NewPatientCard extends StatelessWidget {
  final String name;
  final String subTitle; // غيرنا email لـ subTitle عشان نخليه مرن
  final String imagePath;
  final VoidCallback onTap;
  final String buttonText;
  final Color? buttonColor; // إضافة اختيارية للتحكم في لون الزرار

  const NewPatientCard({
    super.key,
    required this.name,
    required this.subTitle,
    required this.imagePath,
    required this.onTap,
    this.buttonText = 'Confirm',
    this.buttonColor,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: kWhiteColor,
          borderRadius: AppDecorations.borderRadius20,
          boxShadow: const [AppDecorations.defaultShadow],
        ),
        child: Row(
          children: [
            // Patient avatar
            Container(
              height: 54, // كبرناه سنة عشان الوضوح
              width: 54,
              decoration: BoxDecoration(
                color: kSecondaryColor.withOpacity(0.1),
                shape: BoxShape.circle,
                image:
                    imagePath.isNotEmpty &&
                            imagePath != 'assets/images/user.png'
                        ? DecorationImage(
                          image: AssetImage(imagePath),
                          fit: BoxFit.cover,
                        )
                        : null,
              ),
              child:
                  (imagePath.isEmpty || imagePath == 'assets/images/user.png')
                      ? const Icon(
                        Icons.person_rounded,
                        color: kSecondaryColor,
                        size: 32,
                      )
                      : null,
            ),
            const SizedBox(width: 12),
            // Patient details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Styles.textStyle16Bold.copyWith(
                      color: kDarkTextColor,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: kSecondaryColor.withOpacity(0.08), // لون أهدى شوية
                      borderRadius: AppDecorations.borderRadius10,
                    ),
                    child: Text(
                      subTitle, // هنا هيظهر السن وفصيلة الدم مثلاً
                      style: Styles.textStyle10Bold.copyWith(
                        color: kSecondaryColor,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            // Action button
            ElevatedButton(
              onPressed: onTap,
              style: ElevatedButton.styleFrom(
                backgroundColor: buttonColor ?? kSecondaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: AppDecorations.borderRadius20,
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 8,
                ),
                elevation: 0,
              ),
              child: Text(
                buttonText,
                style: Styles.textStyle14Bold.copyWith(
                  // صغرنا الخط سنة عشان المساحة
                  color: kWhiteColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
