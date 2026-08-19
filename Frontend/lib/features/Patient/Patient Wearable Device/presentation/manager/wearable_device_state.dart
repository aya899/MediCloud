import 'package:flutter/material.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Wearable%20Device/Data/models/wearable_device_model.dart';

// ══════════════════════════════════════════════════════════════
// Wearable Device States
// ══════════════════════════════════════════════════════════════

@immutable
abstract class WearableDeviceState {}

/// Initial state — no device interaction yet
class WearableDeviceInitial extends WearableDeviceState {}

/// Loading spinner while performing any wearable operation
class WearableDeviceLoading extends WearableDeviceState {}

/// PIN verified successfully — device is now linked
class WearableDevicePinVerified extends WearableDeviceState {
  final String message;
  WearableDevicePinVerified(this.message);
}

/// Device status fetched — device is connected & active
class WearableDeviceConnected extends WearableDeviceState {
  final WearableDeviceModel device;
  WearableDeviceConnected(this.device);
}

/// No device is linked to this patient
class WearableDeviceDisconnected extends WearableDeviceState {}

/// Device was successfully deactivated
class WearableDeviceDeactivated extends WearableDeviceState {
  final String message;
  WearableDeviceDeactivated(this.message);
}

/// Error state for any wearable operation
class WearableDeviceError extends WearableDeviceState {
  final String message;
  WearableDeviceError(this.message);
}
