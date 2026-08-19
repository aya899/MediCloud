import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custom_button.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custome_textfield.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Auth/cubit/patient_auth_cubit.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Auth/presentation/views/widgets/custome_phone_field.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Auth/presentation/views/widgets/gender_and_birth_date_text_field_row.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Auth/presentation/views/widgets/title_text.dart';

class Step2PersonalDetails extends StatefulWidget {
  final VoidCallback onNext;
  const Step2PersonalDetails({super.key, required this.onNext});

  @override
  State<Step2PersonalDetails> createState() => _Step2PersonalDetailsState();
}

class _Step2PersonalDetailsState extends State<Step2PersonalDetails> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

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
            const TitleText(text: "Personal Details"),
            const SizedBox(height: 20),

            // 1. الرقم القومي
            CustomLabeledTextField(
              label: "National Number",
              hintText: "2990101******",
              controller: authCubit.nationalIdController,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(14),
              ],
              validator: (val) {
                if (val == null || val.isEmpty)
                  return "National ID is required";
                if (val.length != 14) return "Must be exactly 14 digits";
                if (!RegExp(r'^[2-3]').hasMatch(val))
                  return "Must start with 2 or 3";
                if (RegExp(r'(\d)\1\1').hasMatch(val))
                  return "Too many repeated digits";
                return null;
              },
            ),
            const SizedBox(height: 4),

            // 7. النوع وتاريخ الميلاد
            GenderAndBirthDateTextFieldRow(
              onGenderChanged: (val) => authCubit.gender = val,
              onBirthDateChanged: (val) {
                authCubit.birthDate = val;
                authCubit.birthDateController.text = val ?? "";
              },
            ),

            // 2. اسم الأم
            CustomLabeledTextField(
              label: "Mother's Name",
              hintText: "Full name as in ID",
              controller: authCubit.motherNameController,
              validator: (val) {
                if (val == null || val.isEmpty) return "Required";
                if (val.trim().split(' ').length < 2)
                  return "Enter at least two names";
                return null;
              },
            ),
            const SizedBox(height: 4),

            // ✅ 3. اسم القريب
            CustomLabeledTextField(
              label: "Relative Name",
              hintText: "Relative Full name",
              controller: authCubit.relativeNameController,
              validator: (val) {
                if (val == null || val.isEmpty)
                  return "Relative name is required";
                return null;
              },
            ),
            const SizedBox(height: 4),

            // 4. البريد الإلكتروني للقريب
            CustomLabeledTextField(
              label: "Relative Email",
              hintText: "relative@example.com",
              controller: authCubit.relativeEmailController,
              keyboardType: TextInputType.emailAddress,
              validator: (val) {
                if (val == null || val.isEmpty)
                  return "Relative email is required";
                final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                if (!emailRegex.hasMatch(val.trim()))
                  return 'Invalid email address';
                if (val.trim() == authCubit.emailController.text.trim()) {
                  return "Cannot be the same as your email";
                }
                return null;
              },
            ),
            const SizedBox(height: 4),

            // ✅ 5. رقم الطوارئ الأول
            CustomPhoneField(
              title: "Emergency Phone 1",
              controller: authCubit.emergencyPhone1Controller,
              onChanged: (phone) {
                authCubit.emergencyPhone1Controller.text = phone;
              },
            ),
            const SizedBox(height: 18),

            // ✅ 6. رقم الطوارئ الثاني
            CustomPhoneField(
              title: "Emergency Phone 2",
              controller: authCubit.emergencyPhone2Controller,
              onChanged: (phone) {
                authCubit.emergencyPhone2Controller.text = phone;
              },
            ),
            const SizedBox(height: 18),

            const SizedBox(height: 20),

            Center(
              child: CustomButton(
                text: "Continue",
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    widget.onNext();
                  }
                },
                width: 190,
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}
