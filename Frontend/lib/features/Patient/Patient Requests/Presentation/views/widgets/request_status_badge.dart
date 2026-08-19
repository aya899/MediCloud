import 'package:flutter/material.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/constant.dart';

class RequestStatusBadge extends StatelessWidget {
  final String status;
  const RequestStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    switch (status.toLowerCase()) {
      case 'pending':
        color = kSecondaryColor;
        break;
      case 'approved':
        color = kPrimaryColor;
        break;
      case 'rejected':
        color = kErrorColor;
        break;
      case 'canceled':
        color = kGreyColor;
        break;
      default:
        color = kSecondaryColor;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: AppDecorations.borderRadius16,
        border: Border.all(color: color, width: 1.0),
      ),
      child: Text(
        status.toUpperCase(),
        style: Styles.textStyle12.copyWith(
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }
}
