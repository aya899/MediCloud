import 'package:flutter/material.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/constant.dart';

Widget customeSaveButton({
  Color? color,
  double width = 220,
  String text = "Save Changes", // 👈 ضفنا النص كبراميتر
  VoidCallback? onPressed,      // 👈 ضفنا الـ callback للضغط
}) {
  return SizedBox(
    width: width,
    height: 45,
    child: ElevatedButton(
      onPressed: onPressed ?? () {}, // 👈 ربطناه هنا
      style: ElevatedButton.styleFrom(
        backgroundColor: color ?? kPrimaryColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 0,
      ),
      child: Text(
        text, // 👈 استخدمنا المتغير هنا
        style: Styles.textStyle18Medium.copyWith(color: Colors.white),
      ),
    ),
  );
}