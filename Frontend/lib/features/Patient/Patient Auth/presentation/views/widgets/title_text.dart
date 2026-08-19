
import 'package:flutter/material.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/constant.dart';
class TitleText extends StatelessWidget {
  final String text;
  final Color? color;
  const TitleText({super.key, required this.text, this.color});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Styles.textStyle24Bold.copyWith(
        color: color ?? kPrimaryColor,
        fontSize: 28,
      ),
    );
  }
}