import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medi_cloud_app/Core/utils/app_router.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custom_button.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custome_textfield.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Auth/cubit/patient_auth_cubit.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Auth/presentation/views/widgets/custome_phone_field.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Auth/presentation/views/widgets/signout_or_signin_row_text.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Auth/presentation/views/widgets/title_text.dart';

class Step1AccountDetails extends StatefulWidget {
  final VoidCallback onNext;
  const Step1AccountDetails({super.key, required this.onNext});

  @override
  State<Step1AccountDetails> createState() => _Step1AccountDetailsState();
}

class _Step1AccountDetailsState extends State<Step1AccountDetails> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  bool _hasMinLength = false;
  bool _hasUppercase = false;
  bool _hasLowercase = false;
  bool _hasSpecialChar = false;

  void _validatePassword(String value) {
    setState(() {
      _hasMinLength = value.length >= 8;
      _hasUppercase = value.contains(RegExp(r'[A-Z]'));
      _hasLowercase = value.contains(RegExp(r'[a-z]'));
      _hasSpecialChar = value.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'));
    });
  }

  @override
  Widget build(BuildContext context) {
    final authCubit = context.read<PatientAuthCubit>();

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 30),
      child: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const TitleText(text: "Create Account"),
            const SizedBox(height: 10),

            // ✅ الاسم الأول
            CustomLabeledTextField(
              label: "First Name",
              hintText: "First Name",
              controller: authCubit.firstNameController,
              validator:
                  (val) => val == null || val.isEmpty ? "Required" : null,
            ),
            const SizedBox(height: 18),

            // ✅ الاسم الأخير
            CustomLabeledTextField(
              label: "Last Name",
              hintText: "Last Name",
              controller: authCubit.lastNameController,
              validator:
                  (val) => val == null || val.isEmpty ? "Required" : null,
            ),
            const SizedBox(height: 18),

            // الإيميل
            // حقل الإيميل

            // حقل الإيميل
            CustomLabeledTextField(
              label: "Email",
              hintText: "example@gmail.com",
              controller: authCubit.emailController,
              validator: (val) {
                if (val == null || val.isEmpty) return "Enter your email";
                String email = val.trim().toLowerCase();
                final gmailRegex = RegExp(r'^[a-zA-Z0-9._%+-]+@gmail\.com$');
                if (!gmailRegex.hasMatch(email)) {
                  return 'Only @gmail.com addresses are allowed';
                }
                final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                if (!emailRegex.hasMatch(val.trim()))
                  return 'Invalid email address';
                return null;
              },
            ),
            const SizedBox(height: 6),

            // التليفون
            CustomPhoneField(
              title: "Phone Number",
              controller: authCubit.phoneController,
              onChanged: (val) {
                authCubit.phoneController.text = val;
              },
            ),
            const SizedBox(height: 18),

            // كلمة المرور
            CustomLabeledTextField(
              label: "Password",
              hintText: "Enter strong password",
              isPassword: true,
              controller: authCubit.passwordController,
              onChanged: _validatePassword,
              validator: (val) {
                if (!_hasMinLength ||
                    !_hasUppercase ||
                    !_hasLowercase ||
                    !_hasSpecialChar) {
                  return "Password doesn't meet all requirements";
                }
                return null;
              },
            ),
            const SizedBox(height: 12),


            // قائمة شروط كلمة المرور (Interactive Checklist)
            _buildValidationChecklist(),
            const SizedBox(height: 18),

            // تأكيد كلمة المرور
            CustomLabeledTextField(
              label: "Confirm Password",
              hintText: "Repeat your password",
              isPassword: true,
              controller: authCubit.confirmPasswordController,
              validator: (val) {
                if (val != authCubit.passwordController.text) {
                  return "Passwords do not match";
                }
                return null;
              },
            ),
            const SizedBox(height: 20),

            // الاستمرار
            Center(
              child: CustomButton(
                text: "Continue",
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    print("======= STEP 1 VALIDATED =======");
                    widget.onNext();
                  } else {
                    print("❌ Form is invalid");
                  }
                },
                width: 190,
              ),
            ),
            const SizedBox(height: 20),

            SignUpOrSignInRowText(
              text: "Already have an account?",
              actionText: "Login",
              onTap: () => context.push(AppRouter.kPatientLoginView),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildValidationChecklist() {
    return Column(
      children: [
        _buildRuleItem("At least 8 characters", _hasMinLength),
        _buildRuleItem("One uppercase letter (A-Z)", _hasUppercase),
        _buildRuleItem("One lowercase letter (a-z)", _hasLowercase),
        _buildRuleItem("One special character (!@#...)", _hasSpecialChar),
      ],
    );
  }

  Widget _buildRuleItem(String text, bool isMet) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Icon(
            isMet ? Icons.check_circle : Icons.cancel,
            color: isMet ? Colors.green : Colors.red,
            size: 16,
          ),
          const SizedBox(width: 8),
          Text(
            text,
            style: TextStyle(
              color: isMet ? Colors.green : Colors.red,
              fontSize: 13,
              fontWeight: isMet ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
