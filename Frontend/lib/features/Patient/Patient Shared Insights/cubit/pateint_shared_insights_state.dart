// lib/features/Patient/Patient Shared Insights/view model/pateint_shared_insights_state.dart

part of 'pateint_shared_insights_cubit.dart';

@immutable
sealed class PateintSharedInsightsState {}

final class PateintSharedInsightsInitial extends PateintSharedInsightsState {}

final class PateintSharedInsightsLoading extends PateintSharedInsightsState {}

final class PateintSharedInsightsSuccess extends PateintSharedInsightsState {
  final List<dynamic> reports;
  PateintSharedInsightsSuccess({required this.reports});
}

final class PateintSharedInsightsFailure extends PateintSharedInsightsState {
  final String error;
  PateintSharedInsightsFailure({required this.error});
}
