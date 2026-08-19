part of 'doctor_profile_appearance_cubit.dart';

@immutable
sealed class DoctorProfileAppearanceState {}

final class DoctorProfileAppearanceInitial
    extends DoctorProfileAppearanceState {}

final class DoctorProfileAppearanceLoading
    extends DoctorProfileAppearanceState {}

final class DoctorProfileAppearanceUpdating
    extends DoctorProfileAppearanceState {
  final DoctorAuthModel doctor; // 👈 ضيف السطر ده
  DoctorProfileAppearanceUpdating(this.doctor);
}

final class DoctorProfileAppearanceSuccess
    extends DoctorProfileAppearanceState {
  final DoctorAuthModel doctor;
  DoctorProfileAppearanceSuccess(this.doctor);
}

final class DoctorProfileAppearanceFailure
    extends DoctorProfileAppearanceState {
  final String errMessage;
  DoctorProfileAppearanceFailure(this.errMessage);
}
