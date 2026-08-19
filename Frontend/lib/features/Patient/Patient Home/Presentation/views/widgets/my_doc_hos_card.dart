import 'package:flutter/material.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/constant.dart';

class MyDocHosCard extends StatelessWidget {
  final String imageAsset; // دي هتاخد الـ URL بتاع السوبر بيز
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool isHospital;

  const MyDocHosCard({
    super.key,
    required this.imageAsset,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.isHospital = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 5),
      decoration: BoxDecoration(
        borderRadius: AppDecorations.borderRadius25,
        boxShadow: [AppDecorations.defaultShadow],
      ),
      child: Material(
        color: kWhiteColor,
        borderRadius: AppDecorations.borderRadius25,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppDecorations.borderRadius25,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                // --- Image Section ---
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: kPrimaryColor.withOpacity(0.1),
                    borderRadius: AppDecorations.borderRadius16,
                  ),
                  child: ClipRRect(
                    borderRadius: AppDecorations.borderRadius16,
                    child: imageAsset.isNotEmpty
                        ? Image.network(
                            imageAsset,
                            width: 80,
                            height: 80,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) => Center(
                              child: Icon(isHospital ? Icons.local_hospital_rounded : Icons.person_rounded, size: 40, color: kPrimaryColor),
                            ),
                          )
                        : Center(
                            child: Icon(isHospital ? Icons.local_hospital_rounded : Icons.person_rounded, size: 40, color: kPrimaryColor),
                          ),
                  ),
                ),

                const SizedBox(width: 16),

                // --- Info Section ---
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(title, style: Styles.textStyle18Bold.copyWith(color: const Color(0xff363853)), maxLines: 1, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 6),
                      Text(subtitle, style: Styles.textStyle14.copyWith(color: kGreyColor), maxLines: 1, overflow: TextOverflow.ellipsis),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}