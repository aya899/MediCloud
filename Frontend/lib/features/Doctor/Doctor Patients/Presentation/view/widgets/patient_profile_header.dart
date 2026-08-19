import 'package:flutter/material.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/constant.dart';

class PatientProfileHeader extends StatelessWidget {
  final String name;
  final String patientId;
  final String imagePath;

  const PatientProfileHeader({
    super.key,
    required this.name,
    required this.patientId,
    required this.imagePath,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kWhiteColor,
        borderRadius: AppDecorations.borderRadius20,
        boxShadow: const [AppDecorations.defaultShadow],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: kSecondaryColor.withOpacity(0.15),
            backgroundImage:
                imagePath.isNotEmpty ? AssetImage(imagePath) : null,
            child: imagePath.isEmpty
                ? Text(
                    name.isNotEmpty ? name[0].toUpperCase() : '?',
                    style: Styles.textStyle22Bold.copyWith(
                      color: kSecondaryColor,
                    ),
                  )
                : null,
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Patient Name: $name',
                  style: Styles.textStyle14Bold.copyWith(
                    color: kDarkTextColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Patient id: $patientId',
                  style: Styles.textStyle12.copyWith(
                    color: kSecondaryColor.withOpacity(0.5),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
