import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/Core/notifications/doctor/data/models/doctor_notification_model.dart';
import 'package:medi_cloud_app/Core/notifications/doctor/data/repo/doctor_notification_repo.dart';

abstract class DoctorNotificationState {}

class DoctorNotificationInitial extends DoctorNotificationState {}

class DoctorNotificationLoading extends DoctorNotificationState {}

class DoctorNotificationSuccess extends DoctorNotificationState {
  final List<DoctorNotificationModel> allNotifications;
  final List<DoctorNotificationModel> filteredNotifications;
  final int unreadCount;
  final int total;

  DoctorNotificationSuccess({
    required this.allNotifications,
    required this.filteredNotifications,
    required this.unreadCount,
    required this.total,
  });
}

class DoctorNotificationFailure extends DoctorNotificationState {
  final String errMessage;
  DoctorNotificationFailure(this.errMessage);
}

class DoctorNotificationCubit extends Cubit<DoctorNotificationState> {
  final DoctorNotificationRepo _repo;

  DoctorNotificationCubit(this._repo) : super(DoctorNotificationInitial());

  Future<void> fetchNotifications() async {
    emit(DoctorNotificationLoading());
    try {
      final response = await _repo.fetchNotifications();
      emit(DoctorNotificationSuccess(
        allNotifications: response.notifications,
        filteredNotifications: response.notifications,
        unreadCount: response.unreadCount,
        total: response.total,
      ));
    } catch (e) {
      emit(DoctorNotificationFailure(e.toString()));
    }
  }

  Future<void> markAllAsRead() async {
    try {
      await _repo.markAllAsRead();
      if (state is DoctorNotificationSuccess) {
        final currentState = state as DoctorNotificationSuccess;
        final updatedList = currentState.allNotifications.map((n) {
          return n.copyWith(isRead: true);
        }).toList();
        
        emit(DoctorNotificationSuccess(
          allNotifications: updatedList,
          filteredNotifications: updatedList,
          unreadCount: 0,
          total: currentState.total,
        ));
      }
    } catch (e) {
      // Handle silently
    }
  }
  void searchNotifications(String query) {
    if (state is DoctorNotificationSuccess) {
      final currentState = state as DoctorNotificationSuccess;
      final all = currentState.allNotifications;

      if (query.trim().isEmpty) {
        emit(DoctorNotificationSuccess(
          allNotifications: all,
          filteredNotifications: all,
          unreadCount: currentState.unreadCount,
          total: currentState.total,
        ));
        return;
      }

      final lowerQuery = query.toLowerCase();
      final filtered = all.where((n) {
        return n.message.toLowerCase().contains(lowerQuery) || 
               n.title.toLowerCase().contains(lowerQuery);
      }).toList();

      emit(DoctorNotificationSuccess(
        allNotifications: all,
        filteredNotifications: filtered,
        unreadCount: currentState.unreadCount,
        total: currentState.total,
      ));
    }
  }
}
