import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Doctor/Presentation/view%20model/doctor_profile_state.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Doctor/Data/repos/doctor_repo.dart';
// استيراد الموديل
import 'package:medi_cloud_app/features/Patient/Patient%20Doctor/Data/models/doctor_model.dart';

class DoctorProfileCubit extends Cubit<DoctorProfileState> {
  final DoctorRepo _repo;
  final DoctorModel doctor; // ضفنا الموديل هنا

  // عدلنا الـ Constructor عشان يستقبل الموديل
  DoctorProfileCubit(this._repo, {required this.doctor, required bool isFollowed}) 
      : super(DoctorFollowStatusChanged(isFollowed: isFollowed));

  Future<void> followDoctor() async {
    emit(DoctorProfileLoading()); 
    try {
      // بنستخدم الـ ID من الموديل اللي جوه الكيوبت نفسه
      await _repo.selectDoctor(doctor.doctorId); 
      emit(DoctorFollowStatusChanged(isFollowed: true));
    } catch (e) {
      emit(DoctorProfileError(message: e.toString()));
    }
  }

  /// Updates the local follow status WITHOUT making an API call.
  /// Use this when the backend action was already performed by another cubit
  /// (e.g., RequestsCubit.sendDoctorRequest already called select_doctor).
  void markAsFollowed() {
    emit(DoctorFollowStatusChanged(isFollowed: true));
  }

  void unfollowDoctor() {
    emit(DoctorFollowStatusChanged(isFollowed: false));
  }
}