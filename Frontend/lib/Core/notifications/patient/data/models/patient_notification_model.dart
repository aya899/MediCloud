class PatientNotificationModel {
  final String id;
  final String notificationType;
  final String message;
  final bool isRead;
  final DateTime createdAt;

  PatientNotificationModel({
    required this.id,
    required this.notificationType,
    required this.message,
    required this.isRead,
    required this.createdAt,
  });

  factory PatientNotificationModel.fromJson(Map<String, dynamic> json) {
    return PatientNotificationModel(
      id: json['id'] as String,
      notificationType: json['type'] as String? ?? 'unknown',
      message: json['message'] as String? ?? '',
      isRead: json['is_read'] as bool? ?? false,
      createdAt: DateTime.parse(json['time'] as String).toLocal(),
    );
  }
}
