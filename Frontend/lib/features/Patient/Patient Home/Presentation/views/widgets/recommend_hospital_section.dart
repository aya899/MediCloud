import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:medi_cloud_app/Core/utils/app_router.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Data/models/patient_home_model.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Presentation/views/widgets/custom_outline_button.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Hospital/Data/models/hospital_model.dart';

class RecommendHospitalSection extends StatelessWidget {
  final List<RecommendedHospital> hospitals;

  const RecommendHospitalSection({super.key, required this.hospitals});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // --- Header: Title & See All ---
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Recommend Hospital',
              style: Styles.textStyle20Bold.copyWith(color: kShadePrimaryColor),
            ),
            TextButton(
              onPressed: () {
                GoRouter.of(context).push(AppRouter.kExploreHospitalView);
              },
              child: Text(
                'See all',
                style: Styles.textStyle16.copyWith(
                  color: kSecondaryColor,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        // --- Horizontal List ---
        SizedBox(
          height: 130,
          child: hospitals.isEmpty
              ? const Center(child: Text('No hospitals available'))
              : ListView.builder(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  itemCount: hospitals.length,
                  itemBuilder: (context, index) {
                    final h = hospitals[index];
                    return Padding(
                      padding: const EdgeInsets.only(right: 16),
                      child: _RecommendHospitalCardFromModel(hospital: h),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

/// Internal card that maps RecommendedHospital → existing card design
class _RecommendHospitalCardFromModel extends StatelessWidget {
  final RecommendedHospital hospital;

  const _RecommendHospitalCardFromModel({required this.hospital});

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
          // --- Hospital Logo ---
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: kLightContainerColor,
              borderRadius: AppDecorations.borderRadius16,
            ),
            child: ClipRRect(
              borderRadius: AppDecorations.borderRadius16,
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

          // --- Info & Join Button ---
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  hospital.name,
                  style: Styles.textStyle18Bold.copyWith(
                    color: kShadePrimaryColor,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  '${hospital.address}, ${hospital.city}',
                  style: Styles.textStyle14.copyWith(color: kGreyColor),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 35,
                  width: 100,
                  child: CustomOutlinedButton(
                    text: 'Join',
                    onPressed: () {
                      // Convert to HospitalModel for the details view
                      final hospitalModel = HospitalModel(
                        hospitalId: hospital.hospitalId,
                        name: hospital.name,
                        address: hospital.address,
                        city: hospital.city,
                        phone: '',
                        email: '',
                        logoUrl: hospital.logoUrl,
                        description: hospital.description,
                        locationUrl: hospital.locationUrl,
                      );
                      GoRouter.of(context).push(
                        AppRouter.kHospitalDetailsView,
                        extra: hospitalModel,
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