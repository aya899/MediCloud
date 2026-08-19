import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/Core/notifications/hospital/data/models/hospital_notification_model.dart';
import 'package:medi_cloud_app/Core/notifications/hospital/data/repo/hospital_notification_repo.dart';

abstract class HospitalNotificationState {}

class HospitalNotificationInitial extends HospitalNotificationState {}

class HospitalNotificationLoading extends HospitalNotificationState {}

class HospitalNotificationSuccess extends HospitalNotificationState {
  final List<HospitalNotificationModel> allNotifications;
  final List<HospitalNotificationModel> filteredNotifications;
  final int unreadCount;

  HospitalNotificationSuccess({
    required this.allNotifications,
    required this.filteredNotifications,
    required this.unreadCount,
  });
}

class HospitalNotificationFailure extends HospitalNotificationState {
  final String errMessage;
  HospitalNotificationFailure(this.errMessage);
}

class HospitalNotificationCubit extends Cubit<HospitalNotificationState> {
  final HospitalNotificationRepo _repo;

  HospitalNotificationCubit(this._repo) : super(HospitalNotificationInitial());

  Future<void> fetchNotifications() async {
    emit(HospitalNotificationLoading());
    try {
      final response = await _repo.fetchNotifications();
      emit(HospitalNotificationSuccess(
        allNotifications: response.notifications,
        filteredNotifications: response.notifications,
        unreadCount: response.unreadCount,
      ));
    } catch (e) {
      emit(HospitalNotificationFailure(e.toString()));
    }
  }

  Future<void> markAllAsRead() async {
    try {
      await _repo.markAllAsRead();
      if (state is HospitalNotificationSuccess) {
        final currentState = state as HospitalNotificationSuccess;
        // Optionally update local state to show all as read
        final updatedList = currentState.allNotifications
            .map((n) => HospitalNotificationModel(
                  id: n.id,
                  notificationType: n.notificationType,
                  title: n.title,
                  message: n.message,
                  isRead: true,
                  createdAt: n.createdAt,
                ))
            .toList();
        emit(HospitalNotificationSuccess(
          allNotifications: updatedList,
          filteredNotifications: updatedList,
          unreadCount: 0,
        ));
      }
    } catch (e) {
      // Handle silently or emit error if critical
    }
  }

  Future<void> markAsRead(String id) async {
    try {
      await _repo.markAsRead(id);
      if (state is HospitalNotificationSuccess) {
        final currentState = state as HospitalNotificationSuccess;
        final updatedList = currentState.allNotifications.map((n) {
          if (n.id == id) {
            return HospitalNotificationModel(
              id: n.id,
              notificationType: n.notificationType,
              title: n.title,
              message: n.message,
              isRead: true,
              createdAt: n.createdAt,
            );
          }
          return n;
        }).toList();
        
        final newUnreadCount = updatedList.where((n) => !n.isRead).length;
        
        // Re-apply current search if applicable
        final filteredList = currentState.filteredNotifications.map((n) {
          if (n.id == id) {
            return HospitalNotificationModel(
              id: n.id,
              notificationType: n.notificationType,
              title: n.title,
              message: n.message,
              isRead: true,
              createdAt: n.createdAt,
            );
          }
          return n;
        }).toList();

        emit(HospitalNotificationSuccess(
          allNotifications: updatedList,
          filteredNotifications: filteredList,
          unreadCount: newUnreadCount,
        ));
      }
    } catch (e) {
      // Handle silently
    }
  }
  void searchNotifications(String query) {
    if (state is HospitalNotificationSuccess) {
      final currentState = state as HospitalNotificationSuccess;
      final all = currentState.allNotifications;

      if (query.trim().isEmpty) {
        emit(HospitalNotificationSuccess(
          allNotifications: all,
          filteredNotifications: all,
          unreadCount: currentState.unreadCount,
        ));
        return;
      }

      final lowerQuery = query.toLowerCase();
      final filtered = all.where((n) {
        return n.message.toLowerCase().contains(lowerQuery) || 
               n.title.toLowerCase().contains(lowerQuery);
      }).toList();

      emit(HospitalNotificationSuccess(
        allNotifications: all,
        filteredNotifications: filtered,
        unreadCount: currentState.unreadCount,
      ));
    }
  }
}
