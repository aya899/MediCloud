part of 'hospital_doctor_cubit.dart';

@immutable
sealed class HospitalDoctorState {}

final class HospitalDoctorInitial extends HospitalDoctorState {}

// حالة التحميل
final class HospitalDoctorLoading extends HospitalDoctorState {}

// حالة النجاح وبنبعت معاها قائمة الدكاترة
final class HospitalDoctorSuccess extends HospitalDoctorState {
  final List<HospitalDoctorModel> doctors;
  HospitalDoctorSuccess(this.doctors);
}

// حالة الفشل وبنبعت معاها رسالة الخطأ
final class HospitalDoctorFailure extends HospitalDoctorState {
  final String errMessage;
  HospitalDoctorFailure(this.errMessage);
}
