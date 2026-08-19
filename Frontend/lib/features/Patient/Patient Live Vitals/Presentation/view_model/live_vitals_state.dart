part of 'live_vitals_cubit.dart';

abstract class LiveVitalsState {}

class LiveVitalsInitial extends LiveVitalsState {}
class LiveVitalsLoading extends LiveVitalsState {}

class LiveVitalsLoaded extends LiveVitalsState {
  final VitalsChartResponse data;
  final String activeFilter;

  LiveVitalsLoaded({
    required this.data,
    required this.activeFilter,
  });
}

class LiveVitalsError extends LiveVitalsState {
  final String message;
  LiveVitalsError(this.message);
}

class LiveVitalsPinCopied extends LiveVitalsState {}