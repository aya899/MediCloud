import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
// الـ Import الصحيح للمكتبة اللي أنت ضايفها في الـ pubspec
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:intl_phone_field/country_picker_dialog.dart';

import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/constant.dart';

class CustomPhoneField extends StatelessWidget {
  final TextEditingController? controller;
  final String title;
  final Function(String)? onChanged;
  final String? Function(String?)? validator;
  final Color? labelColor;
  final Color? fillColor;
  final Color? hintColor;
  final Color? textColor;
  final Color? borderColor;

  const CustomPhoneField({
    super.key,
    this.controller,
    required this.title,
    this.onChanged,
    this.validator,
    this.labelColor,
    this.fillColor,
    this.hintColor,
    this.textColor,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Styles.textStyle18Bold.copyWith(
            color: labelColor ?? const Color(0xff0D1B34),
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 12),
        IntlPhoneField(
          controller: controller,
          languageCode: "en",
          invalidNumberMessage: "Invalid phone number",
          autovalidateMode: AutovalidateMode.onUserInteraction,
          style: TextStyle(color: textColor ?? Colors.black),
          decoration: InputDecoration(
            hintText: '0000 000-000',
            hintStyle: Styles.textStyle16.copyWith(
              color: hintColor ?? kPrimaryColor.withOpacity(0.6),
            ),
            filled: true,
            fillColor: fillColor ?? kTexrFieldFillColor,

            // 1. البوردر الأساسي (بدون فوكس وبدون خطأ)
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: BorderSide.none,
            ),

            // 2. البوردر وقت الخطأ (ده اللي بيخلي الراديوس يثبت)
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: const BorderSide(color: Colors.red, width: 1.5),
            ),

            // 3. البوردر وقت الخطأ وإنت دايس جوه الخانة (مهم جداً للراديوس)
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: const BorderSide(color: Colors.red, width: 2.0),
            ),

            // 4. البوردر وقت ما ميكونش فيه خطأ وإنت دايس جوه الخانة
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: BorderSide(
                color: borderColor ?? kPrimaryColor,
                width: 1.0,
              ),
            ),

            errorStyle: const TextStyle(fontSize: 11, color: Colors.red),

            contentPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 16,
            ),
            counterText: "",
          ),
          initialCountryCode: 'EG',
          dropdownIcon: Icon(
            Icons.keyboard_arrow_down,
            color: borderColor ?? kGreyColor,
          ),
          dropdownTextStyle: TextStyle(
            color: textColor ?? kPrimaryColor,
            fontWeight: FontWeight.bold,
          ),
          pickerDialogStyle: PickerDialogStyle(
            searchFieldPadding: const EdgeInsets.all(16),
            countryCodeStyle: TextStyle(color: textColor ?? kPrimaryColor),
          ),
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly, // يكتب أرقام بس
            LengthLimitingTextInputFormatter(10),
          ],
          validator: (phone) {
            if (phone == null || phone.number.isEmpty) {
              return "Phone number is required";
            }

            // 1️⃣ فحص التكرار (حتى لو 10 أرقام)
            // لو الرقم كله شبه بعضه أو فيه تكرار ممل (أكتر من 6 مرات)
            if (RegExp(r'(\d)\1{6,}').hasMatch(phone.number)) {
              return "Invalid pattern: Repeated digits";
            }

            // 2️⃣ فحص البداية (ممنوع يبدأ بـ 0)
            if (phone.number.startsWith('0')) {
              return "Enter number without leading 0";
            }

            // 3️⃣ فحص الصيغة المصرية الصارمة
            if (phone.countryISOCode == 'EG') {
              // لازم يبدأ بـ 10 أو 11 أو 12 أو 15 حصراً
              if (!RegExp(r'^(10|11|12|15)').hasMatch(phone.number)) {
                return "Must start with 10, 11, 12, or 15";
              }

              // لازم يكمل الـ 10 أرقام
              if (phone.number.length < 10) {
                return "Incomplete: 10 digits required";
              }

              // فحص أخير للتأكد إن مفيش "هبد" عشوائي (اختياري بس بيقفلها صح)
              if (RegExp(r'0123456789|9876543210').hasMatch(phone.number)) {
                return "Invalid sequential pattern";
              }
            }

            // ✅ مش هيرجع null (يعني نجاح) غير لو الرقم 10 أرقام ومطابق لكل اللي فوق
            return null;
          },
          onChanged: (phone) {
            if (onChanged != null) {
              onChanged!(phone.number);
            }
          },
        ),
      ],
    );
  }
}
