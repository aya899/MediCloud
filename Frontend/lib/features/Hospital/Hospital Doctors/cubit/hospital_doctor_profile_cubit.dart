import 'package:bloc/bloc.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Doctors/presentation/view%20model/hospital_doctor_profile_model.dart';
import 'package:meta/meta.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'hospital_doctor_profile_state.dart';

class HospitalDoctorProfileCubit extends Cubit<HospitalDoctorProfileState> {
  HospitalDoctorProfileCubit() : super(HospitalDoctorProfileInitial());

  final _supabase = Supabase.instance.client;

  Future<void> fetchDoctorProfile({required String doctorId}) async {
    emit(HospitalDoctorProfileLoading());
    try {
      // مناداة الـ RPC اللي إنت عامله في الـ SQL
      final response = await _supabase.rpc(
        'get_hospital_doctor_profile',
        params: {'p_doctor_id': doctorId},
      );

      if (response['success'] == true) {
        // تحويل الـ JSON اللي راجع من Supabase للـ Model بتاعنا
        final profile = HospitalDoctorProfileModel.fromJson(
          response['doctor'] as Map<String, dynamic>,
        );

        if (!isClosed) {
          emit(HospitalDoctorProfileSuccess(profile));
        }
      } else {
        if (!isClosed) {
          emit(
            HospitalDoctorProfileFailure(
              response['error'] ?? "Failed to load doctor profile",
            ),
          );
        }
      }
    } catch (e) {
      print("❌ Error fetching doctor profile: $e");
      if (!isClosed) {
        emit(HospitalDoctorProfileFailure(e.toString()));
      }
    }
  }
}
