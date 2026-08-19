import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Hospital/Data/models/care_plan_summary_model.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Hospital/Data/repos/care_plan_repo.dart';

part 'care_plan_list_state.dart';

class CarePlanListCubit extends Cubit<CarePlanListState> {
  final CarePlanRepo _repo;

  CarePlanListCubit(this._repo) : super(CarePlanListInitial());

  Future<void> fetchCarePlans() async {
    if (!isClosed) emit(CarePlanListLoading());
    try {
      final plans = await _repo.fetchCarePlans();
      if (!isClosed) emit(CarePlanListLoaded(plans));
    } catch (e) {
      if (!isClosed) emit(CarePlanListError(e.toString()));
    }
  }
}
