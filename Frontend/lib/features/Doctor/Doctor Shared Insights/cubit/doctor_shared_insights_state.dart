// lib/features/Doctor/presentation/view_model/doctor_shared_insights_state.dart

part of 'doctor_shared_insights_cubit.dart';

@immutable
sealed class DoctorSharedInsightsState {}

final class DoctorSharedInsightsInitial extends DoctorSharedInsightsState {}

final class DoctorSharedInsightsLoading extends DoctorSharedInsightsState {}

final class DoctorSharedInsightsSuccess extends DoctorSharedInsightsState {
  final List<Map<String, dynamic>> reports;
  DoctorSharedInsightsSuccess({required this.reports});
}

final class DoctorSharedInsightsFailure extends DoctorSharedInsightsState {
  final String error;
  final String? code;
  DoctorSharedInsightsFailure({required this.error, this.code});
}
