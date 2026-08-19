import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Lap/data/data_model/hospital_patient_model.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Lap/data/repo/hospital_lab_repo.dart';

abstract class HospitalPatientsState {}

class HospitalPatientsInitial extends HospitalPatientsState {}
class HospitalPatientsLoading extends HospitalPatientsState {}
class HospitalPatientsSuccess extends HospitalPatientsState {
  final List<HospitalPatientModel> patients;
  HospitalPatientsSuccess(this.patients);
}
class HospitalPatientsFailure extends HospitalPatientsState {
  final String errMessage;
  HospitalPatientsFailure(this.errMessage);
}

class HospitalPatientsCubit extends Cubit<HospitalPatientsState> {
  final HospitalLabRepo hospitalLabRepo;

  HospitalPatientsCubit(this.hospitalLabRepo) : super(HospitalPatientsInitial());

  Future<void> fetchPatients({String? search}) async {
    emit(HospitalPatientsLoading());
    try {
      final patients = await hospitalLabRepo.fetchHospitalPatients(search: search);
      emit(HospitalPatientsSuccess(patients));
    } catch (e) {
      emit(HospitalPatientsFailure(e.toString()));
    }
  }
}
