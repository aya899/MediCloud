part of 'qr_validation_cubit_cubit.dart';

@immutable
sealed class QrValidationState {}

final class QrValidationInitial extends QrValidationState {}

final class QrValidationLoading extends QrValidationState {}

final class QrValidationSuccess extends QrValidationState {
  final String shareId;
  QrValidationSuccess(this.shareId);
}

final class QrValidationFailure extends QrValidationState {
  final String error;
  QrValidationFailure(this.error);
}
