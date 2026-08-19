part of 'manger_cubit.dart';

@immutable
sealed class MangerState {}

final class MangerInitial extends MangerState {}

final class MangerLoading extends MangerState {}

final class MangerSuccess extends MangerState {
  final Map<String, dynamic> data;
  MangerSuccess({required this.data});
}

final class MangerFailure extends MangerState {
  final String error;
  MangerFailure({required this.error});
}
