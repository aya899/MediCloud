import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/Core/theme/theme_app.dart';

class NotificationCard extends StatelessWidget {
  final String notificationType;
  final String message;
  final bool isRead;
  final DateTime createdAt;

  const NotificationCard({
    super.key,
    required this.notificationType,
    required this.message,
    required this.isRead,
    required this.createdAt,
  });

  (IconData, Color) _getIconSettings() {
    final type = notificationType.toLowerCase();
    
    // Hospital Specific Types
    if (type == 'join_request') {
      return (Icons.group_add, kSecondaryColor);
    } else if (type == 'report_request') {
      return (Icons.assignment, kPrimaryColor);
    } else if (type == 'join_request_cancelled' || type == 'report_request_cancelled') {
      return (Icons.cancel_outlined, kErrorColor);
    }
    
    // Generic Patient/Doctor Types
    if (type.contains('approved')) {
      return (Icons.check_circle_outline, kPrimaryColor);
    } else if (type.contains('reject') || type.contains('cancel') || type.contains('left')) {
      return (Icons.cancel_outlined, kErrorColor);
    } else if (type.contains('request')) {
      return (Icons.hourglass_bottom, kSecondaryColor);
    } else {
      return (Icons.notifications_outlined, kPrimaryColor);
    }
  }

  /// Formats the timestamp into a precise date-time string.
  /// Example output: "May 6, 2026 • 10:30 AM"
  String _formatTime(DateTime dateTime) {
    return '${DateFormat('MMM d, yyyy').format(dateTime)} • ${DateFormat('h:mm a').format(dateTime)}';
  }

  @override
  Widget build(BuildContext context) {
    final iconSettings = _getIconSettings();
    final icon = iconSettings.$1;
    final color = iconSettings.$2;
    final timeStr = _formatTime(createdAt);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kWhiteColor,
        borderRadius: AppDecorations.borderRadius16,
        boxShadow: [AppDecorations.defaultShadow],
        border: Border.all(
          color: isRead ? kGreyColor.withValues(alpha: 0.1) : color.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  message,
                  style: Styles.textStyle14.copyWith(
                    color: kDarkTextColor,
                    fontWeight: isRead ? FontWeight.w400 : FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  timeStr,
                  style: Styles.textStyle12.copyWith(
                    color: kGreyColor,
                  ),
                ),
              ],
            ),
          ),
          if (!isRead) ...[
            const SizedBox(width: 8),
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
            ),
          ]
        ],
      ),
    );
  }
}
