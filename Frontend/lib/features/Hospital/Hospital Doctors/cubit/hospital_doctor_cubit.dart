import 'package:bloc/bloc.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Doctors/presentation/view%20model/hospitla_doctor_model.dart';
import 'package:meta/meta.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
// تأكد من عمل import للموديل اللي كريتناه (HospitalDoctorModel)

part 'hospital_doctor_state.dart';

class HospitalDoctorCubit extends Cubit<HospitalDoctorState> {
  HospitalDoctorCubit() : super(HospitalDoctorInitial());

  final _supabase = Supabase.instance.client;

  Future<void> fetchHospitalDoctors({String? search}) async {
    emit(HospitalDoctorLoading());
    try {
      // نداء الـ Database Function
      final response = await _supabase.rpc(
        'get_hospital_doctors',
        params: {
          'p_search': search, // لو بتبحث عن دكتور معين
          'p_limit': 20,
          'p_offset': 0,
        },
      );

      // الـ RPC بيرجع الرد في Map وجواها كي اسمه 'doctors'
      final List<dynamic> data = response['doctors'] as List<dynamic>;

      // تحويل الـ JSON لموديلات
      final doctors =
          data.map((json) => HospitalDoctorModel.fromJson(json)).toList();

      emit(HospitalDoctorSuccess(doctors));
    } catch (e) {
      emit(HospitalDoctorFailure(e.toString()));
    }
  }
}
