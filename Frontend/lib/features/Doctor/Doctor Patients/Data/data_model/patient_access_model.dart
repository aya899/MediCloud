/// Result of `check_patient_access` RPC.
class PatientAccessResult {
  final bool hasAccess;
  final bool isAssignedDoctor;
  final String? grantedAt;
  final String? expiresAt;
  final String? message;
  final String? error;

  PatientAccessResult({
    required this.hasAccess,
    required this.isAssignedDoctor,
    this.grantedAt,
    this.expiresAt,
    this.message,
    this.error,
  });

  factory PatientAccessResult.fromJson(Map<String, dynamic> json) {
    return PatientAccessResult(
      hasAccess: json['hasAccess'] as bool? ?? false,
      isAssignedDoctor: json['isAssignedDoctor'] as bool? ?? false,
      grantedAt: json['grantedAt']?.toString(),
      expiresAt: json['expiresAt']?.toString(),
      message: json['message']?.toString(),
      error: json['error']?.toString(),
    );
  }
}

/// Result of `verify_patient_pin` RPC.
class PinVerifyResult {
  final bool success;
  final String? message;
  final String? error;
  final bool locked;
  final int remainingAttempts;
  final String? expiresAt;

  PinVerifyResult({
    required this.success,
    this.message,
    this.error,
    required this.locked,
    required this.remainingAttempts,
    this.expiresAt,
  });

  factory PinVerifyResult.fromJson(Map<String, dynamic> json) {
    return PinVerifyResult(
      success: json['success'] as bool? ?? false,
      message: json['message']?.toString(),
      error: json['error']?.toString(),
      locked: json['locked'] as bool? ?? false,
      remainingAttempts: (json['remainingAttempts'] is int)
          ? json['remainingAttempts'] as int
          : int.tryParse(json['remainingAttempts']?.toString() ?? '5') ?? 5,
      expiresAt: json['expiresAt']?.toString(),
    );
  }
}
