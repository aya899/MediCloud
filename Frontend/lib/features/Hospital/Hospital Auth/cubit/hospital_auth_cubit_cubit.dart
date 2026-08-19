import 'package:bloc/bloc.dart';
import 'package:flutter/widgets.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Auth/data/hospital_auth_model.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Auth/data/hospital_auth_repo.dart';
import 'package:meta/meta.dart';

part 'hospital_auth_cubit_state.dart';

class HospitalAuthCubit extends Cubit<HospitalAuthState> {
  final HospitalAuthRepo hospitalRepo;
  HospitalAuthCubit(this.hospitalRepo) : super(HospitalAuthInitial());

  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  Future<void> login() async {
    emit(HospitalAuthLoading());
    try {
      final hospital = await hospitalRepo.loginHospital(
        email: emailController.text.trim(),
        password: passwordController.text,
      );
      emit(HospitalAuthSuccess(hospital));
    } catch (e) {
      emit(HospitalAuthFailure(e.toString()));
    }
  }
}