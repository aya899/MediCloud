class DoctorNotificationModel {
  final String notificationId;
  final String type;
  final String title;
  final String message;
  final bool isRead;
  final String? referenceId;
  final DateTime createdAt;

  DoctorNotificationModel({
    required this.notificationId,
    required this.type,
    required this.title,
    required this.message,
    required this.isRead,
    this.referenceId,
    required this.createdAt,
  });

  factory DoctorNotificationModel.fromJson(Map<String, dynamic> json) {
    return DoctorNotificationModel(
      notificationId: json['notificationId']?.toString() ?? '',
      type: json['type']?.toString() ?? 'unknown',
      title: json['title']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
      isRead: json['isRead'] as bool? ?? false,
      referenceId: json['referenceId']?.toString(),
      createdAt: DateTime.parse(json['createdAt'] as String).toLocal(),
    );
  }

  DoctorNotificationModel copyWith({bool? isRead}) {
    return DoctorNotificationModel(
      notificationId: notificationId,
      type: type,
      title: title,
      message: message,
      isRead: isRead ?? this.isRead,
      referenceId: referenceId,
      createdAt: createdAt,
    );
  }
}

class DoctorNotificationResponse {
  final List<DoctorNotificationModel> notifications;
  final int unreadCount;
  final int total;
  final int limit;
  final int offset;
  final bool success;

  DoctorNotificationResponse({
    required this.notifications,
    required this.unreadCount,
    required this.total,
    required this.limit,
    required this.offset,
    required this.success,
  });

  factory DoctorNotificationResponse.fromJson(Map<String, dynamic> json) {
    return DoctorNotificationResponse(
      notifications: (json['notifications'] as List? ?? [])
          .map((e) => DoctorNotificationModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      unreadCount: json['unreadCount'] as int? ?? 0,
      total: json['total'] as int? ?? 0,
      limit: json['limit'] as int? ?? 10,
      offset: json['offset'] as int? ?? 0,
      success: json['success'] as bool? ?? false,
    );
  }
}
