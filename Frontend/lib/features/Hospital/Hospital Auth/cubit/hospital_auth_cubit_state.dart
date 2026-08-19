part of 'hospital_auth_cubit_cubit.dart';

@immutable
sealed class HospitalAuthCubitState {}

// States
abstract class HospitalAuthState {}
class HospitalAuthInitial extends HospitalAuthState {}
class HospitalAuthLoading extends HospitalAuthState {}
class HospitalAuthSuccess extends HospitalAuthState {
  final HospitalAuthModel hospital;
  HospitalAuthSuccess(this.hospital);
}
class HospitalAuthFailure extends HospitalAuthState {
  final String errMessage;
  HospitalAuthFailure(this.errMessage);
}