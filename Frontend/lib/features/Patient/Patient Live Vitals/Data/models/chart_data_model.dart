class ChartStats {
  final int avgHr;
  final int minHr;
  final int maxHr;

  ChartStats({
    required this.avgHr,
    required this.minHr,
    required this.maxHr,
  });

  factory ChartStats.fromJson(Map<String, dynamic> json) {
    return ChartStats(
      avgHr: (json['avg_hr'] as num?)?.toInt() ?? 0,
      minHr: (json['min_hr'] as num?)?.toInt() ?? 0,
      maxHr: (json['max_hr'] as num?)?.toInt() ?? 0,
    );
  }
}

class ChartPoint {
  final String? hourLabel;
  final String? dayName;
  final String? date;
  final double avgHr;

  ChartPoint({
    this.hourLabel,
    this.dayName,
    this.date,
    required this.avgHr,
  });

  factory ChartPoint.fromJson(Map<String, dynamic> json) {
    return ChartPoint(
      hourLabel: json['hour_label'] as String?,
      dayName: json['day_name'] as String?,
      date: json['date'] as String?,
      avgHr: (json['avg_hr'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class VitalsChartResponse {
  final List<ChartPoint> chart;
  final ChartStats stats;
  final bool hasPrevious;
  final bool hasNext;
  final String? previousDate;
  final String? nextDate;

  VitalsChartResponse({
    required this.chart,
    required this.stats,
    required this.hasPrevious,
    required this.hasNext,
    this.previousDate,
    this.nextDate,
  });

  factory VitalsChartResponse.fromJson(Map<String, dynamic> json) {
    return VitalsChartResponse(
      chart: (json['chart'] as List<dynamic>?)
              ?.map((e) => ChartPoint.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      stats: ChartStats.fromJson(json['stats'] as Map<String, dynamic>? ?? {}),
      hasPrevious: json['has_previous'] as bool? ?? false,
      hasNext: json['has_next'] as bool? ?? false,
      previousDate: json['previous_date'] as String?,
      nextDate: json['next_date'] as String?,
    );
  }
}
