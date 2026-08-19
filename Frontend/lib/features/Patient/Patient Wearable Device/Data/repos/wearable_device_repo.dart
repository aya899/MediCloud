import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Wearable%20Device/Data/models/wearable_device_model.dart';

/// Repository for all wearable-device–related Supabase RPCs.
class WearableDeviceRepo {
  final _supabase = Supabase.instance.client;

  // ==========================================
  // 1. VERIFY WEARABLE PIN
  // ==========================================

  /// Calls `verify_wearable_pin` RPC to authenticate & link a wearable device.
  /// Returns the full response map on success.
  Future<Map<String, dynamic>> verifyPin(String pin) async {
    try {
      final response = await _supabase.rpc(
        'verify_wearable_pin',
        params: {'p_pin': pin},
      );

      if (response is Map<String, dynamic>) {
        if (response['success'] == true) {
          return response;
        } else {
          throw Exception(response['error'] ?? 'Invalid PIN');
        }
      }

      throw Exception('Unexpected response format');
    } catch (e) {
      throw Exception('PIN verification failed: $e');
    }
  }

  // ==========================================
  // 2. GET DEVICE STATUS
  // ==========================================

  /// Calls `get_device_status` RPC and returns a parsed [WearableDeviceModel].
  Future<WearableDeviceModel> getDeviceStatus() async {
    try {
      final response = await _supabase.rpc('get_device_status');

      if (response is Map<String, dynamic>) {
        if (response['success'] == false) {
          throw Exception(response['error'] ?? 'Failed to get device status');
        }
        return WearableDeviceModel.fromJson(response);
      }

      throw Exception('Unexpected response format');
    } catch (e) {
      throw Exception('Failed to fetch device status: $e');
    }
  }

  // ==========================================
  // 3. DEACTIVATE WEARABLE DEVICE
  // ==========================================

  /// Calls `deactivate_wearable_device` RPC to unlink / deactivate a device.
  Future<Map<String, dynamic>> deactivateDevice(String deviceId) async {
    try {
      final response = await _supabase.rpc(
        'deactivate_wearable_device',
        params: {'p_device_id': deviceId},
      );

      if (response is Map<String, dynamic>) {
        if (response['success'] == true) {
          return response;
        } else {
          throw Exception(response['error'] ?? 'Failed to deactivate device');
        }
      }

      throw Exception('Unexpected response format');
    } catch (e) {
      throw Exception('Device deactivation failed: $e');
    }
  }
}
