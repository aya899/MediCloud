import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custom_button.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custome_textfield.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Auth/cubit/doctor_auth_cubit.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Auth/presentation/views/widgets/title_text.dart';

class DoctorStep3WorkDetails extends StatefulWidget {
  final VoidCallback onNext;
  const DoctorStep3WorkDetails({super.key, required this.onNext});

  @override
  State<DoctorStep3WorkDetails> createState() => _DoctorStep3WorkDetailsState();
}

class _DoctorStep3WorkDetailsState extends State<DoctorStep3WorkDetails> {
  // ✅ استخدام مفتاح محلي داخل الـ State لضمان استقرار الفورم عند الـ Rebuild
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // ✅ ويدجت التأكيد النهائي (Confirmation Dialog)
  void _showConfirmDialog(BuildContext context, DoctorAuthCubit cubit) {
    showDialog(
      context: context,
      barrierDismissible: false, // إجبار المستخدم على اتخاذ قرار
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: Row(
              children: const [
                Icon(Icons.verified_user_outlined, color: kDoctorPrimaryColor),
                SizedBox(width: 10),
                Text(
                  "Verify Details",
                  style: TextStyle(
                    color: kDoctorPrimaryColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Please double-check your professional info before finishing:",
                  style: TextStyle(fontSize: 14, height: 1.4),
                ),
                const SizedBox(height: 15),
                _buildInfoRow(
                  "Syndicate No:",
                  cubit.syndicateNumberController.text,
                ),
                _buildInfoRow("Hospital ID:", cubit.hospitalIdController.text),
                const SizedBox(height: 15),
                const Text(
                  "Note: Registration will fail if these details don't match our secure database.",
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
            actionsPadding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 10,
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  "Edit Data",
                  style: TextStyle(color: Colors.grey),
                ),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: kDoctorPrimaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: () {
                  Navigator.pop(context); // إغلاق الديالوج
                  cubit.registerDoctor(); // تنفيذ التسجيل الفعلي من الكيوبيت
                },
                child: const Text(
                  "Finish",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
    );
  }

  // ويدجت مساعدة لعرض البيانات داخل الديالوج
  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(color: Colors.black, fontSize: 14),
          children: [
            TextSpan(
              text: "$label ",
              style: const TextStyle(color: Colors.grey),
            ),
            TextSpan(
              text: value,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<DoctorAuthCubit>();

    return BlocListener<DoctorAuthCubit, DoctorAuthState>(
      listener: (context, state) {
        if (state is DoctorAuthSuccess) {
          widget.onNext(); // الانتقال لصفحة النجاح
        } else if (state is DoctorAuthFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.err),
              backgroundColor: Colors.red,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 30),
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const TitleText(text: "Work Details", color: kDoctorPrimaryColor),
              const SizedBox(height: 25),

              // 1. رقم النقابة
              CustomLabeledTextField(
                label: "Syndicate Number",
                hintText: "Enter your syndicate ID",
                controller: cubit.syndicateNumberController,
                labelColor: kDoctorPrimaryColor,
                textColor: kDoctorPrimaryColor,
                fillColor: kDoctorTextFieldFillColor,
                keyboardType: TextInputType.number,
                validator: (val) {
                  if (val == null || val.isEmpty) return "Required";
                  if (val.length < 4) return "Invalid syndicate number";
                  return null;
                },
              ),

              const SizedBox(height: 18),

              // 2. كود المستشفى
              CustomLabeledTextField(
                label: "Hospital ID",
                hintText: "e.g. HOSP-123",
                controller: cubit.hospitalIdController,
                labelColor: kDoctorPrimaryColor,
                textColor: kDoctorPrimaryColor,
                fillColor: kDoctorTextFieldFillColor,
                validator: (val) {
                  if (val == null || val.isEmpty) return "Required";
                  return null;
                },
              ),

              const SizedBox(height: 100),

              // 3. زرار الإنهاء مع حالة التحميل
              BlocBuilder<DoctorAuthCubit, DoctorAuthState>(
                builder: (context, state) {
                  if (state is DoctorAuthLoading) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: kDoctorPrimaryColor,
                      ),
                    );
                  }
                  return Center(
                    child: CustomButton(
                      text: "Finish",
                      backgroundColor: kDoctorPrimaryColor,
                      width: 250,
                      onPressed: () {
                        if (_formKey.currentState!.validate()) {
                          _showConfirmDialog(context, cubit);
                        }
                      },
                    ),
                  );
                },
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}
