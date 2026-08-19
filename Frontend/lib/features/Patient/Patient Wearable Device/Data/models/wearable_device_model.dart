/// Model that parses the JSON response from the `get_device_status` RPC.
class WearableDeviceModel {
  final String deviceId;
  final String deviceName;
  final String status;
  final int batteryLevel;
  final bool isCharging;
  final String manufacturer;
  final String modelNumber;
  final String firmwareVersion;

  WearableDeviceModel({
    required this.deviceId,
    required this.deviceName,
    required this.status,
    required this.batteryLevel,
    required this.isCharging,
    required this.manufacturer,
    required this.modelNumber,
    required this.firmwareVersion,
  });

  factory WearableDeviceModel.fromJson(Map<String, dynamic> json) {
    return WearableDeviceModel(
      deviceId: json['device_id'] ?? '',
      deviceName: json['device_name'] ?? '',
      status: json['status'] ?? 'inactive',
      batteryLevel: json['battery_level'] ?? 0,
      isCharging: json['is_charging'] ?? false,
      manufacturer: json['manufacturer'] ?? '',
      modelNumber: json['model_number'] ?? '',
      firmwareVersion: json['firmware_version'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'device_id': deviceId,
      'device_name': deviceName,
      'status': status,
      'battery_level': batteryLevel,
      'is_charging': isCharging,
      'manufacturer': manufacturer,
      'model_number': modelNumber,
      'firmware_version': firmwareVersion,
    };
  }
}
