part of 'test_results_cubit.dart';

abstract class TestResultsState {}

class TestResultsInitial extends TestResultsState {}

class TestResultsLoading extends TestResultsState {}

class TestResultsSuccess extends TestResultsState {
  final List<LabResultModel> results;
  TestResultsSuccess(this.results);
}

class TestResultsFailure extends TestResultsState {
  final String errorMessage;
  TestResultsFailure(this.errorMessage);
}
