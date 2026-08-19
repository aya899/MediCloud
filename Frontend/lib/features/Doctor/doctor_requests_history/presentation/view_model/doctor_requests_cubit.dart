import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/doctor_medical_request_model.dart';
import '../../data/repos/doctor_requests_repo.dart';

abstract class DoctorRequestsState {}

class DoctorRequestsInitial extends DoctorRequestsState {}
class DoctorRequestsLoading extends DoctorRequestsState {
  final bool isPagination;
  DoctorRequestsLoading({this.isPagination = false});
}
class DoctorRequestsSuccess extends DoctorRequestsState {
  final DoctorMedicalRequestsResponse response;
  final bool hasReachedMax;
  final String activeTabStatus;
  DoctorRequestsSuccess(this.response, this.activeTabStatus, {this.hasReachedMax = false});
}
class DoctorRequestsFailure extends DoctorRequestsState {
  final String error;
  DoctorRequestsFailure(this.error);
}

class DoctorRequestsCubit extends Cubit<DoctorRequestsState> {
  final DoctorRequestsRepo repo;
  static const int _limit = 10;
  int _offset = 0;
  DoctorMedicalRequestsResponse? _currentData;

  // The tabs map to these statuses exactly: 0 = 'pending', 1 = 'processing', 2 = 'sent'
  String _activeTabStatus = 'pending';

  DoctorRequestsCubit(this.repo) : super(DoctorRequestsInitial());

  String get activeTabStatus => _activeTabStatus;

  Future<void> fetchRequests({bool refresh = false, int tabIndex = 0}) async {
    if (isClosed) return;

    final statuses = ['pending', 'processing', 'sent'];
    if (tabIndex >= 0 && tabIndex < statuses.length) {
      final newStatus = statuses[tabIndex];
      if (newStatus != _activeTabStatus) {
        _activeTabStatus = newStatus;
        refresh = true;
      }
    }

    if (refresh) {
      _offset = 0;
      _currentData = null;
    }

    emit(DoctorRequestsLoading(isPagination: !refresh));

    try {
      final newResponse = await repo.getRequests(
        status: _activeTabStatus,
        limit: _limit,
        offset: _offset,
      );

      _offset += _limit;

      if (_currentData != null) {
        _currentData = DoctorMedicalRequestsResponse(
          total: newResponse.total,
          requests: [..._currentData!.requests, ...newResponse.requests],
        );
      } else {
        _currentData = newResponse;
      }

      final hasReachedMax = newResponse.requests.length < _limit;
      emit(DoctorRequestsSuccess(_currentData!, _activeTabStatus, hasReachedMax: hasReachedMax));
    } catch (e) {
      if (!isClosed) emit(DoctorRequestsFailure(e.toString()));
    }
  }

  Future<void> cancelRequest(int requestId) async {
    if (isClosed) return;
    
    // We emit loading to freeze UI
    emit(DoctorRequestsLoading(isPagination: false));

    try {
      await repo.cancelRequest(requestId);
      // Re-fetch current tab
      await fetchRequests(refresh: true, tabIndex: _statusToIndex(_activeTabStatus));
    } catch (e) {
      if (!isClosed) {
        emit(DoctorRequestsFailure(e.toString()));
        // If it failed, return to previous state
        if (_currentData != null) {
          emit(DoctorRequestsSuccess(_currentData!, _activeTabStatus));
        }
      }
    }
  }

  int _statusToIndex(String status) {
    if (status == 'processing') return 1;
    if (status == 'sent') return 2;
    return 0; // pending
  }
}
