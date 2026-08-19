import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/constant.dart';

Widget customeProfileField({
  required String label,
  required String hint,
  bool isEmail = false,
  bool readOnly = true,
  bool isPhone = false,
  bool isPatient = true, // 👈 ضفنا الفلاج ده، وخليناه true كافتراضي
  TextEditingController? controller,
}) {
  // 👈 اللوجيك اللي أنت طلبته:
  // لو مريض (isPatient == true) -> ياخد الـ kPrimaryColor
  // لو مش مريض (دكتور مثلاً) -> ياخد الـ kSecondaryColor
  final Color themeColor = isPatient ? kPrimaryColor : kSecondaryColor;

  return Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Styles.textStyle16Bold),
        const SizedBox(height: 8),
        Theme(
          data: ThemeData(
            textSelectionTheme: TextSelectionThemeData(
              selectionColor: themeColor.withOpacity(0.3),
              selectionHandleColor: themeColor,
              cursorColor: themeColor,
            ),
          ),
          child: TextField(
            controller: controller,
            readOnly: readOnly,
            keyboardType: isPhone ? TextInputType.phone : TextInputType.text,
            inputFormatters: isPhone
                ? [
                    LengthLimitingTextInputFormatter(11),
                    FilteringTextInputFormatter.digitsOnly,
                  ]
                : [],
            style: const TextStyle(color: Colors.black, fontSize: 16),
            decoration: InputDecoration(
              hintText: hint,
              filled: true,
              fillColor: readOnly ? const Color.fromARGB(148, 227, 227, 227) : Colors.white,
              
              // الحالة العادية (لما الحقل يكون مفعل للتعديل)
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: readOnly
                    ? BorderSide.none
                    : BorderSide(
                        color: themeColor,
                        width: 1.2,
                      ),
              ),
              
              // حالة الـ Focus (لما اليوزر يضغط داخل الحقل للكتابة)
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(
                  color: themeColor,
                  width: 2,
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}