import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:medi_cloud_app/Core/theme/theme_app.dart';
import 'package:medi_cloud_app/Core/utils/app_router.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Presentation/views/widgets/custom_outline_button.dart';

// Import the Hospital Model
import 'package:medi_cloud_app/features/Patient/Patient%20Hospital/Data/models/hospital_model.dart';

class RecomndHospitalCard extends StatelessWidget {
  final HospitalModel hospital; // Add the model

  const RecomndHospitalCard({super.key, required this.hospital});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 280,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kWhiteColor,
        borderRadius: AppDecorations.borderRadius25,
        boxShadow: [AppDecorations.defaultShadow],
      ),
      child: Row(
        children: [
          // --- Hospital Logo Section (Network with Fallback) ---
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: kLightContainerColor, // لون الخلفية الرمادي الفاتح
              borderRadius: AppDecorations.borderRadius16,
            ),
            child: ClipRRect(
              borderRadius: AppDecorations.borderRadius16,
              // اللوجيك: لو في صورة اعرضها، لو مفيش اعرض الأيقونة
              child: (hospital.logoUrl != null && hospital.logoUrl!.isNotEmpty)
                  ? Image.network(
                      hospital.logoUrl!,
                      width: 80,
                      height: 80,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => const Icon(
                        Icons.local_hospital_rounded,
                        size: 40,
                        color: kGreyColor,
                      ),
                    )
                  : const Icon(
                      Icons.local_hospital_rounded,
                      size: 40,
                      color: Color(0xFF9EAAAA),
                    ),
            ),
          ),
    
          const SizedBox(width: 16),

          // --- Hospital Info & Action Section ---
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Dynamic Hospital Name
                Text(
                  hospital.name,
                  style: Styles.textStyle18Bold.copyWith(color: kShadePrimaryColor),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis, 
                ),
                const SizedBox(height: 4),
                
                // --- التعديل هنا: Dynamic Location (Address + City) ---
                Text(
                  '${hospital.address}, ${hospital.city}',
                  style: Styles.textStyle14.copyWith(color: kGreyColor),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 10),
                
                // Join Button
                SizedBox(
                  height: 35, 
                  width: 100,
                  child: CustomOutlinedButton(
                    text: 'Join',
                    onPressed: () {
                      // Navigate and pass the specific hospital object!
                      GoRouter.of(context).push(
                        AppRouter.kHospitalDetailsView, 
                        extra: hospital,
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}