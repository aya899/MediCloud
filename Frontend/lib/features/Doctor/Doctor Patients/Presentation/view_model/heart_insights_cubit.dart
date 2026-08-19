import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Patients/Data/data_model/heart_insight_model.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Patients/Data/rebo/doctor_patients_repo.dart';

// ──────────────────────── States ────────────────────────

abstract class HeartInsightsState {}

class HeartInsightsInitial extends HeartInsightsState {}

class HeartInsightsLoading extends HeartInsightsState {}

class HeartInsightsSuccess extends HeartInsightsState {
  final List<HeartInsightModel> insights;
  final String currentRange;
  final String? selectedDate;

  HeartInsightsSuccess({
    required this.insights,
    required this.currentRange,
    this.selectedDate,
  });
}

class HeartInsightsFailure extends HeartInsightsState {
  final String errMessage;
  final bool isAccessExpired;
  HeartInsightsFailure(this.errMessage, {this.isAccessExpired = false});
}

// ──────────────────────── Cubit ────────────────────────

class HeartInsightsCubit extends Cubit<HeartInsightsState> {
  final DoctorPatientsRepo _repo;
  final String patientId;

  HeartInsightsCubit(this._repo, {required this.patientId})
      : super(HeartInsightsInitial());

  String _currentRange = 'D';
  String? _selectedDate;

  /// Fetches heart insights for the given range.
  Future<void> fetchInsights({String? range, String? selectedDate}) async {
    if (range != null) _currentRange = range;
    if (selectedDate != null) _selectedDate = selectedDate;

    emit(HeartInsightsLoading());
    try {
      final insights = await _repo.getHeartInsights(
        patientId: patientId,
        range: _currentRange,
        selectedDate: _selectedDate,
      );
      emit(HeartInsightsSuccess(
        insights: insights,
        currentRange: _currentRange,
        selectedDate: _selectedDate,
      ));
    } catch (e) {
      final msg = e.toString();
      final accessExpired = msg.contains('PIN required');
      emit(HeartInsightsFailure(msg, isAccessExpired: accessExpired));
    }
  }

  /// Changes time range and re-fetches.
  void changeRange(String range) => fetchInsights(range: range);
}
