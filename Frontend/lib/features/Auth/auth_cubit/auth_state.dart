part of 'auth_cubit.dart';

@immutable
sealed class AuthState {}

final class AuthInitial extends AuthState {}
final class AuthLoading extends AuthState {} // حالة التحميل

// حالة النجاح وبنمرر فيها الـ Role عشان الـ UI يوجه اليوزر
final class AuthSuccess extends AuthState {
  final UserRole role;
  AuthSuccess({required this.role});
}

final class AuthFailure extends AuthState {
  final String errMessage;
  AuthFailure({required this.errMessage});
}

final class RoleSelected extends AuthState {
  final UserRole role;
  RoleSelected({required this.role});
}