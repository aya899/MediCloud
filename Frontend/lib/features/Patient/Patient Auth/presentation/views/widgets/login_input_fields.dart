import 'package:flutter/material.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custome_textfield.dart';
import 'package:medi_cloud_app/features/Auth/auth_cubit/auth_cubit.dart'; // تأكد إن الـ Import للكيوبيت العام

class LoginInputFields extends StatelessWidget {
  final AuthCubit authCubit;
  const LoginInputFields({super.key, required this.authCubit});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CustomLabeledTextField(
          controller: authCubit.emailController,
          label: "Email Address",
          // ✅ تعديل الـ Hint عشان يبقى احترافي وعام
          hintText: "Enter your registered email",
          keyboardType: TextInputType.emailAddress,
          validator: (val) {
            if (val == null || val.isEmpty) {
              return "Email is required";
            }

            // ✅ Regex مرن يقبل Gmail, Outlook, Hospital Mails, etc.
            final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');

            if (!emailRegex.hasMatch(val.trim())) {
              return 'Please enter a valid email address';
            }
            return null;
          },
        ),
        const SizedBox(height: 18),
        CustomLabeledTextField(
          controller: authCubit.passwordController,
          label: "Password",
          hintText: "••••••••••••", // شكل النقط بيبقى أشيك في الباسورد
          isPassword: true,
          validator: (val) {
            if (val == null || val.isEmpty) {
              return "Password is required";
            }
            if (val.length < 6) {
              return "Password must be at least 6 characters";
            }
            return null;
          },
        ),
      ],
    );
  }
}
