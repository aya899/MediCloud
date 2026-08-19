part of 'doctor_follow_up_cubit.dart';

@immutable
sealed class DoctorFollowUpState {}

final class DoctorFollowUpInitial extends DoctorFollowUpState {}

// حالات التحميل والفشل العامة
final class DoctorFollowUpLoading extends DoctorFollowUpState {}

final class DoctorFollowUpFailure extends DoctorFollowUpState {
  final String errMessage;
  DoctorFollowUpFailure(this.errMessage);
}

// حالة نجاح جلب البيانات (تشمل القائمة الجديدة والتاريخ)
final class DoctorFollowUpSuccess extends DoctorFollowUpState {
  final List<DoctorFollowUpRequestModel> pendingRequests;
  final List<DoctorHistoryRequestModel> historyRequests;
  final int totalApprovedPatients;

  DoctorFollowUpSuccess({
    required this.pendingRequests,
    required this.historyRequests,
    required this.totalApprovedPatients,
  });
}

// حالة نجاح جلب تفاصيل مريض واحد
final class PatientDetailsSuccess extends DoctorFollowUpState {
  final Map<String, dynamic> patientData;
  PatientDetailsSuccess(this.patientData);
}

// حالة تنفيذ أكشن (Approve / Reject)
final class DoctorActionLoading extends DoctorFollowUpState {}

final class DoctorActionSuccess extends DoctorFollowUpState {
  final String message;
  final String decision; // 'approved' or 'rejected'
  DoctorActionSuccess({required this.message, required this.decision});
}
