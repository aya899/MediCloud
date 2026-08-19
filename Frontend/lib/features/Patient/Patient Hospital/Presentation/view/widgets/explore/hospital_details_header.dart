import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
// Import the model
import 'package:medi_cloud_app/features/Patient/Patient%20Hospital/Data/models/hospital_model.dart';

class HospitalDetailsHeader extends StatelessWidget {
  final HospitalModel hospital; // 1. Require the model

  const HospitalDetailsHeader({super.key, required this.hospital});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // --- 1. Background Image (Network with Fallback) ---
        Container(
          height: 320,
          width: double.infinity,
          color: const Color(0xFFF0F4F8),
          child: (hospital.logoUrl != null && hospital.logoUrl!.isNotEmpty)
              ? Image.network(
                  hospital.logoUrl!,
                  fit: BoxFit.cover, // هنا خليها cover عشان تملى الهيدر
                  errorBuilder: (context, error, stackTrace) => const Center(
                    child: Icon(
                      Icons.local_hospital_rounded,
                      size: 80,
                      color: Color(0xFF9EAAAA),
                    ),
                  ),
                )
              : const Center(
                  child: Icon(
                    Icons.local_hospital_rounded,
                    size: 80,
                    color: Color(0xFF9EAAAA),
                  ),
                ),
        ),

        // --- 2. Black Gradient Overlay ---
        Container(
          height: 320,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.transparent,
                Colors.black.withAlpha(204), // 204 = 80% Opacity
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),

        // --- 3. Back Button ---
        Positioned(
          top: 0,
          left: 0,
          child: SafeArea(
            child: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white, size: 28),
              onPressed: () => GoRouter.of(context).pop(),
            ),
          ),
        ),

        // --- 4. Dynamic Hospital Name & Location ---
        Positioned(
          bottom: 24,
          left: 24,
          right: 24,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                hospital.name, // 2. Dynamic Name
                style: Styles.textStyle22Bold.copyWith(color: Colors.white),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              // --- التعديل هنا: دمجنا العنوان مع المدينة ---
              Text(
                '${hospital.address}, ${hospital.city}', 
                style: Styles.textStyle14.copyWith(color: Colors.white70),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}