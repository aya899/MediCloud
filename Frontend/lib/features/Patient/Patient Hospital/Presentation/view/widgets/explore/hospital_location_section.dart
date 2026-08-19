import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/Core/utils/app_images.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Hospital/Presentation/view%20model/hospital_details_cubit.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Hospital/Data/models/hospital_model.dart';

class HospitalLocationSection extends StatelessWidget {
  final HospitalModel hospital; 

  const HospitalLocationSection({super.key, required this.hospital});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: AppDecorations.borderRadius25,
        boxShadow: [AppDecorations.defaultShadow],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Location',
            style: Styles.textStyle16Bold.copyWith(color: Colors.black87),
          ),
          const SizedBox(height: 16),
          
          // --- Map Image with Tap Action ---
          InkWell(
            onTap: () {
              // 3. هنا بنشيك: هل المستشفى دي ليها لينك متسجل في الداتا بيز؟
              if (hospital.locationUrl != null && hospital.locationUrl!.isNotEmpty) {
                // لو ليها، افتح اللينك الحقيقي
                context.read<HospitalDetailsCubit>().openGoogleMaps(hospital.locationUrl!);
              } else {
                // لو ملهاش، طلّع رسالة لليوزر تفهمه
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Location URL is not available for this hospital yet.'),
                    backgroundColor: Colors.redAccent,
                  ),
                );
              }
            },
            borderRadius: BorderRadius.circular(16),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              // هنسيب الصورة الثابتة بتاعتك زي ما هي كـ Placeholder شيك
              child: Image.asset(
                Assets.imagesSaudiGermanMap, 
                height: 150,
                width: double.infinity,
                fit: BoxFit.cover, 
              ),
            ),
          ),
        ],
      ),
    );
  }
}