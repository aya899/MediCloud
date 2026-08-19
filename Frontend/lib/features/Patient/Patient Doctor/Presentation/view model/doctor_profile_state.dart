abstract class DoctorProfileState {}

// حالة البداية العادية
class DoctorProfileInitial extends DoctorProfileState {}

// حالة التحميل (لما اليوزر يدوس على الزرار والريكويست يروح للسيرفر)
class DoctorProfileLoading extends DoctorProfileState {}

// حالة تغيير المتابعة (بتاخد متغير isFollowed عشان تعرف الزرار لونه أخضر ولا أحمر)
class DoctorFollowStatusChanged extends DoctorProfileState {
  final bool isFollowed;

  DoctorFollowStatusChanged({required this.isFollowed});
}

// حالة الخطأ (لو النت فصل أو حصلت مشكلة في الداتا بيز)
class DoctorProfileError extends DoctorProfileState {
  final String message;

  DoctorProfileError({required this.message});
}