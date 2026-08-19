import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Wearable%20Device/Data/repos/wearable_device_repo.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Wearable%20Device/presentation/manager/wearable_device_state.dart';

/// Cubit that drives all wearable-device interactions:
///   • Verify PIN  →  link device
///   • Get status  →  show connected device info
///   • Deactivate  →  unlink device
class WearableDeviceCubit extends Cubit<WearableDeviceState> {
  final WearableDeviceRepo _repo;

  WearableDeviceCubit(this._repo) : super(WearableDeviceInitial());

  // ==========================================
  // 1. VERIFY PIN
  // ==========================================

  /// Accepts a 6-digit PIN, verifies it against the backend,
  /// then auto-fetches device status on success.
  Future<void> verifyPin(String pin) async {
    if (isClosed) return;
    emit(WearableDeviceLoading());
    try {
      final response = await _repo.verifyPin(pin);
      if (isClosed) return;
      final message = response['message'] ?? 'Device linked successfully!';
      emit(WearableDevicePinVerified(message));

      // After successful verification, immediately fetch the device status
      await getDeviceStatus();
    } catch (e) {
      if (isClosed) return;
      emit(WearableDeviceError(_cleanError(e.toString())));
    }
  }

  // ==========================================
  // 2. GET DEVICE STATUS
  // ==========================================

  /// Fetches the current device status.
  /// Emits [WearableDeviceConnected] if a device exists,
  /// or [WearableDeviceDisconnected] if no device is found.
  Future<void> getDeviceStatus() async {
    if (isClosed) return;
    emit(WearableDeviceLoading());
    try {
      final device = await _repo.getDeviceStatus();
      if (isClosed) return;

      // If the device exists and is active, show connected state
      if (device.status == 'online') {
        emit(WearableDeviceConnected(device));
      } else {
        emit(WearableDeviceDisconnected());
      }
    } catch (e) {
      if (isClosed) return;
      // If no device is found, treat it as disconnected (not an error)
      final errorMsg = e.toString().toLowerCase();
      if (errorMsg.contains('no device') ||
          errorMsg.contains('not found') ||
          errorMsg.contains('no active device')) {
        emit(WearableDeviceDisconnected());
      } else {
        emit(WearableDeviceError(_cleanError(e.toString())));
      }
    }
  }

  // ==========================================
  // 3. DEACTIVATE DEVICE
  // ==========================================

  /// Deactivates (unlinks) the wearable device from this patient.
  Future<void> deactivateDevice(String deviceId) async {
    if (isClosed) return;
    emit(WearableDeviceLoading());
    try {
      final response = await _repo.deactivateDevice(deviceId);
      if (isClosed) return;
      final message = response['message'] ?? 'Device deactivated successfully';
      emit(WearableDeviceDeactivated(message));

      // After deactivation, go back to disconnected state
      if (isClosed) return;
      emit(WearableDeviceDisconnected());
    } catch (e) {
      if (isClosed) return;
      emit(WearableDeviceError(_cleanError(e.toString())));
    }
  }

  // ==========================================
  // HELPERS
  // ==========================================

  String _cleanError(String error) {
    return error
        .replaceAll('Exception: ', '')
        .replaceAll('Exception:', '')
        .trim();
  }

  /// Resets the cubit to its initial state (e.g., when user cancels).
  void reset() {
    if (isClosed) return;
    debugPrint('🔄 WearableDeviceCubit: Resetting to initial state');
    emit(WearableDeviceInitial());
  }
}
