import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/Core/utils/app_images.dart'; 
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custom_expandable_section.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custom_stop_follow_up_dialog.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Presentation/view_model/patient_home_cubit.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Data/models/patient_home_model.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Presentation/views/widgets/my_doc_hos_card.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Hospital/Presentation/view/widgets/explore/hospital_location_section.dart'; 
import 'package:medi_cloud_app/features/Patient/Patient%20Hospital/Data/models/hospital_model.dart';

class HospitalProfileTab extends StatelessWidget {
  final MyHospitalInfo hospital;

  const HospitalProfileTab({super.key, required this.hospital});

  @override
  Widget build(BuildContext context) {
    // نحولها لموديل عشان لوكيشن سيكشن يقرأ براحته
    final locationModel = HospitalModel(
      hospitalId: hospital.hospitalId,
      name: hospital.name,
      address: hospital.address,
      city: hospital.city,
      phone: hospital.phone,
      email: hospital.email,
      logoUrl: hospital.logoUrl,
      description: hospital.description,
      locationUrl: hospital.locationUrl,
    );

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // --- 1. Hospital Info Card ---
          MyDocHosCard(
            imageAsset: (hospital.logoUrl != null && hospital.logoUrl!.isNotEmpty) 
                ? hospital.logoUrl! 
                : Assets.imagesSaudiGerman, 
            title: hospital.name, 
            subtitle: '${hospital.address}, ${hospital.city}', 
            onTap: () {},
          ),
          
          const SizedBox(height: 16),

          // --- 2. About Section ---
          CustomExpandableSection(
            title: 'About Hospital',
            fullText: hospital.description.isEmpty ? 'No description available.' : hospital.description,
          ),
          
          const SizedBox(height: 16),

          // --- 3. Location Section ---
          HospitalLocationSection(hospital: locationModel),
          
          const SizedBox(height: 32),

          // --- 4. Leave Hospital Button & Dialog ---
          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (dialogContext) {
                    return CustomStopFollowUpDialog(
                       title: 'Leave Hospital',
                       subtitle: 'Are you sure you want to leave this hospital? This will also cancel any active doctor follow-ups.',
                       onConfirm: () {
                          Navigator.of(dialogContext).pop();
                          context.read<PatientHomeCubit>().leaveHospital();
                       },
                    );
                  },
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: kErrorColor, 
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: AppDecorations.borderRadius16,
                ),
              ),
              child: Text(
                'Leave Hospital',
                style: Styles.textStyle16Bold.copyWith(color: kWhiteColor),
              ),
            ),
          ),
          
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}