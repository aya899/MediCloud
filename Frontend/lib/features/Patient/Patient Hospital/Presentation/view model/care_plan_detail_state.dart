part of 'care_plan_detail_cubit.dart';

abstract class CarePlanDetailState {}

class CarePlanDetailInitial extends CarePlanDetailState {}

class CarePlanDetailLoading extends CarePlanDetailState {}

class CarePlanDetailLoaded extends CarePlanDetailState {
  final CarePlanDetailModel carePlan;

  CarePlanDetailLoaded(this.carePlan);
}

class CarePlanDetailError extends CarePlanDetailState {
  final String message;

  CarePlanDetailError(this.message);
}
