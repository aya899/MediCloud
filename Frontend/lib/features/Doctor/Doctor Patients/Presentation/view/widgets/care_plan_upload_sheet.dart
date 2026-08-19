import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Patients/Presentation/view_model/patient_profile_cubit.dart';

/// Bottom sheet for uploading a Care Plan PDF.
class CarePlanUploadSheet extends StatefulWidget {
  final String patientId;

  const CarePlanUploadSheet({super.key, required this.patientId});

  /// Helper to show this sheet from any context.
  static void show(BuildContext context, {required String patientId}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BlocProvider.value(
        value: context.read<PatientProfileCubit>(),
        child: CarePlanUploadSheet(patientId: patientId),
      ),
    );
  }

  @override
  State<CarePlanUploadSheet> createState() => _CarePlanUploadSheetState();
}

class _CarePlanUploadSheetState extends State<CarePlanUploadSheet> {
  File? _selectedFile;
  String? _fileName;
  bool _isUploading = false;

  Future<void> _pickFile() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    if (result != null && result.files.single.path != null) {
      setState(() {
        _selectedFile = File(result.files.single.path!);
        _fileName = result.files.single.name;
      });
    }
  }

  void _upload() {
    if (_selectedFile == null) return;
    setState(() => _isUploading = true);
    context
        .read<PatientProfileCubit>()
        .uploadCarePlan(widget.patientId, _selectedFile!);
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<PatientProfileCubit, PatientProfileState>(
      listener: (context, state) {
        if (state is CarePlanUploaded) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: kPrimaryColor,
            ),
          );
          // Re-fetch profile to get updated counts
          context.read<PatientProfileCubit>().fetchProfile(widget.patientId);
        } else if (state is CarePlanUploadFailed) {
          setState(() => _isUploading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errMessage),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
      child: Container(
        decoration: const BoxDecoration(
          color: kWhiteColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: EdgeInsets.only(
          left: 24,
          right: 24,
          top: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),

            // Title
            Text(
              'Upload Care Plan',
              style: Styles.textStyle20Bold.copyWith(
                color: kDarkTextColor,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Select a PDF file to upload as a care plan',
              style: Styles.textStyle12.copyWith(
                color: kGreyColor,
              ),
            ),
            const SizedBox(height: 28),

            // File picker area
            GestureDetector(
              onTap: _isUploading ? null : _pickFile,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 32),
                decoration: BoxDecoration(
                  color: const Color(0xffF0F3FA),
                  borderRadius: AppDecorations.borderRadius16,
                  border: Border.all(
                    color: kSecondaryColor.withOpacity(0.3),
                    width: 1.5,
                    style: BorderStyle.solid,
                  ),
                ),
                child: Column(
                  children: [
                    Icon(
                      _fileName != null
                          ? Icons.picture_as_pdf_rounded
                          : Icons.cloud_upload_outlined,
                      size: 48,
                      color: kSecondaryColor,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _fileName ?? 'Tap to select PDF',
                      textAlign: TextAlign.center,
                      style: Styles.textStyle14.copyWith(
                        fontWeight:
                            _fileName != null ? FontWeight.w600 : FontWeight.w400,
                        color: _fileName != null
                            ? kDarkTextColor
                            : kGreyColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Submit button
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed:
                    (_selectedFile != null && !_isUploading) ? _upload : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: kSecondaryColor,
                  disabledBackgroundColor: kSecondaryColor.withOpacity(0.4),
                  shape: RoundedRectangleBorder(
                    borderRadius: AppDecorations.borderRadius30,
                  ),
                  elevation: 0,
                ),
                child: _isUploading
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        'Submit',
                        style: Styles.textStyle16Bold.copyWith(
                          color: kWhiteColor,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
