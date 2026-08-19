part of 'security_pin_cubit.dart';

abstract class SecurityPinState {}

class SecurityPinInitial extends SecurityPinState {}

class SecurityPinLoading extends SecurityPinState {}

class SecurityPinSuccess extends SecurityPinState {
  final String pin;
  final DateTime expiresAt;

  SecurityPinSuccess(this.pin, this.expiresAt);
}

class SecurityPinError extends SecurityPinState {
  final String message;

  SecurityPinError(this.message);
}
