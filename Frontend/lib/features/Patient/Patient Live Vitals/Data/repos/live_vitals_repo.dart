import 'dart:developer';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Live%20Vitals/Data/models/chart_data_model.dart';

class LiveVitalsRepo {
  final _supabase = Supabase.instance.client;

  Future<VitalsChartResponse> fetchChartData({
    required String period,
    String? date,
  }) async {
    log('LiveVitalsRepo: fetchChartData(period: $period, date: $date)');
    try {
      String? formattedDate;
      if (date != null) {
        // Strips time and timezone, sending ONLY the date part
        formattedDate = DateTime.parse(date).toIso8601String().split('T').first;
      } else {
        formattedDate = DateTime.now().toIso8601String().split('T').first;
      }

      final response = await _supabase.rpc(
        'get_readings_for_chart',
        params: {
          'p_period': period,
          'p_date': formattedDate,
        },
      );

      return VitalsChartResponse.fromJson(response as Map<String, dynamic>);
    } on PostgrestException catch (e) {
      log('LiveVitalsRepo PostgrestException: ${e.message}');
      throw Exception('Database Error: ${e.message}');
    } catch (e) {
      log('LiveVitalsRepo Error: $e');
      throw Exception(e.toString());
    }
  }
}
