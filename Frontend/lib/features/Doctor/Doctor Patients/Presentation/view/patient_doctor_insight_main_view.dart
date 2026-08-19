import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medi_cloud_app/Core/utils/app_router.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custome_inner_app_bar.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Patients/Data/data_model/heart_insight_model.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Patients/Data/data_model/symptom_summary_model.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Patients/Data/data_model/session_history_model.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custom_standard_tab_bar.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Patients/Presentation/view_model/heart_insights_cubit.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Patients/Presentation/view_model/symptoms_cubit.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Patients/Presentation/view_model/session_history_cubit.dart';

class PatientDoctorInsightMainView extends StatelessWidget {
  final String patientId;
  const PatientDoctorInsightMainView({super.key, required this.patientId});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: kBackgroundColor,
        appBar: CustomInnerAppBar(
          title: 'Patient Insights',
          bottom: const CustomStandardTabBar(
            tabs: [
              'Heart Insights',
              'Symptoms',
              'Sessions',
            ],
            margin: EdgeInsets.fromLTRB(20, 0, 20, 12),
          ),
        ),
        body: TabBarView(
          children: [
            _HeartInsightsTab(patientId: patientId),
            _SymptomsTab(patientId: patientId),
            _SessionHistoryTab(patientId: patientId),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
//  TAB 1: Heart Insights
// ═══════════════════════════════════════════════════════════════════

class _HeartInsightsTab extends StatelessWidget {
  final String patientId;
  const _HeartInsightsTab({required this.patientId});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HeartInsightsCubit, HeartInsightsState>(
      builder: (context, state) {
        if (state is HeartInsightsLoading) {
          return const Center(
            child: CircularProgressIndicator(color: kSecondaryColor),
          );
        }

        if (state is HeartInsightsFailure) {
          return _buildErrorWidget(context, state.errMessage,
              isAccessExpired: state.isAccessExpired);
        }

        if (state is HeartInsightsSuccess) {
          return _buildHeartContent(context, state);
        }

        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildHeartContent(BuildContext context, HeartInsightsSuccess state) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Range selector
          _RangeSelector(
            currentRange: state.currentRange,
            onChanged: (range) =>
                context.read<HeartInsightsCubit>().changeRange(range),
          ),
          const SizedBox(height: 20),

          if (state.insights.isEmpty)
            _buildEmptyState('No heart insights available for this range')
          else ...[
            // Chart
            _HeartRateChart(insights: state.insights),
            const SizedBox(height: 24),

            // Summary stats cards
            _buildSummaryCards(state.insights),
          ],
        ],
      ),
    );
  }

  Widget _buildSummaryCards(List<HeartInsightModel> insights) {
    // Calculate averages across all data points
    final avgHr = insights.map((e) => e.avgHr).reduce((a, b) => a + b) /
        insights.length;
    final avgSpo2 = insights.map((e) => e.avgSpo2).reduce((a, b) => a + b) /
        insights.length;
    final minHr = insights.map((e) => e.minHr).reduce((a, b) => a < b ? a : b);
    final maxHr = insights.map((e) => e.maxHr).reduce((a, b) => a > b ? a : b);

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _StatCard(
                label: 'Avg Heart Rate',
                value: '${avgHr.toStringAsFixed(0)} BPM',
                icon: Icons.favorite_rounded,
                color: kErrorColor,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                label: 'Avg SpO₂',
                value: '${avgSpo2.toStringAsFixed(1)}%',
                icon: Icons.bloodtype_rounded,
                color: kSecondaryColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                label: 'Min Heart Rate',
                value: '${minHr.toStringAsFixed(0)} BPM',
                icon: Icons.arrow_downward_rounded,
                color: kPrimaryColor,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                label: 'Max Heart Rate',
                value: '${maxHr.toStringAsFixed(0)} BPM',
                icon: Icons.arrow_upward_rounded,
                color: Colors.orange,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildErrorWidget(BuildContext context, String message,
      {bool isAccessExpired = false}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isAccessExpired ? Icons.lock_outline : Icons.error_outline,
              size: 56,
              color: isAccessExpired ? kSecondaryColor : kErrorColor,
            ),
            const SizedBox(height: 16),
            Text(
              isAccessExpired
                  ? 'Access Expired'
                  : 'Failed to load heart insights',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: isAccessExpired ? kSecondaryColor : Colors.red,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isAccessExpired
                  ? 'Your PIN session has expired. Please request the patient PIN again.'
                  : message,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 20),
            if (isAccessExpired)
              ElevatedButton.icon(
                onPressed: () => context.go(AppRouter.kPatientDoctorProfileView),
                icon: const Icon(Icons.vpn_key_rounded, size: 18),
                label: const Text('Request PIN Again'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: kSecondaryColor,
                  foregroundColor: kWhiteColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: AppDecorations.borderRadius25,
                  ),
                ),
              )
            else
              TextButton(
                onPressed: () =>
                    context.read<HeartInsightsCubit>().fetchInsights(),
                child: const Text('Retry'),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 60),
        child: Column(
          children: [
            Icon(Icons.monitor_heart_outlined,
                size: 56, color: Colors.grey.shade300),
            const SizedBox(height: 12),
            Text(
              message,
              style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Range Selector ──

class _RangeSelector extends StatelessWidget {
  final String currentRange;
  final ValueChanged<String> onChanged;

  const _RangeSelector({required this.currentRange, required this.onChanged});

  static const _ranges = ['D', 'W', 'M', '3M'];

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: _ranges.length,
      initialIndex: _ranges.indexOf(currentRange),
      child: CustomStandardTabBar(
        isCompact: true,
        tabs: _ranges,
        onTap: (index) => onChanged(_ranges[index]),
      ),
    );
  }
}

// ── Heart Rate Chart using fl_chart ──

class _HeartRateChart extends StatelessWidget {
  final List<HeartInsightModel> insights;
  const _HeartRateChart({required this.insights});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kWhiteColor,
        borderRadius: AppDecorations.borderRadius20,
        boxShadow: const [AppDecorations.defaultShadow],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: kErrorColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              const Text(
                'Heart Rate (BPM)',
                style: Styles.textStyle12,
              ),
              const SizedBox(width: 16),
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: kSecondaryColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              const Text(
                'SpO₂ (%)',
                style: Styles.textStyle12,
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 200,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: 20,
                  getDrawingHorizontalLine: (value) => FlLine(
                    color: Colors.grey.shade200,
                    strokeWidth: 1,
                  ),
                ),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 36,
                      interval: 20,
                      getTitlesWidget: (value, meta) => Text(
                        value.toInt().toString(),
                        style: Styles.textStyle12.copyWith(
                          color: kGreyColor.withOpacity(0.5),
                        ),
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: _getBottomInterval(),
                      getTitlesWidget: (value, meta) {
                        final idx = value.toInt();
                        if (idx < 0 || idx >= insights.length) {
                          return const SizedBox.shrink();
                        }
                        final period = insights[idx].period;
                        return Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            _formatPeriod(period),
                            style: Styles.textStyle10Bold.copyWith(
                              color: kGreyColor.withOpacity(0.5),
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  // Heart Rate line
                  LineChartBarData(
                    spots: insights.asMap().entries.map((entry) {
                      return FlSpot(entry.key.toDouble(), entry.value.avgHr);
                    }).toList(),
                    isCurved: true,
                    color: kErrorColor,
                    barWidth: 3,
                    dotData: FlDotData(
                      show: insights.length <= 10,
                      getDotPainter: (spot, percent, barData, index) =>
                          FlDotCirclePainter(
                        radius: 3,
                        color: kWhiteColor,
                        strokeWidth: 2,
                        strokeColor: kErrorColor,
                      ),
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      color: kErrorColor.withOpacity(0.1),
                    ),
                  ),
                  // SpO2 line
                  LineChartBarData(
                    spots: insights.asMap().entries.map((entry) {
                      return FlSpot(entry.key.toDouble(), entry.value.avgSpo2);
                    }).toList(),
                    isCurved: true,
                    color: kSecondaryColor,
                    barWidth: 3,
                    dotData: FlDotData(
                      show: insights.length <= 10,
                      getDotPainter: (spot, percent, barData, index) =>
                          FlDotCirclePainter(
                        radius: 3,
                        color: kWhiteColor,
                        strokeWidth: 2,
                        strokeColor: kSecondaryColor,
                      ),
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      color: kSecondaryColor.withOpacity(0.1),
                    ),
                  ),
                ],
                minY: 40,
                maxY: 160, // Increased to avoid clipping top labels/dots
                clipData: const FlClipData.all(), // Fix visual breaking issue
              ),
            ),
          ),
        ],
      ),
    );
  }

  double _getBottomInterval() {
    if (insights.length <= 7) return 1;
    if (insights.length <= 14) return 2;
    return (insights.length / 6).ceilToDouble();
  }

  String _formatPeriod(String period) {
    // Just show time or date portion
    if (period.contains('T')) {
      final parts = period.split('T');
      return parts.last.substring(0, 5); // HH:mm
    }
    if (period.length >= 10) {
      return period.substring(5, 10); // MM-DD
    }
    return period;
  }
}

