import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:medi_cloud_app/features/Patient/tracking/data/models/tracking_data_model.dart';

/// Repository for the public ambulance tracking page.
/// No authentication required — everything is scoped by the tracking token.
class TrackingRepo {
  final _supabase = Supabase.instance.client;

  // ==========================================
  // GET INITIAL TRACKING DATA
  // ==========================================

  /// Calls `get_tracking_data` RPC with the public tracking token.
  Future<TrackingDataModel> getInitialData(String token) async {
    try {
      final response = await _supabase.rpc(
        'get_tracking_data',
        params: {'p_token': token},
      );

      debugPrint('🗃️ [TrackingRepo] Raw RPC response: $response');

      if (response is Map<String, dynamic>) {
        if (response['success'] == false) {
          throw Exception(
            response['error'] ?? 'Failed to load tracking data',
          );
        }

        // Log the ambulance sub-object keys to diagnose key mismatches
        final ambData = response['ambulance'];
        if (ambData is Map<String, dynamic>) {
          debugPrint('🗃️ [TrackingRepo] Ambulance keys: ${ambData.keys.toList()}');
          debugPrint('🗃️ [TrackingRepo] Ambulance values: $ambData');
        } else {
          debugPrint('🗃️ [TrackingRepo] ⚠️ response["ambulance"] is $ambData (not a Map!)');
        }

        return TrackingDataModel.fromJson(response);
      }

      throw Exception('Unexpected response format');
    } catch (e) {
      throw Exception('Failed to fetch tracking data: $e');
    }
  }
}
