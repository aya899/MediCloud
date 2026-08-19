import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Home/cubit/doctor_profile_appearance_cubit.dart';

class CustomeDoctorProfileImage extends StatelessWidget {
  const CustomeDoctorProfileImage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<
      DoctorProfileAppearanceCubit,
      DoctorProfileAppearanceState
    >(
      builder: (context, state) {
        String? photoUrl;
        bool isLoading = state is DoctorProfileAppearanceLoading;

        if (state is DoctorProfileAppearanceSuccess)
          photoUrl = state.doctor.photoUrl;
        if (state is DoctorProfileAppearanceUpdating)
          photoUrl = state.doctor.photoUrl;

        return Center(
          child: Stack(
            alignment: Alignment.bottomRight,
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: kDoctorPrimaryColor, width: 2),
                  color: kLightContainerColor,
                ),
                child: ClipOval(
                  child:
                      isLoading
                          ? const Center(
                            child: CircularProgressIndicator(
                              color: kDoctorPrimaryColor,
                            ),
                          )
                          : (photoUrl != null && photoUrl.isNotEmpty)
                          ? Image.network(
                            photoUrl,
                            fit: BoxFit.cover,
                            // لو اللينك بايظ أو حصل مشكلة في التحميل
                            errorBuilder:
                                (context, error, stackTrace) => const Icon(
                                  Icons.person,
                                  size: 80,
                                  color: kGreyColor,
                                ),
                          )
                          : const Icon(
                            Icons.person,
                            size: 80,
                            color: kGreyColor,
                          ), // البديل لو مفيش صورة أصلاً
                ),
              ),
              // زرار الرفع
              GestureDetector(
                onTap:
                    () =>
                        context
                            .read<DoctorProfileAppearanceCubit>()
                            .uploadProfileImage(),
                child: CircleAvatar(
                  radius: 18,
                  backgroundColor: kDoctorPrimaryColor,
                  child: const Icon(
                    Icons.camera_alt,
                    color: kWhiteColor,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
