import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/doctor_care_plan_model.dart';
import '../../data/repos/doctor_care_plans_repo.dart';

abstract class DoctorCarePlansState {}

class DoctorCarePlansInitial extends DoctorCarePlansState {}
class DoctorCarePlansLoading extends DoctorCarePlansState {
  final bool isPagination;
  DoctorCarePlansLoading({this.isPagination = false});
}
class DoctorCarePlansSuccess extends DoctorCarePlansState {
  final DoctorCarePlansResponse response;
  final bool hasReachedMax;
  DoctorCarePlansSuccess(this.response, {this.hasReachedMax = false});
}
class DoctorCarePlansFailure extends DoctorCarePlansState {
  final String error;
  DoctorCarePlansFailure(this.error);
}

class DoctorCarePlansCubit extends Cubit<DoctorCarePlansState> {
  final DoctorCarePlansRepo repo;
  static const int _limit = 20;
  int _offset = 0;
  DoctorCarePlansResponse? _currentData;

  String? _patientIdFilter;

  DoctorCarePlansCubit(this.repo) : super(DoctorCarePlansInitial());

  Future<void> fetchCarePlans({bool refresh = false, String? patientIdFilter}) async {
    if (isClosed) return;

    if (patientIdFilter != _patientIdFilter) {
      _patientIdFilter = patientIdFilter;
      refresh = true;
    }

    if (refresh) {
      _offset = 0;
      _currentData = null;
    }

    emit(DoctorCarePlansLoading(isPagination: !refresh));

    try {
      final newResponse = await repo.getCarePlansHistory(
        patientId: _patientIdFilter,
        limit: _limit,
        offset: _offset,
      );

      _offset += _limit;

      if (_currentData != null) {
        _currentData = DoctorCarePlansResponse(
          total: newResponse.total,
          plans: [..._currentData!.plans, ...newResponse.plans],
        );
      } else {
        _currentData = newResponse;
      }

      final hasReachedMax = newResponse.plans.length < _limit;
      emit(DoctorCarePlansSuccess(_currentData!, hasReachedMax: hasReachedMax));
    } catch (e) {
      if (!isClosed) emit(DoctorCarePlansFailure(e.toString()));
    }
  }
}
