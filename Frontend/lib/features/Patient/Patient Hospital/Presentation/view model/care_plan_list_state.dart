part of 'care_plan_list_cubit.dart';

abstract class CarePlanListState {}

class CarePlanListInitial extends CarePlanListState {}

class CarePlanListLoading extends CarePlanListState {}

class CarePlanListLoaded extends CarePlanListState {
  final List<CarePlanSummaryModel> carePlans;

  CarePlanListLoaded(this.carePlans);
}

class CarePlanListError extends CarePlanListState {
  final String message;

  CarePlanListError(this.message);
}
