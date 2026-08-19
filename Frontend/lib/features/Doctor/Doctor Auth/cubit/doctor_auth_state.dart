part of 'doctor_auth_cubit.dart';

@immutable
sealed class DoctorAuthState {}

final class DoctorAuthInitial extends DoctorAuthState {}
final class DoctorAuthLoading extends DoctorAuthState {}
final class DoctorAuthSuccess extends DoctorAuthState {}
final class DoctorAuthFailure extends DoctorAuthState { final String err; DoctorAuthFailure(this.err); }