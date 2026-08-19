import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medi_cloud_app/Core/utils/app_router.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custom_button.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Auth/cubit/patient_auth_cubit.dart';

class RegistrationSubmitButton extends StatelessWidget {
  final PatientAuthCubit authCubit;

  // ✅ دالة ترجع true لو الفورم سليمة، عشان نفتح الديالوج
  final bool Function() onPressed;

  const RegistrationSubmitButton({
    super.key,
    required this.authCubit,
    required this.onPressed,
  });

  // 1. دالة إظهار رسالة التأكيد قبل الإرسال النهائي للسيرفر
  void _showConfirmationDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: const Row(
              children: [
                Icon(Icons.info_outline, color: kPrimaryColor),
                SizedBox(width: 10),
                Text(
                  "Confirm Data",
                  style: TextStyle(
                    color: kPrimaryColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            content: const Text(
              "Are you sure all your information is correct?\n\n"
              "A confirmation email with your Medical ID will be sent to your Gmail upon registration.", // 👈 ضيف السطر ده
              style: TextStyle(fontSize: 15, height: 1.5),
            ),
            actionsPadding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 10,
            ),
            actions: [
              // زرار المراجعة
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  "Review Again",
                  style: TextStyle(
                    color: Colors.grey,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              // زرار التأكيد النهائي
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: kPrimaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                ),
                onPressed: () {
                  Navigator.pop(context); // إغلاق الديالوج
                  authCubit
                      .registerPatient(); // تنفيذ عملية التسجيل الفعلي في Supabase
                },
                child: const Text(
                  "Yes, Register",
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

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PatientAuthCubit, PatientAuthState>(
      listener: (context, state) {
        // ✅ في حالة النجاح: نروح لصفحة النجاح النهائية
        if (state is PatientAuthSuccess) {
          context.pushReplacement(AppRouter.kSuccessRegistrationView);
        }
        // ❌ في حالة الفشل: نظهر Snackbar بالأيرور
        else if (state is PatientAuthFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage),
              backgroundColor: Colors.red,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
      builder: (context, state) {
        // ⏳ حالة التحميل (Loading)
        if (state is PatientAuthLoading) {
          return const Center(
            child: CircularProgressIndicator(
              color: kPrimaryColor,
              strokeWidth: 3,
            ),
          );
        }

        // ▶️ الحالة الطبيعية للزرار
        return Center(
          child: CustomButton(
            text: "Finish and Start Using",
            fontSize: 16,
            width: 250,
            height: 45,
            onPressed: () {
              // نفحص الـ Validation الأول من خلال الـ callback اللي جاي من الصفحة
              if (onPressed()) {
                _showConfirmationDialog(context);
              }
            },
          ),
        );
      },
    );
  }
}