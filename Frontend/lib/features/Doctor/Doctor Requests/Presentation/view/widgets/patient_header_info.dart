import 'package:flutter/material.dart';
import 'package:medi_cloud_app/Core/utils/app_images.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/constant.dart';

class PatientHeaderInfo extends StatelessWidget {
  const PatientHeaderInfo({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const CircleAvatar(
          radius: 50,
          backgroundImage: AssetImage(Assets.imagesUser), // تأكد من المسار عندك
        ),
        const SizedBox(height: 15),
        Text(
          "Abdulrhman Ghandour",
          style: Styles.textStyle22Bold.copyWith(
            color: kDarkTextColor,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          "21 years old | Male",
          style: Styles.textStyle14.copyWith(
            color: kGreyColor,
          ),
        ),
      ],
    );
  }
}
