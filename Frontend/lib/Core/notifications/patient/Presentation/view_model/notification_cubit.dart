import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/Core/notifications/patient/data/models/patient_notification_model.dart';
import 'package:medi_cloud_app/Core/notifications/patient/data/repo/notification_repo.dart';
part 'notification_state.dart';

class NotificationCubit extends Cubit<NotificationState> {
  final NotificationRepo _repo;
  NotificationCubit(this._repo) : super(NotificationInitial());

  Future<void> fetchNotifications() async {
    emit(NotificationLoading());
    try {
      _repo.markAllAsRead(); // Silently run the sync
      
      final notifications = await _repo.fetchNotifications();
      if (notifications.isEmpty) {
        emit(NotificationEmpty());
      } else {
        emit(NotificationLoaded(
          allNotifications: notifications,
          filteredNotifications: notifications,
        ));
      }
    } catch (e) {
      emit(NotificationError(e.toString()));
    }
  }

  // الدالة الخاصة بالبحث
  void searchNotifications(String query) {
    if (state is NotificationLoaded) {
      final currentState = state as NotificationLoaded;
      final all = currentState.allNotifications;

      if (query.trim().isEmpty) {
        emit(NotificationLoaded(
          allNotifications: all,
          filteredNotifications: all,
        ));
        return;
      }

      final lowerQuery = query.toLowerCase();
      final filtered = all.where((notification) {
        return notification.message.toLowerCase().contains(lowerQuery);
      }).toList();

      emit(NotificationLoaded(
        allNotifications: all,
        filteredNotifications: filtered,
      ));
    }
  }
}