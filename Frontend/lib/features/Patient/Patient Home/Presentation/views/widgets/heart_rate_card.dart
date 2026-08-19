import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:medi_cloud_app/Core/theme/theme_app.dart';
import 'package:medi_cloud_app/Core/utils/app_router.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Data/models/patient_home_model.dart';

class HeartRateCard extends StatelessWidget {
  final LatestReading? reading;

  const HeartRateCard({super.key, this.reading});

  @override
  Widget build(BuildContext context) {
    debugPrint('💓 [HeartRateCard] build() — HR=${reading?.heartRate}, SpO2=${reading?.bloodOxygen}');
    
    // Determine display values
    final hasReading = reading != null && reading!.heartRate != null;
    final heartRate = hasReading ? '${reading!.heartRate!.toInt()}' : 'No data';
    final rawStatus = (reading?.readingStatus ?? '').toLowerCase();

    String finalStatus = rawStatus;
    if (rawStatus == 'acknowledged' && hasReading) {
      final hr = reading!.heartRate!.toInt();
      if (hr > 120 || hr < 50) {
        finalStatus = 'critical';
      } else if (hr > 100 || hr < 60) {
        finalStatus = 'warning';
      } else {
        finalStatus = 'normal';
      }
    } else if (rawStatus.isEmpty && hasReading) {
      finalStatus = 'n/a';
    }

    final lastUpdate = _formatLastUpdate();
    final isAck =
        hasReading &&
        (reading!.isAcknowledged == true || rawStatus == 'acknowledged');

    List<Color> cardGradient;

    if (!hasReading) {
      cardGradient = [kPrimaryColor, kShadePrimaryColor];
    } else if (finalStatus == 'critical') {
      cardGradient = [kErrorColor, kErrorColor.withValues(alpha: 0.7)];
    } else if (finalStatus == 'warning') {
      cardGradient = [Colors.orange.shade700, Colors.orange.shade400];
    } else if (finalStatus == 'normal') {
      cardGradient = [Colors.green.shade600, Colors.green.shade400];
    } else {
      cardGradient = [kPrimaryColor, kShadePrimaryColor];
    }

    return Container(
      width: double.infinity,
      height: 180,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: cardGradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: AppDecorations.borderRadius25,
      ),
      child: Stack(
        children: [
          // Background decorative icon
          if (hasReading)
            Positioned(
              top: 24,
              right: 24,
              bottom: 20,
              child: Icon(Icons.show_chart, size: 140, color: kWhiteOpacity20),
            ),
          Padding(
            padding: const EdgeInsets.all(22.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // --- Top Section: Last Update & Arrow ---
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Last update',
                          style: Styles.textStyle12.copyWith(
                            color: kWhiteColor.withValues(alpha: 0.7),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          lastUpdate,
                          style: Styles.textStyle14Bold.copyWith(
                            color: kWhiteColor,
                          ),
                        ),
                      ],
                    ),
                    // Navigation Arrow and Acknowledgment
                    Row(
                      children: [
                        if (isAck)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            margin: const EdgeInsets.only(right: 12),
                            decoration: BoxDecoration(
                              color: Colors.greenAccent.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: Colors.greenAccent.withOpacity(0.5),
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.check_circle,
                                  color: Colors.greenAccent,
                                  size: 14,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Seen by Doctor',
                                  style: Styles.textStyle12.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        GestureDetector(
                          onTap: () {
                            GoRouter.of(
                              context,
                            ).push(AppRouter.kLiveVitalsView);
                          },
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: const BoxDecoration(
                              color: kWhiteOpacity20,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.arrow_forward_ios,
                              color: Colors.white,
                              size: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                const Spacer(flex: 3),

                // --- Bottom Section: Heart Rate Value & Status ---
                Text(
                  'Heart Rate',
                  style: Styles.textStyle16.copyWith(
                    color: kWhiteColor.withValues(alpha: 0.7),
                  ),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      heartRate,
                      style:
                          hasReading
                              ? Styles.textStyle45Bold.copyWith(
                                color: kWhiteColor,
                                height: 0.9,
                              )
                              : Styles.textStyle24Bold.copyWith(
                                color: kWhiteColor,
                              ),
                    ),
                    if (hasReading) ...[
                      const SizedBox(width: 8),
                      Text(
                        'bpm',
                        style: Styles.textStyle20.copyWith(color: kWhiteColor),
                      ),
                      const Spacer(),
                      Text(
                        finalStatus.toUpperCase(),
                        style: Styles.textStyle18.copyWith(
                          color: kWhiteColor,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Compute a human-readable "time ago" string from the reading timestamp
  String _formatLastUpdate() {
    if (reading?.recordedAt == null) return 'No readings yet';

    final now = DateTime.now();
    final diff = now.difference(reading!.recordedAt!);

    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
    if (diff.inHours < 24) return '${diff.inHours} hours ago';
    if (diff.inDays < 7) return '${diff.inDays} days ago';
    return '${reading!.recordedAt!.day}/${reading!.recordedAt!.month}/${reading!.recordedAt!.year}';
  }
}
