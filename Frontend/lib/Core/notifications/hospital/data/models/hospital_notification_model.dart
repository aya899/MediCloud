class HospitalNotificationModel {
  final String id;
  final String notificationType;
  final String title;
  final String message;
  final bool isRead;
  final DateTime createdAt;

  HospitalNotificationModel({
    required this.id,
    required this.notificationType,
    required this.title,
    required this.message,
    required this.isRead,
    required this.createdAt,
  });

  factory HospitalNotificationModel.fromJson(Map<String, dynamic> json) {
    return HospitalNotificationModel(
      id: json['id'] as String,
      notificationType: json['notification_type'] as String? ?? 'unknown',
      title: json['title'] as String? ?? '',
      message: json['message'] as String? ?? '',
      isRead: json['is_read'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String).toLocal(),
    );
  }
}

class HospitalNotificationResponse {
  final List<HospitalNotificationModel> notifications;
  final int unreadCount;
  final bool success;

  HospitalNotificationResponse({
    required this.notifications,
    required this.unreadCount,
    required this.success,
  });

  factory HospitalNotificationResponse.fromJson(Map<String, dynamic> json) {
    return HospitalNotificationResponse(
      notifications: (json['notifications'] as List? ?? [])
          .map((e) => HospitalNotificationModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      unreadCount: json['unread_count'] as int? ?? 0,
      success: json['success'] as bool? ?? false,
    );
  }
}
