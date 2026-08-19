import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/cubit/patient_profile_appearance_cubit.dart';
import 'package:medi_cloud_app/constant.dart';

class CustomeProfileImage extends StatelessWidget {
  final String? photoUrl;
  final bool isEditing;

  const CustomeProfileImage({
    super.key,
    this.photoUrl,
    required this.isEditing,
  });

  Future<void> _pickAndUploadImage(BuildContext context) async {
    final picker = ImagePicker();
    final XFile? pickedFile = await picker.pickImage(
      source: ImageSource.gallery, // أو ImageSource.camera
      imageQuality: 70, // لتقليل مساحة الصورة قبل الرفع
    );

    if (pickedFile != null) {
      // نستخدم الـ Cubit لرفع الصورة
      context.read<PatientProfileAppearanceCubit>().updateProfileImage(
        File(pickedFile.path),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Stack(
        children: [
          CircleAvatar(
            radius: 65,
            backgroundColor: kPrimaryColor.withOpacity(0.1),
            child: (photoUrl != null && photoUrl!.isNotEmpty)
                ? ClipOval(
                    child: Image.network(
                      photoUrl!,
                      width: 130,
                      height: 130,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(Icons.person, size: 60, color: kPrimaryColor);
                      },
                    ),
                  )
                : const Icon(Icons.person, size: 60, color: kPrimaryColor),
          ),
          if (isEditing)
            Positioned(
              bottom: 0,
              right: 0,
              child: GestureDetector(
                onTap: () => _pickAndUploadImage(context),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: kPrimaryColor,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.camera_alt,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
