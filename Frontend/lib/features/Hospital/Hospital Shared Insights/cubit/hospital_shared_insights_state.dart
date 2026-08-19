// lib/features/Hospital/presentation/view_model/hospital_shared_insights_state.dart

part of 'hospital_shared_insights_cubit.dart';

@immutable
sealed class HospitalSharedInsightsState {}

final class HospitalSharedInsightsInitial extends HospitalSharedInsightsState {}

final class HospitalSharedInsightsLoading extends HospitalSharedInsightsState {}

final class HospitalSharedInsightsSuccess extends HospitalSharedInsightsState {
  final List<Map<String, dynamic>> reports;
  HospitalSharedInsightsSuccess({required this.reports});
}

final class HospitalSharedInsightsFailure extends HospitalSharedInsightsState {
  final String error;
  HospitalSharedInsightsFailure({required this.error});
}
