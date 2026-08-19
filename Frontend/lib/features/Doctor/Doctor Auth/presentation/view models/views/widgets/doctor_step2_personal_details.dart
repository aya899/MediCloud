import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custom_button.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custome_textfield.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Auth/cubit/doctor_auth_cubit.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Auth/presentation/views/widgets/gender_and_birth_date_text_field_row.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Auth/presentation/views/widgets/title_text.dart';

class DoctorStep2PersonalDetails extends StatefulWidget {
  final VoidCallback onNext;
  const DoctorStep2PersonalDetails({super.key, required this.onNext});

  @override
  State<DoctorStep2PersonalDetails> createState() =>
      _DoctorStep2PersonalDetailsState();
}

class _DoctorStep2PersonalDetailsState
    extends State<DoctorStep2PersonalDetails> {
  // ✅ الحل هنا: المفتاح بقى خاص بالـ State ومش static
  // ده بيخلي المفتاح يتمسح من الذاكرة أول ما تعمل باك (Dispose)
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<DoctorAuthCubit>();

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 30),
      child: Form(
        key: _formKey, // استخدام المفتاح الجديد
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const TitleText(
              text: "Personal Details",
              color: kDoctorPrimaryColor,
            ),
            const SizedBox(height: 20),

            // حقل الرقم القومي مع الـ Strict Validation اللي عملناه للمريض
            CustomLabeledTextField(
              label: "National Number",
              hintText: "2990101******",
              controller: cubit.nationalIdController,
              labelColor: kDoctorPrimaryColor,
              textColor: kDoctorPrimaryColor,
              fillColor: kDoctorTextFieldFillColor,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(14),
              ],
              validator: (val) {
                if (val == null || val.isEmpty)
                  return "National ID is required";
                if (val.length != 14) return "Must be exactly 14 digits";

                // منع التكرار الهبلي (زي 222222)
                if (RegExp(r'(\d)\1{7,}').hasMatch(val)) {
                  return "Invalid pattern: Repeated digits";
                }

                // فحص البداية المصرية المنطقية
                if (!RegExp(r'^[2-3]').hasMatch(val)) {
                  return "Must start with 2 or 3";
                }
                return null;
              },
            ),

            const SizedBox(height: 18),

            // صف النوع وتاريخ الميلاد
            GenderAndBirthDateTextFieldRow(
              labelColor: kDoctorPrimaryColor,
              hintColor: kDoctorPrimaryColor.withOpacity(0.6),
              textColor: kDoctorPrimaryColor,
              fillColor: kDoctorTextFieldFillColor,
              borderColor: kDoctorPrimaryColor,
              iconColor: kDoctorPrimaryColor,
              onGenderChanged: (val) => cubit.gender = val,
              onBirthDateChanged: (val) {
                cubit.birthDate = val;
                // تحديث الكنترولر لو موجود
                // cubit.birthDateController.text = val ?? "";
              },
            ),

            const SizedBox(height: 40),

            Center(
              child: CustomButton(
                text: "Continue",
                backgroundColor: kDoctorPrimaryColor,
                onPressed: () {
                  // الفحص الصارم
                  if (_formKey.currentState!.validate()) {
                    widget.onNext();
                  }
                },
                width: 190,
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
