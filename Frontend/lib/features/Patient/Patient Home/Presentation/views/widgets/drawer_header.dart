import 'package:flutter/material.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/constant.dart';

Widget drawerHeader({required String name, String? photoUrl}) {
  return Container(
    width: double.infinity,
    padding: const EdgeInsets.only(top: 60, left: 20, bottom: 20),
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: Color(0xffE0E0E0), width: 0.5)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 35,
          backgroundColor: kPrimaryColor.withOpacity(0.1),
          child: (photoUrl != null && photoUrl.isNotEmpty)
              ? ClipOval(
                  child: Image.network(
                    photoUrl,
                    width: 70,
                    height: 70,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(Icons.person, size: 35, color: kPrimaryColor);
                    },
                  ),
                )
              : const Icon(Icons.person, size: 35, color: kPrimaryColor),
        ),
        const SizedBox(height: 15),
        Text(
          name,
          style: Styles.textStyle18Bold.copyWith(color: kShadePrimaryColor),
        ),
      ],
    ),
  );
}
