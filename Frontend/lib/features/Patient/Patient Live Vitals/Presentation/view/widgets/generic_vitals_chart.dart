import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custom_button.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Live%20Vitals/Presentation/view_model/live_vitals_cubit.dart';

class GenericVitalsChart extends StatelessWidget {
  final String title;

  const GenericVitalsChart({
    super.key,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LiveVitalsCubit, LiveVitalsState>(
      builder: (context, state) {
        if (state is LiveVitalsLoading || state is LiveVitalsInitial) {
          return const SizedBox(
            height: 300,
            child: Center(child: CircularProgressIndicator()),
          );
        }

        if (state is LiveVitalsError) {
          return SizedBox(
            height: 300,
            child: Center(
              child: Text(
                'Error: ${state.message}',
                style: const TextStyle(color: Colors.red),
              ),
            ),
          );
        }

        if (state is! LiveVitalsLoaded) {
           return const SizedBox(height: 300);
        }

        final currentState = state;
        final data = currentState.data;
        final activeFilter = currentState.activeFilter;
        
        final hasData = data.chart.isNotEmpty;

        double calculatedMinY = 0;
        double calculatedMaxY = 100;
        if (hasData) {
          double highest = data.chart.map((e) => e.avgHr).reduce((a, b) => a > b ? a : b);
          double lowest = data.chart.map((e) => e.avgHr).reduce((a, b) => a < b ? a : b);
          calculatedMaxY = highest + 20;
          calculatedMinY = lowest - 20;
          if (calculatedMinY < 0) calculatedMinY = 0;
        }

        double bottomInterval = 1;
        if (activeFilter == 'D') bottomInterval = 4;
        else if (activeFilter == 'W') bottomInterval = 1;
        else if (activeFilter == 'M') bottomInterval = 7;
        else if (activeFilter == '3M') bottomInterval = 3;

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: AppDecorations.borderRadius25,
            boxShadow: [AppDecorations.defaultShadow],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- Header ---
              Text(
                title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: Color(0xff0B1124),
                ),
              ),
              const SizedBox(height: 12),

              // --- Filters ---
              Container(
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xffF4F5F7),
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.all(4),
                child: Row(
                  children: [
                    _buildFilterItem(context, 'D', activeFilter),
                    _buildDivider(),
                    _buildFilterItem(context, 'W', activeFilter),
                    _buildDivider(),
                    _buildFilterItem(context, 'M', activeFilter),
                    _buildDivider(),
                    _buildFilterItem(context, '3M', activeFilter),
                    _buildDivider(),
                    _buildFilterItem(context, 'Other', activeFilter),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // --- Date Selector ---
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, size: 20),
                    color: Colors.black,
                    onPressed: () => context.read<LiveVitalsCubit>().navigatePrevious(),
                  ),
                  Text(
                    _getDateRangeTitle(activeFilter, context.read<LiveVitalsCubit>().currentDate),
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                      color: Color(0xff0B1124),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.arrow_forward, size: 20),
                    color: _hasNext(context.read<LiveVitalsCubit>().currentDate, activeFilter) ? Colors.black : Colors.grey.shade300,
                    onPressed: _hasNext(context.read<LiveVitalsCubit>().currentDate, activeFilter)
                        ? () => context.read<LiveVitalsCubit>().navigateNext()
                        : null,
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // --- Chart Area ---
              SizedBox(
                height: 320,
                child: Stack(
                  children: [
                    if (hasData)
                      LineChart(
                        LineChartData(
                          clipData: const FlClipData.all(),
                          minY: calculatedMinY,
                          maxY: calculatedMaxY,
                          minX: 0,
                          maxX: (data.chart.length - 1).toDouble() > 0 ? (data.chart.length - 1).toDouble() : 1,
                          gridData: FlGridData(
                            show: true,
                            drawVerticalLine: false,
                            getDrawingHorizontalLine: (value) => FlLine(
                              color: Colors.grey.shade200,
                              strokeWidth: 1,
                            ),
                          ),
                          titlesData: FlTitlesData(
                            leftTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                interval: (calculatedMaxY > 0) ? (calculatedMaxY / 5).ceilToDouble() : 20,
                                reservedSize: 45,
                                getTitlesWidget: (value, meta) => Text(
                                  value.toInt().toString(),
                                  style: const TextStyle(
                                    color: Colors.grey,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                interval: bottomInterval,
                                reservedSize: 30,
                                getTitlesWidget: (value, meta) {
                                  final int index = value.toInt();
                                  if (index >= 0 && index < data.chart.length) {
                                    final point = data.chart[index];
                                    String label = '';
                                    if (activeFilter == 'D') {
                                      label = point.hourLabel ?? '';
                                    } else if (activeFilter == 'W') {
                                      label = point.dayName ?? '';
                                    } else {
                                      label = point.date ?? '';
                                    }
                                    return Padding(
                                      padding: const EdgeInsets.only(top: 8.0),
                                      child: Text(
                                        label,
                                        style: const TextStyle(
                                          color: Colors.grey,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 10,
                                        ),
                                      ),
                                    );
                                  }
                                  return const SizedBox.shrink();
                                },
                              ),
                            ),
                            rightTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            topTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                          ),
                          borderData: FlBorderData(show: false),
                          lineBarsData: [
                            LineChartBarData(
                              spots: data.chart.asMap().entries.map((entry) {
                                return FlSpot(entry.key.toDouble(), entry.value.avgHr);
                              }).toList(),
                              isCurved: true,
                              curveSmoothness: 0.3,
                              color: kPrimaryColor,
                              barWidth: 4,
                              isStrokeCapRound: true,
                              dotData: const FlDotData(show: true),
                              belowBarData: BarAreaData(
                                show: true,
                                color: kPrimaryColor.withAlpha(30),
                              ),
                            ),
                          ],
                        ),
                        duration: const Duration(milliseconds: 250),
                      ),

                    if (!hasData)
                      Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text(
                              'No data for this period',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                color: Color(0xff0B1124),
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Try selecting another time range',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Color(0xff0B1124),
                              ),
                            ),
                            const SizedBox(height: 16),
                            CustomButton(
                              text: 'Add Records',
                              width: 190,
                              backgroundColor: kPrimaryColor,
                              onPressed: () {},
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // --- Bottom Stats ---
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildStatCard(
                    'Your Average',
                    hasData ? '${data.stats.avgHr} BPM' : '-',
                  ),
                  _buildStatCard('Min', hasData ? '${data.stats.minHr} BPM' : '-'),
                  _buildStatCard('Max', hasData ? '${data.stats.maxHr} BPM' : '-'),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  bool _hasNext(DateTime currentDate, String filter) {
    final now = DateTime.now();
    if (filter == 'D') {
      return currentDate.isBefore(DateTime(now.year, now.month, now.day));
    }
    if (filter == 'W') {
      return currentDate.isBefore(now.subtract(const Duration(days: 7)));
    }
    if (filter == 'M') {
      return currentDate.year < now.year || (currentDate.year == now.year && currentDate.month < now.month);
    }
    if (filter == '3M') {
      return currentDate.year < now.year || (currentDate.year == now.year && currentDate.month < now.month - 2);
    }
    return false;
  }

  String _getDateRangeTitle(String filter, DateTime date) {
    final now = DateTime.now();
    if (filter == 'D') {
      if (date.year == now.year && date.month == now.month && date.day == now.day) {
        return 'Today, ${DateFormat('MMM d').format(date)}';
      }
      return DateFormat('EEE, MMM d').format(date);
    }
    if (filter == 'W') {
      int offset = date.weekday - 1;
      DateTime startOfWeek = date.subtract(Duration(days: offset));
      DateTime endOfWeek = startOfWeek.add(const Duration(days: 6));
      return '${DateFormat('MMM d').format(startOfWeek)} - ${DateFormat('MMM d').format(endOfWeek)}';
    }
    if (filter == 'M') {
      return DateFormat('MMMM yyyy').format(date);
    }
    if (filter == '3M') {
      DateTime start = DateTime(date.year, date.month - 2, 1);
      return '${DateFormat('MMM yyyy').format(start)} - ${DateFormat('MMM yyyy').format(date)}';
    }
    return 'Custom';
  }

  Widget _buildFilterItem(BuildContext context, String filter, String activeFilter) {
    bool isSelected = activeFilter == filter;
    return Expanded(
      child: GestureDetector(
        onTap: () => context.read<LiveVitalsCubit>().changeFilter(filter),
        child: Container(
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(6),
            boxShadow: isSelected
                ? [BoxShadow(color: Colors.black.withAlpha(10), blurRadius: 4)]
                : null,
          ),
          alignment: Alignment.center,
          margin: const EdgeInsets.symmetric(vertical: 2),
          child: Text(
            filter,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 13,
              color: isSelected ? const Color(0xff0B1124) : Colors.grey.shade600,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDivider() => Container(width: 1, height: 20, color: Colors.grey.shade300);

  Widget _buildStatCard(String title, String value) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xffF4F5F7),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Color(0xff0B1124),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w900,
                color: Color(0xff0B1124),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
