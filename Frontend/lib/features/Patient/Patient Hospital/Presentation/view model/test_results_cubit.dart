import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Hospital/Data/models/lab_result_model.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Hospital/Data/repos/hospital_repo.dart';

part 'test_results_state.dart';

class TestResultsCubit extends Cubit<TestResultsState> {
  final HospitalRepo _hospitalRepo;

  TestResultsCubit(this._hospitalRepo) : super(TestResultsInitial());

  Future<void> fetchLabResults() async {
    emit(TestResultsLoading());
    try {
      final results = await _hospitalRepo.fetchLabResults();
      if (!isClosed) {
        emit(TestResultsSuccess(results));
      }
    } catch (e) {
      if (!isClosed) {
        emit(TestResultsFailure(e.toString()));
      }
    }
  }
}
