import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Patients/Data/data_model/doctor_patient_model.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Patients/Data/rebo/doctor_patients_repo.dart';

// ──────────────────────── States ────────────────────────

abstract class MyPatientsState {}

class MyPatientsInitial extends MyPatientsState {}

class MyPatientsLoading extends MyPatientsState {}

class MyPatientsSuccess extends MyPatientsState {
  final List<DoctorPatientModel> patients;
  final int total;
  final bool hasMore;

  MyPatientsSuccess({
    required this.patients,
    required this.total,
    required this.hasMore,
  });
}

class MyPatientsFailure extends MyPatientsState {
  final String errMessage;
  MyPatientsFailure(this.errMessage);
}

// ──────────────────────── Cubit ────────────────────────

class MyPatientsCubit extends Cubit<MyPatientsState> {
  final DoctorPatientsRepo _repo;

  MyPatientsCubit(this._repo) : super(MyPatientsInitial());

  static const int _pageSize = 20;
  int _currentOffset = 0;
  String? _currentSearch;
  List<DoctorPatientModel> _allPatients = [];
  Timer? _debounce;

  /// Initial load (resets offset to 0).
  Future<void> fetchPatients() async {
    _currentOffset = 0;
    _allPatients = [];
    emit(MyPatientsLoading());

    try {
      final response = await _repo.getDoctorPatients(
        search: _currentSearch,
        limit: _pageSize,
        offset: 0,
      );

      if (!response.success) {
        emit(MyPatientsFailure(response.error ?? 'Failed to load patients'));
        return;
      }

      _allPatients = response.patients;
      _currentOffset = _allPatients.length;

      emit(MyPatientsSuccess(
        patients: _allPatients,
        total: response.total,
        hasMore: _allPatients.length < response.total,
      ));
    } catch (e) {
      emit(MyPatientsFailure(e.toString()));
    }
  }

  /// Loads next page and appends to the existing list.
  Future<void> loadMore() async {
    if (state is! MyPatientsSuccess) return;
    final current = state as MyPatientsSuccess;
    if (!current.hasMore) return;

    try {
      final response = await _repo.getDoctorPatients(
        search: _currentSearch,
        limit: _pageSize,
        offset: _currentOffset,
      );

      if (!response.success) return;

      _allPatients = [..._allPatients, ...response.patients];
      _currentOffset = _allPatients.length;

      emit(MyPatientsSuccess(
        patients: _allPatients,
        total: response.total,
        hasMore: _allPatients.length < response.total,
      ));
    } catch (_) {
      // Silently fail on pagination; list stays as-is
    }
  }

  /// Debounced search (resets offset).
  void searchPatients(String query) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      _currentSearch = query.trim().isEmpty ? null : query.trim();
      fetchPatients();
    });
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }
}
