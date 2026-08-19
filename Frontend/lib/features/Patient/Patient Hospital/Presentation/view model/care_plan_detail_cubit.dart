import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Hospital/Data/models/care_plan_detail_model.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Hospital/Data/repos/care_plan_repo.dart';

part 'care_plan_detail_state.dart';

class CarePlanDetailCubit extends Cubit<CarePlanDetailState> {
  final CarePlanRepo _repo;

  CarePlanDetailCubit(this._repo) : super(CarePlanDetailInitial());

  Future<void> fetchCarePlanDetail(String planId) async {
    if (!isClosed) emit(CarePlanDetailLoading());
    try {
      final detail = await _repo.fetchCarePlanDetail(planId);
      if (!isClosed) emit(CarePlanDetailLoaded(detail));
    } catch (e) {
      if (!isClosed) emit(CarePlanDetailError(e.toString()));
    }
  }
  
  Future<void> acknowledgeCarePlan(String planId) async {
    try {
      await _repo.acknowledgeCarePlan(planId);
    } catch (e) {
      // Error handling can be added here
      print(e);
    }
  }
}
