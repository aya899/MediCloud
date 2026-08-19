part of 'notification_cubit.dart';

abstract class NotificationState {}

class NotificationInitial extends NotificationState {}

class NotificationLoading extends NotificationState {}

class NotificationLoaded extends NotificationState {
  final List<PatientNotificationModel> allNotifications;
  final List<PatientNotificationModel> filteredNotifications;

  NotificationLoaded({
    required this.allNotifications,
    required this.filteredNotifications,
  });
}

class NotificationEmpty extends NotificationState {}

class NotificationError extends NotificationState {
  final String message;
  NotificationError(this.message);
}