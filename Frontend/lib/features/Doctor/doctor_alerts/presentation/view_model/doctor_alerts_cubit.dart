import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../data/models/doctor_alert_model.dart';
import '../../data/repos/doctor_alerts_repo.dart';

abstract class DoctorAlertsState {}

class DoctorAlertsInitial extends DoctorAlertsState {}
class DoctorAlertsLoading extends DoctorAlertsState {}
class DoctorAlertsSuccess extends DoctorAlertsState {
  final List<DoctorAlertModel> alerts;
  DoctorAlertsSuccess(this.alerts);
}
class DoctorAlertsFailure extends DoctorAlertsState {
  final String error;
  DoctorAlertsFailure(this.error);
}

class DoctorAlertsCubit extends Cubit<DoctorAlertsState> {
  final DoctorAlertsRepo repo;
  RealtimeChannel? _channel;

  DoctorAlertsCubit(this.repo) : super(DoctorAlertsInitial()) {
    _initializeRealtime();
    _listenToRepoRefreshes();
  }

  StreamSubscription? _refreshSubscription;

  void _listenToRepoRefreshes() {
    _refreshSubscription = repo.refreshStream.listen((_) {
      fetchAlerts();
    });
  }

  void _initializeRealtime() {
    _channel = Supabase.instance.client
        .channel('public:diagnostic_sessions:doctor_alerts')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'diagnostic_sessions',
          callback: (payload) {
            fetchAlerts();
          },
        )
        .subscribe();
  }

  Future<void> fetchAlerts() async {
    if (isClosed) return;
    emit(DoctorAlertsLoading());
    try {
      final alerts = await repo.getActiveEmergencies();
      emit(DoctorAlertsSuccess(alerts));
    } catch (e) {
      if (!isClosed) emit(DoctorAlertsFailure(e.toString()));
    }
  }

  @override
  Future<void> close() {
    _channel?.unsubscribe();
    _refreshSubscription?.cancel();
    return super.close();
  }
}
