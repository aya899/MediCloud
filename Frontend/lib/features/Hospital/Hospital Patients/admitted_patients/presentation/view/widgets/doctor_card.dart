import 'package:flutter/material.dart';
import 'package:medi_cloud_app/Core/utils/app_images.dart';

class DoctorCard extends StatelessWidget {
  final String? name;
  final String? email;
  final String? photoUrl; // ✅ أضفنا ده عشان الصورة تتغير
  final Widget? confirmButton;
  final VoidCallback? onTap; // ✅ أضفنا ده عشان نتحكم في الضغطة من بره

  const DoctorCard({
    super.key,
    this.name,
    this.email,
    this.photoUrl,
    this.confirmButton,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      // ✅ لفينا الويدجيت عشان تقبل الضغط
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.shade200, width: 1),
              ),
              padding: const EdgeInsets.all(2),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child:
                    (photoUrl != null && photoUrl!.isNotEmpty)
                        ? Image.network(
                          // ✅ لو فيه رابط صورة اعرضه
                          photoUrl!,
                          fit: BoxFit.cover,
                          errorBuilder:
                              (context, error, stackTrace) => Image.asset(
                                Assets.imagesDoctorProfilePhoto,
                              ), // لو الرابط باظ اعرض الـ Asset
                        )
                        : Image.asset(
                          // ✅ لو مفيش رابط اعرض الصورة الافتراضية
                          Assets.imagesDoctorProfilePhoto,
                          fit: BoxFit.cover,
                        ),
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              // ✅ استخدمنا Expanded عشان لو الاسم طويل ميكسرش الـ Row
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name ?? "Dr. Unknown",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 5),
                  Text(
                    email ?? "no-email@medicloud.com",
                    style: const TextStyle(
                      color: Color(0XFF707070),
                      fontSize: 12,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (confirmButton != null) ...[
              const SizedBox(width: 10),
              confirmButton!,
            ],
          ],
        ),
      ),
    );
  }
}