// ── Stat Card ──

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: kWhiteColor,
        borderRadius: AppDecorations.borderRadius16,
        boxShadow: const [AppDecorations.defaultShadow],
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: AppDecorations.borderRadius10,
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Styles.textStyle12.copyWith(
                    color: kGreyColor,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: Styles.textStyle16Bold.copyWith(
                    color: kDarkTextColor,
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

// ═══════════════════════════════════════════════════════════════════
//  TAB 2: Symptoms
// ═══════════════════════════════════════════════════════════════════

class _SymptomsTab extends StatelessWidget {
  final String patientId;
  const _SymptomsTab({required this.patientId});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SymptomsCubit, SymptomsState>(
      builder: (context, state) {
        if (state is SymptomsLoading) {
          return const Center(
            child: CircularProgressIndicator(color: kSecondaryColor),
          );
        }

        if (state is SymptomsFailure) {
          return _buildAccessError(context, state.errMessage,
              isAccessExpired: state.isAccessExpired,
              onRetry: () => context.read<SymptomsCubit>().fetchSymptoms());
        }

        if (state is SymptomsSuccess) {
          if (state.symptoms.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.health_and_safety_outlined,
                      size: 56, color: Colors.grey.shade300),
                  const SizedBox(height: 12),
                  Text(
                    'No symptoms reported',
                    style: TextStyle(
                        fontSize: 14, color: Colors.grey.shade500),
                  ),
                ],
              ),
            );
          }
          return _buildSymptomsList(state.symptoms);
        }

        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildSymptomsList(List<SymptomSummaryModel> symptoms) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Recent Symptoms Summary',
            style: Styles.textStyle18Bold.copyWith(
              color: kDarkTextColor,
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.builder(
              itemCount: symptoms.length,
              itemBuilder: (context, index) {
                final symptom = symptoms[index];
                return _SymptomCard(symptom: symptom);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _SymptomCard extends StatelessWidget {
  final SymptomSummaryModel symptom;
  const _SymptomCard({required this.symptom});

  Color get _severityColor {
    switch (symptom.normalizedSeverity) {
      case 'high':
      case 'critical':
        return kErrorColor;
      case 'moderate':
      case 'medium':
        return Colors.orange;
      case 'low':
      case 'mild':
        return kPrimaryColor;
      default:
        return const Color(0xff9E9E9E);
    }
  }

  IconData get _severityIcon {
    switch (symptom.normalizedSeverity) {
      case 'high':
      case 'critical':
        return Icons.warning_rounded;
      case 'moderate':
      case 'medium':
        return Icons.warning_amber_rounded;
      default:
        return Icons.info_outline_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateStr = symptom.reportedAt.contains('T')
        ? symptom.reportedAt.split('T').first
        : symptom.reportedAt;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: kWhiteColor,
        borderRadius: AppDecorations.borderRadius16,
        boxShadow: const [AppDecorations.defaultShadow],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: _severityColor.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(_severityIcon, color: _severityColor, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  symptom.symptomReport,
                  style: Styles.textStyle14.copyWith(
                    fontWeight: FontWeight.w600,
                    color: kDarkTextColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  dateStr,
                  style: Styles.textStyle12.copyWith(
                    color: kGreyColor,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: _severityColor.withOpacity(0.1),
              borderRadius: AppDecorations.borderRadius20,
            ),
            child: Text(
              symptom.severityLevel.toUpperCase(),
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: _severityColor,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
//  TAB 3: Session History
// ═══════════════════════════════════════════════════════════════════

class _SessionHistoryTab extends StatelessWidget {
  final String patientId;
  const _SessionHistoryTab({required this.patientId});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SessionHistoryCubit, SessionHistoryState>(
      builder: (context, state) {
        if (state is SessionHistoryLoading) {
          return const Center(
            child: CircularProgressIndicator(color: kSecondaryColor),
          );
        }

        if (state is SessionHistoryFailure) {
          return _buildAccessError(context, state.errMessage,
              isAccessExpired: state.isAccessExpired,
              onRetry: () =>
                  context.read<SessionHistoryCubit>().fetchSessions());
        }

        if (state is SessionHistorySuccess) {
          if (state.sessions.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.history_rounded,
                      size: 56, color: Colors.grey.shade300),
                  const SizedBox(height: 12),
                  Text(
                    'No session history available',
                    style: TextStyle(
                        fontSize: 14, color: Colors.grey.shade500),
                  ),
                ],
              ),
            );
          }

          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${state.total} Session${state.total == 1 ? '' : 's'}',
                  style: Styles.textStyle18Bold.copyWith(
                    color: kDarkTextColor,
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: ListView.builder(
                    itemCount:
                        state.sessions.length + (state.hasMore ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == state.sessions.length) {
                        // Load more trigger
                        context.read<SessionHistoryCubit>().loadMore();
                        return const Padding(
                          padding: EdgeInsets.all(16),
                          child: Center(
                            child: SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: kSecondaryColor,
                              ),
                            ),
                          ),
                        );
                      }
                      return _SessionCard(session: state.sessions[index]);
                    },
                  ),
                ),
              ],
            ),
          );
        }

        return const SizedBox.shrink();
      },
    );
  }
}

