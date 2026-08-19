import 'package:flutter/material.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/constant.dart';

/// A premium card widget representing a single report category.
///
/// Displays an icon, the category title, report count badge, and a subtle
/// arrow indicator. Designed for use in a grid layout.
class ReportCategoryCard extends StatelessWidget {
  /// The human-readable category name (e.g. "Patient Progress").
  final String title;

  /// Number of reports available in this category.
  final int reportCount;

  /// Called when the card is tapped — typically navigates to history screen.
  final VoidCallback onTap;

  /// The raw `report_type` key used for icon resolution.
  final String reportType;

  const ReportCategoryCard({
    super.key,
    required this.title,
    required this.reportCount,
    required this.onTap,
    required this.reportType,
  });

  @override
  Widget build(BuildContext context) {
    final iconData = _iconForType(reportType);
    final color = _colorForType(reportType);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [AppDecorations.defaultShadow],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Icon Container + Count Badge ──
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Color.lerp(color, Colors.white, 0.85),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(iconData, color: color, size: 24),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Color.lerp(color, Colors.white, 0.88),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '$reportCount',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ),
              ],
            ),
            const Spacer(),
            // ── Title ──
            Text(
              title,
              style: Styles.textStyle14Bold.copyWith(
                color: kDarkTextColor,
                height: 1.3,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 6),
            // ── Subtitle row with arrow ──
            Row(
              children: [
                Text(
                  '$reportCount report${reportCount != 1 ? 's' : ''}',
                  style: Styles.textStyle12.copyWith(color: kGreyColor),
                ),
                const Spacer(),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 12,
                  color: color,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ── Icon Mapping ────────────────────────────────────────────

  static IconData _iconForType(String type) {
    switch (type) {
      case 'daily_vitals_summary':
        return Icons.monitor_heart_rounded;
      case 'emergency_alert_report':
        return Icons.warning_amber_rounded;
      case 'chatbot_session_summary':
        return Icons.chat_bubble_outline_rounded;
      case 'lab_result_notification':
        return Icons.science_outlined;
      case 'insurance_claim_status_report':
        return Icons.receipt_long_rounded;
      case 'care_plan_acknowledgement_report':
        return Icons.assignment_turned_in_rounded;
      case 'doctor_emergency_case_log':
        return Icons.medical_services_rounded;
      case 'hospital_daily_operations_report':
        return Icons.analytics_outlined;
      case 'hospital_emergency_log':
        return Icons.local_hospital_rounded;
      default:
        return Icons.description_outlined;
    }
  }

  // ── Color Mapping ───────────────────────────────────────────

  static Color _colorForType(String type) {
    switch (type) {
      case 'daily_vitals_summary':
        return const Color(0xFF43A047);
      case 'emergency_alert_report':
        return const Color(0xFFE53935);
      case 'chatbot_session_summary':
        return const Color(0xFF1E88E5);
      case 'lab_result_notification':
        return const Color(0xFF7B1FA2);
      case 'insurance_claim_status_report':
        return const Color(0xFF00897B);
      case 'care_plan_acknowledgement_report':
        return const Color(0xFFF57C00);
      case 'doctor_emergency_case_log':
        return const Color(0xFFD81B60);
      case 'hospital_daily_operations_report':
        return const Color(0xFF5C6BC0);
      case 'hospital_emergency_log':
        return const Color(0xFFC62828);
      default:
        return kPrimaryColor;
    }
  }
}
