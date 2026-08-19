import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../doctor_alerts/data/repos/doctor_alerts_repo.dart';

abstract class DoctorHomeBadgeState {}

class DoctorHomeBadgeInitial extends DoctorHomeBadgeState {}
class DoctorHomeBadgeLoading extends DoctorHomeBadgeState {}
class DoctorHomeBadgeSuccess extends DoctorHomeBadgeState {
  final int count;
  DoctorHomeBadgeSuccess(this.count);
}
class DoctorHomeBadgeFailure extends DoctorHomeBadgeState {
  final String error;
  DoctorHomeBadgeFailure(this.error);
}

class DoctorHomeBadgeCubit extends Cubit<DoctorHomeBadgeState> {
  final DoctorAlertsRepo repo;
  RealtimeChannel? _channel;

  DoctorHomeBadgeCubit(this.repo) : super(DoctorHomeBadgeInitial()) {
    _initializeRealtime();
  }

  void _initializeRealtime() {
    _channel = Supabase.instance.client
        .channel('public:diagnostic_sessions:doctor_badge')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'diagnostic_sessions',
          callback: (payload) {
            fetchBadgeCount();
          },
        )
        .subscribe();
  }

  Future<void> fetchBadgeCount() async {
    if (isClosed) return;
    emit(DoctorHomeBadgeLoading());
    try {
      final count = await repo.getEmergencyBadgeCount();
      emit(DoctorHomeBadgeSuccess(count));
    } catch (e) {
      if (!isClosed) emit(DoctorHomeBadgeFailure(e.toString()));
    }
  }

  @override
  Future<void> close() {
    _channel?.unsubscribe();
    return super.close();
  }
}
