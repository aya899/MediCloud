import 'package:flutter/material.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/Core/utils/app_images.dart';

class AdmittedPatientCard extends StatelessWidget {
  final String name;
  final String email;
  final String imageUrl;
  final String? doctorName; // ✅ أضفنا اسم الدكتور
  final VoidCallback onTap;

  const AdmittedPatientCard({
    super.key,
    required this.name,
    required this.email,
    required this.imageUrl,
    required this.onTap,
    this.doctorName, // ✅ تمرير اختياري
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            // صورة المريض
            Container(
              height: 48,
              width: 48,
              decoration: BoxDecoration(
                color: const Color(0xff415FA6).withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child:
                    imageUrl.isNotEmpty
                        ? Image.network(
                          imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder:
                              (context, error, stackTrace) => Image.asset(
                                Assets.imagesUser,
                                fit: BoxFit.cover,
                              ),
                        )
                        : Image.asset(Assets.imagesUser, fit: BoxFit.cover),
              ),
            ),
            const SizedBox(width: 12),
            // تفاصيل المريض
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: Styles.textStyle16.copyWith(
                      fontWeight: FontWeight.bold,
                      color: const Color(0xff1A1C1E),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  // عرض اسم الدكتور المتابع
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xffF1F4FA),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      doctorName ?? "No doctor assigned", // ✅ التغيير هنا
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: Color(0xff415FA6),
                        letterSpacing: 0.5,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            // زر العرض
            ElevatedButton(
              onPressed: onTap,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xff415FA6),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                elevation: 0,
              ),
              child: const Text(
                'View Profile',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
