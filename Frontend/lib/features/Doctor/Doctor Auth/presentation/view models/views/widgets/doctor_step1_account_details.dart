import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medi_cloud_app/Core/utils/app_router.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custom_button.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custome_textfield.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Auth/cubit/doctor_auth_cubit.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Auth/presentation/views/widgets/custome_phone_field.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Auth/presentation/views/widgets/sign_up_row_for_new_account_creation.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Auth/presentation/views/widgets/signout_or_signin_row_text.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Auth/presentation/views/widgets/title_text.dart';

class DoctorStep1AccountDetails extends StatefulWidget {
  final VoidCallback onNext;
  const DoctorStep1AccountDetails({super.key, required this.onNext});

  @override
  State<DoctorStep1AccountDetails> createState() =>
      _DoctorStep1AccountDetailsState();
}

class _DoctorStep1AccountDetailsState extends State<DoctorStep1AccountDetails> {
  // ✅ استخدام مفتاح محلي داخل الـ State لضمان عدم حدوث تكرار
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // متغيرات مراقبة شروط الباسورد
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
    final cubit = context.read<DoctorAuthCubit>();

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 30),
      child: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const TitleText(
              text: "Create Doctor Account",
              color: kDoctorPrimaryColor,
            ),
            const SizedBox(height: 10),

            // الاسم الأول والأخير
            SignUpRowInputForNewAccountCreation(
              controller1: cubit.firstNameController,
              controller2: cubit.lastNameController,
              Label1: "First Name",
              hintText1: "First Name",
              Label2: "Last Name",
              hintText2: "Last Name",
              labelColor: kDoctorPrimaryColor,
              textColor: kDoctorPrimaryColor,
              fillColor: kDoctorTextFieldFillColor,
              validator1:
                  (val) => val == null || val.isEmpty ? "Required" : null,
              validator2:
                  (val) => val == null || val.isEmpty ? "Required" : null,
            ),

            // الإيميل
            CustomLabeledTextField(
              label: "Email",
              hintText: "doctor@hospital.com",
              controller: cubit.emailController,
              labelColor: kDoctorPrimaryColor,
              textColor: kDoctorPrimaryColor,
              fillColor: kDoctorTextFieldFillColor,
              validator: (val) {
                if (val == null || val.isEmpty) return "Enter your email";
                final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                if (!emailRegex.hasMatch(val.trim()))
                  return 'Invalid email address';
                return null;
              },
            ),

            const SizedBox(height: 16),

            // رقم التليفون (تم ربطه بالـ Cubit ومعالجة الـ validation الصارم داخله)
            CustomPhoneField(
              title: "Phone Number",
              controller: cubit.phoneController,
              labelColor: kDoctorPrimaryColor,
              borderColor: kDoctorPrimaryColor,
              textColor: kDoctorPrimaryColor,
              fillColor: kDoctorTextFieldFillColor,
              onChanged: (val) => cubit.phoneController.text = val,
            ),

            const SizedBox(height: 18),

            // الباسورد (مفصل لوحده عشان الـ Checklist)
            CustomLabeledTextField(
              label: "Password",
              hintText: "Enter strong password",
              isPassword: true,
              controller: cubit.passwordController,
              labelColor: kDoctorPrimaryColor,
              textColor: kDoctorPrimaryColor,
              fillColor: kDoctorTextFieldFillColor,
              obscureIconColor: kDoctorPrimaryColor,
              onChanged: _validatePassword,
              validator: (val) {
                if (!_hasMinLength ||
                    !_hasUppercase ||
                    !_hasLowercase ||
                    !_hasSpecialChar) {
                  return "Password requirements not met";
                }
                return null;
              },
            ),

            const SizedBox(height: 6),

            // ✅ الـ Checklist التفاعلية باللون الخاص بالدكتور
            _buildPasswordChecklist(),

            const SizedBox(height: 18),

            // تأكيد الباسورد
            CustomLabeledTextField(
              label: "Confirm Password",
              hintText: "Repeat password",
              isPassword: true,
              controller: cubit.confirmPasswordController,
              labelColor: kDoctorPrimaryColor,
              textColor: kDoctorPrimaryColor,
              fillColor: kDoctorTextFieldFillColor,
              obscureIconColor: kDoctorPrimaryColor,
              validator: (val) {
                if (val != cubit.passwordController.text)
                  return "Passwords don't match";
                return null;
              },
            ),

            const SizedBox(height: 20),

            Center(
              child: CustomButton(
                text: "Continue",
                backgroundColor: kDoctorPrimaryColor,
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    print("✅ DOCTOR STEP 1 VALIDATED");
                    widget.onNext();
                  }
                },
                width: 190,
              ),
            ),

            const SizedBox(height: 20),

            SignUpOrSignInRowText(
              text: "Already have an account?",
              actionText: "Login",
              actionTextColor: kDoctorPrimaryColor,
              onTap: () {
                GoRouter.of(context).pushReplacement(AppRouter.kDoctorAuthView);
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // ميثود بناء قائمة الشروط
  Widget _buildPasswordChecklist() {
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
