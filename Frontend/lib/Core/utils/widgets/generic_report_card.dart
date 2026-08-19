import 'package:flutter/material.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/constant.dart';

/// A highly reusable report card widget designed to display various report types
/// (Daily, Weekly, Lab, Radiology, etc.) in a consistent, modern UI.
///
/// Accepts customizable parameters so it can be reused across 16+ report types.
class GenericReportCard extends StatelessWidget {
  /// The report title displayed prominently on the card.
  final String title;

  /// The date string shown below the title (e.g., "May 3, 2026").
  final String date;

  /// Callback triggered when the "Open PDF" button is pressed.
  final VoidCallback onOpenPdf;

  /// Optional leading icon. Defaults to [Icons.description_outlined].
  final IconData? icon;

  /// Optional accent color for the icon container and button.
  /// Defaults to [kPrimaryColor].
  final Color? accentColor;

  /// Optional subtitle text shown between the title and date.
  final String? subtitle;

  const GenericReportCard({
    super.key,
    required this.title,
    required this.date,
    required this.onOpenPdf,
    this.icon,
    this.accentColor,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final color = accentColor ?? kPrimaryColor;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.08),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // --- Leading Icon ---
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  icon ?? Icons.description_outlined,
                  color: color,
                  size: 26,
                ),
              ),
              const SizedBox(width: 14),

              // --- Title, Subtitle & Date ---
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Styles.textStyle16SemiBold.copyWith(
                        color: kDarkTextColor,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        style: Styles.textStyle12.copyWith(
                          color: kGreyColor,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.calendar_today_rounded,
                          size: 13,
                          color: kGreyColor.withOpacity(0.7),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          date,
                          style: Styles.textStyle12.copyWith(
                            color: kGreyColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),

              // --- Open PDF Button ---
              SizedBox(
                height: 38,
                child: ElevatedButton.icon(
                  onPressed: onOpenPdf,
                  icon: const Icon(Icons.picture_as_pdf_rounded, size: 17),
                  label: const Text('Open'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: color,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    textStyle: Styles.textStyle14Bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
