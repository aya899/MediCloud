import 'package:flutter/material.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/constant.dart';

// Import the Hospital Model
import 'package:medi_cloud_app/features/Patient/Patient%20Hospital/Data/models/hospital_model.dart';

class ExploreHospitalCard extends StatelessWidget {
  final VoidCallback onTap;
  final HospitalModel hospital; // Add the model here

  const ExploreHospitalCard({
    super.key,
    required this.onTap,
    required this.hospital, // Require it in the constructor
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          AppDecorations.bottomBarShadow, // Your awesome shadow
        ],
      ),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- Hospital Image/Logo Section (Network with Fallback) ---
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: Color(0xFFF0F4F8), // لون الخلفية الرمادي الشيك
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(16),
                      topRight: Radius.circular(16),
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(16),
                      topRight: Radius.circular(16),
                    ),
                    // هنا بنسأل: في رابط صورة جاي من الباك إند؟
                    child: (hospital.logoUrl != null && hospital.logoUrl!.isNotEmpty)
                        ? Image.network(
                            hospital.logoUrl!,
                            fit: BoxFit.cover,
                            width: double.infinity,
                            // لو الرابط فيه مشكلة، نعرض الأيقونة
                            errorBuilder: (context, error, stackTrace) => const Center(
                              child: Icon(Icons.local_hospital_rounded, size: 45, color: Color(0xFF9EAAAA)),
                            ),
                          )
                        // لو مفيش رابط أصلاً، نعرض الأيقونة
                        : const Center(
                            child: Icon(Icons.local_hospital_rounded, size: 45, color: Color(0xFF9EAAAA)),
                          ),
                  ),
                ),
              ),
              
              // --- Hospital Details Section ---
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Dynamic Hospital Name
                    Text(
                      hospital.name, 
                      style: Styles.textStyle16Bold.copyWith(color: Colors.black),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    
                    // Dynamic Hospital City
                    Text(
                      hospital.city, 
                      style: Styles.textStyle14.copyWith(color: kGreyColor),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}