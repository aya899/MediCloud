part of 'hospital_details_cubit.dart';

abstract class HospitalDetailsState {}

class HospitalDetailsInitial extends HospitalDetailsState {}

class HospitalDetailsLoading extends HospitalDetailsState {}

// --- Supabase States ---
class HospitalsLoaded extends HospitalDetailsState {
  final List<HospitalModel> allHospitals;
  final List<HospitalModel> filteredHospitals;
  HospitalsLoaded({required this.allHospitals, required this.filteredHospitals});
}

class DoctorsLoaded extends HospitalDetailsState {
  final List<DoctorModel> allDoctors;
  final List<DoctorModel> filteredDoctors;
  DoctorsLoaded({required this.allDoctors, required this.filteredDoctors});
}

class HospitalJoinSuccess extends HospitalDetailsState {
  final String message;
  HospitalJoinSuccess(this.message);
}

class HospitalDetailsError extends HospitalDetailsState {
  final String message;
  HospitalDetailsError(this.message);
}

// --- Utility States ---
class HospitalDetailsMapError extends HospitalDetailsState {
  final String message;
  HospitalDetailsMapError(this.message);
}