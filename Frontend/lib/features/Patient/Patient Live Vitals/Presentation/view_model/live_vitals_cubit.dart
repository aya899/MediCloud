import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Live%20Vitals/Data/repos/live_vitals_repo.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Live%20Vitals/Data/models/chart_data_model.dart';

part 'live_vitals_state.dart';

class LiveVitalsCubit extends Cubit<LiveVitalsState> {
  final LiveVitalsRepo _repo;
  String _activeFilter = 'D';
  DateTime currentDate = DateTime.now();

  bool isPinCopied = false;

  LiveVitalsCubit(this._repo) : super(LiveVitalsInitial()) {
    fetchData();
  }

  Future<void> fetchData({String? date}) async {
    emit(LiveVitalsLoading());
    try {
      final String period = _mapFilterToPeriod(_activeFilter);
      final response = await _repo.fetchChartData(period: period, date: date);

      emit(LiveVitalsLoaded(
        data: response,
        activeFilter: _activeFilter,
      ));
    } catch (e) {
      emit(LiveVitalsError(e.toString()));
    }
  }

  String _mapFilterToPeriod(String filter) {
    switch (filter) {
      case 'D': return 'day';
      case 'W': return 'week';
      case 'M': return 'month';
      case '3M': return '3months';
      default: return 'day';
    }
  }

  void changeFilter(String newFilter) {
    if (_activeFilter == newFilter) return;
    _activeFilter = newFilter;
    currentDate = DateTime.now();
    fetchData();
  }

  void navigatePrevious() {
    if (_activeFilter == 'D') {
      currentDate = currentDate.subtract(const Duration(days: 1));
    } else if (_activeFilter == 'W') {
      currentDate = currentDate.subtract(const Duration(days: 7));
    } else if (_activeFilter == 'M') {
      currentDate = DateTime(currentDate.year, currentDate.month - 1, currentDate.day);
    } else if (_activeFilter == '3M') {
      currentDate = DateTime(currentDate.year, currentDate.month - 3, currentDate.day);
    }
    fetchData(date: DateFormat('yyyy-MM-dd').format(currentDate));
  }

  void navigateNext() {
    if (_activeFilter == 'D') {
      currentDate = currentDate.add(const Duration(days: 1));
    } else if (_activeFilter == 'W') {
      currentDate = currentDate.add(const Duration(days: 7));
    } else if (_activeFilter == 'M') {
      currentDate = DateTime(currentDate.year, currentDate.month + 1, currentDate.day);
    } else if (_activeFilter == '3M') {
      currentDate = DateTime(currentDate.year, currentDate.month + 3, currentDate.day);
    }
    
    if (currentDate.isAfter(DateTime.now())) {
      currentDate = DateTime.now();
    }
    fetchData(date: DateFormat('yyyy-MM-dd').format(currentDate));
  }

  Future<void> copyPinToClipboard(String pin) async {
    await Clipboard.setData(ClipboardData(text: pin));
    isPinCopied = true;
    emit(LiveVitalsPinCopied());
  }

  void resetCopyState() {
    isPinCopied = false;
    // Re-emit loaded state so UI doesn't break
    if (state is LiveVitalsLoaded) {
      final currentState = state as LiveVitalsLoaded;
      emit(LiveVitalsLoaded(data: currentState.data, activeFilter: currentState.activeFilter));
    }
  }
}