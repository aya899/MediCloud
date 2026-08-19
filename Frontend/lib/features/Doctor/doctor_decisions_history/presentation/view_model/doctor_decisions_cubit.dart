import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/doctor_decision_history_model.dart';
import '../../data/repos/doctor_decisions_repo.dart';

abstract class DoctorDecisionsState {}

class DoctorDecisionsInitial extends DoctorDecisionsState {}
class DoctorDecisionsLoading extends DoctorDecisionsState {
  final bool isPagination;
  DoctorDecisionsLoading({this.isPagination = false});
}
class DoctorDecisionsSuccess extends DoctorDecisionsState {
  final DoctorDecisionResponse response;
  final bool hasReachedMax;
  DoctorDecisionsSuccess(this.response, {this.hasReachedMax = false});
}
class DoctorDecisionsFailure extends DoctorDecisionsState {
  final String error;
  DoctorDecisionsFailure(this.error);
}

class DoctorDecisionsCubit extends Cubit<DoctorDecisionsState> {
  final DoctorDecisionsRepo repo;
  static const int _limit = 10;
  int _offset = 0;
  DoctorDecisionResponse? _currentData;

  // Filter option: 'ER', 'no ER needed', or null for all
  String? _currentFilter; 

  DoctorDecisionsCubit(this.repo) : super(DoctorDecisionsInitial());

  Future<void> fetchDecisions({bool refresh = false, String? filter}) async {
    if (isClosed) return;

    if (filter != _currentFilter) {
      _currentFilter = filter;
      refresh = true;
    }

    if (refresh) {
      _offset = 0;
      _currentData = null;
    }

    emit(DoctorDecisionsLoading(isPagination: !refresh));

    try {
      final newResponse = await repo.getDecisionHistory(
        decision: _currentFilter,
        limit: _limit,
        offset: _offset,
      );

      _offset += _limit;

      if (_currentData != null) {
        // Appending
        _currentData = DoctorDecisionResponse(
          total: newResponse.total,
          totalER: newResponse.totalER,
          totalNoER: newResponse.totalNoER,
          decisions: [..._currentData!.decisions, ...newResponse.decisions],
        );
      } else {
        _currentData = newResponse;
      }

      final hasReachedMax = newResponse.decisions.length < _limit;
      emit(DoctorDecisionsSuccess(_currentData!, hasReachedMax: hasReachedMax));
    } catch (e) {
      if (!isClosed) emit(DoctorDecisionsFailure(e.toString()));
    }
  }
}
