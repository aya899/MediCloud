import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medi_cloud_app/Core/utils/app_router.dart';
import 'package:medi_cloud_app/Core/utils/user_roles.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custom_button.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Auth/auth_cubit/auth_cubit.dart';

class LoginSubmitButton extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final AuthCubit authCubit;

  const LoginSubmitButton({
    super.key,
    required this.formKey,
    required this.authCubit,
  });

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthSuccess) {
          // 🛑 أهم سطر للتأكد من الـ Role اللي واصل فعلياً للزرار
          print("🚀 [AUTH SUCCESS] Role received in Button: ${state.role}");

          // التوجيه القاطع باستخدام .go لضمان مسح أي State قديمة للمريض
          if (state.role == UserRole.manager) {
            print("➡️ Routing to: MANGER HOME");

            context.go(AppRouter.kManagerMainScreen); // يذهب للمدير
          } else if (state.role == UserRole.doctor) {
            print("➡️ Routing to: DOCTOR HOME");
            context.go(AppRouter.kDoctorMainScreen);
          } else if (state.role == UserRole.hospital) {
            print("➡️ Routing to: HOSPITAL HOME");
            context.go(AppRouter.kHospitalMainScreenView);
          } else if (state.role == UserRole.patient) {
            print("➡️ Routing to: PATIENT HOME");
            context.go(AppRouter.kPatientMainScreen);
          } else {
            print("❓ Unknown Role detected: ${state.role}");
          }
        } else if (state is AuthFailure) {
          print("❌ [AUTH FAILURE] Error: ${state.errMessage}");
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                state.errMessage,
                style: const TextStyle(color: Colors.white),
              ),
              backgroundColor: Colors.redAccent,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
      builder: (context, state) {
        if (state is AuthLoading) {
          return const Center(
            child: CircularProgressIndicator(color: kPrimaryColor),
          );
        }
        return Center(
          child: CustomButton(
            text: "Log In",
            onPressed: () {
              if (formKey.currentState!.validate()) {
                print(
                  "📩 Attempting login for: ${authCubit.emailController.text.trim()}",
                );
                authCubit.login(
                  email: authCubit.emailController.text.trim(),
                  password: authCubit.passwordController.text,
                );
              }
            },
            width: 190,
          ),
        );
      },
    );
  }
}