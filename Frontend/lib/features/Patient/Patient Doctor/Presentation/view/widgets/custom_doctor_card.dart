import 'package:flutter/material.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/constant.dart';

// Import the Doctor Model
import 'package:medi_cloud_app/features/Patient/Patient%20Doctor/Data/models/doctor_model.dart';

class CustomDoctorCard extends StatelessWidget {
  final VoidCallback onTap; 
  final DoctorModel doctor; // ضفنا الموديل هنا

  const CustomDoctorCard({
    super.key, 
    required this.onTap, 
    required this.doctor, // طلبناه في الـ Constructor
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [AppDecorations.bottomBarShadow],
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
              // --- Doctor Image Section (Network with Fallback) ---
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: kPrimaryColor.withOpacity(0.1),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(16),
                      topRight: Radius.circular(16),
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(16),
                      topRight: Radius.circular(16),
                    ),
                    child: (doctor.photoUrl != null && doctor.photoUrl!.isNotEmpty)
                        ? Image.network(
                            doctor.photoUrl!,
                            width: double.infinity,
                            fit: BoxFit.cover, 
                            errorBuilder: (context, error, stackTrace) => const Center(
                              child: Icon(Icons.person_rounded, size: 50, color: kPrimaryColor),
                            ),
                          )
                        : const Center(
                            child: Icon(Icons.person_rounded, size: 50, color: kPrimaryColor),
                          ),
                  ),
                ),
              ),
              
              // --- Doctor Details Section ---
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // الاسم ديناميك
                    Text(
                      doctor.name,
                      style: Styles.textStyle16Bold.copyWith(color: Colors.black),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis, 
                    ),
                    const SizedBox(height: 4),
                    // التخصص ديناميك (أو ممكن تحط اسم المستشفى doctor.hospitalName)
                    Text(
                      doctor.specialization,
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