class _SessionCard extends StatelessWidget {
  final SessionHistoryModel session;
  const _SessionCard({required this.session});

  Color get _severityColor {
    switch (session.normalizedSeverity) {
      case 'critical':
      case 'high':
        return const Color(0xffE53935);
      case 'moderate':
      case 'medium':
        return const Color(0xffFFA726);
      case 'low':
      case 'normal':
        return const Color(0xff43A047);
      default:
        return const Color(0xff9E9E9E);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateStr = session.startedAt.contains('T')
        ? session.startedAt.split('T').first
        : session.startedAt;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kWhiteColor,
        borderRadius: AppDecorations.borderRadius20,
        boxShadow: const [AppDecorations.defaultShadow],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: _severityColor.withOpacity(0.1),
                  borderRadius: AppDecorations.borderRadius20,
                ),
                child: Text(
                  session.severity.toUpperCase(),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: _severityColor,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xffF0F3FA),
                  borderRadius: AppDecorations.borderRadius20,
                ),
                child: Text(
                  session.status.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: kSecondaryColor,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                dateStr,
                style: Styles.textStyle12.copyWith(color: kGreyColor),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Trigger source
          Row(
            children: [
              Icon(Icons.play_circle_outline_rounded,
                  size: 16, color: Colors.grey.shade500),
              const SizedBox(width: 6),
              Text(
                'Source: ${session.triggerSource}',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Vitals row
          Row(
            children: [
              _VitalChip(
                icon: Icons.favorite_rounded,
                iconColor: const Color(0xffE53935),
                value: '${session.heartRate.toStringAsFixed(0)} BPM',
              ),
              const SizedBox(width: 12),
              _VitalChip(
                icon: Icons.bloodtype_rounded,
                iconColor: const Color(0xff1E88E5),
                value: '${session.bloodOxygen.toStringAsFixed(1)}%',
              ),
            ],
          ),

          if (session.summary != null && session.summary!.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              session.summary!,
              style: Styles.textStyle12.copyWith(color: kGreyColor),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }
}

class _VitalChip extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String value;

  const _VitalChip({
    required this.icon,
    required this.iconColor,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: kBackgroundColor,
        borderRadius: AppDecorations.borderRadius10,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: iconColor),
          const SizedBox(width: 6),
          Text(
            value,
            style: Styles.textStyle12.copyWith(
              fontWeight: FontWeight.w600,
              color: kDarkTextColor,
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
//  SHARED: Access Expired Error Widget
// ═══════════════════════════════════════════════════════════════════

Widget _buildAccessError(
  BuildContext context,
  String message, {
  bool isAccessExpired = false,
  VoidCallback? onRetry,
}) {
  return Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isAccessExpired ? Icons.lock_outline : Icons.error_outline,
            size: 56,
            color: isAccessExpired ? kSecondaryColor : Colors.red.shade300,
          ),
          const SizedBox(height: 16),
          Text(
            isAccessExpired ? 'Access Expired' : 'Something went wrong',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: isAccessExpired ? kSecondaryColor : Colors.red,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            isAccessExpired
                ? 'Your session has expired. Please go back and verify the PIN again.'
                : message,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 20),
          if (isAccessExpired)
            ElevatedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back_rounded, size: 18),
              label: const Text('Go Back'),
              style: ElevatedButton.styleFrom(
                backgroundColor: kSecondaryColor,
                foregroundColor: kWhiteColor,
                shape: RoundedRectangleBorder(
                  borderRadius: AppDecorations.borderRadius25,
                ),
              ),
            )
          else if (onRetry != null)
            TextButton(
              onPressed: onRetry,
              child: const Text('Retry'),
            ),
        ],
      ),
    ),
  );
}
