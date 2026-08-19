import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:medi_cloud_app/features/Patient/Patient%20Hospital/Data/models/hospital_model.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Doctor/Data/models/doctor_model.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Hospital/Data/repos/hospital_repo.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Doctor/Data/repos/doctor_repo.dart';

part 'hospital_details_state.dart';

class HospitalDetailsCubit extends Cubit<HospitalDetailsState> {
  final HospitalRepo _hospitalRepo;
  final DoctorRepo _doctorRepo;

  HospitalDetailsCubit(this._hospitalRepo, this._doctorRepo)
    : super(HospitalDetailsInitial());

  // ==========================================
  // 1. SUPABASE DATA FETCHING FUNCTIONS
  // ==========================================

  /// Fetch all available hospitals
  Future<void> getHospitals() async {
    if (!isClosed) emit(HospitalDetailsLoading());
    try {
      final hospitals = await _hospitalRepo.getAvailableHospitals();
      if (!isClosed) emit(HospitalsLoaded(allHospitals: hospitals, filteredHospitals: hospitals));
    } catch (e) {
      if (!isClosed) emit(HospitalDetailsError(e.toString()));
    }
  }

  /// Fetch doctors for a specific hospital
  Future<void> getDoctorsForHospital(String? hospitalId) async {
    if (!isClosed) emit(HospitalDetailsLoading());
    try {
      final doctors = await _doctorRepo.getAvailableDoctors(
        hospitalId: hospitalId,
      );
      if (!isClosed) emit(DoctorsLoaded(allDoctors: doctors, filteredDoctors: doctors));
    } catch (e) {
      if (!isClosed) emit(HospitalDetailsError(e.toString()));
    }
  }

  /// Confirm patient joining/requesting a hospital
  // تم تعديلها لتتوافق مع الـ Logic الجديد (Requests)
  Future<void> confirmJoinHospital(String hospitalId) async {
    if (!isClosed) emit(HospitalDetailsLoading());
    try {
      // 1. بننادي على الريبو وبنستلم الـ Map اللي راجع من الـ SQL
      // في ملف hospital_details_cubit.dart
      final result = await _hospitalRepo.selectHospital(hospitalId);
      // السطر اللي كان فيه الإيرور هيتصلح لوحده بمجرد ما تغير الـ Repo
      String successMessage =
          result['message'] ?? 'Request submitted successfully!';

      if (!isClosed) emit(HospitalJoinSuccess(successMessage));
    } catch (e) {
      // لو الـ SQL رجع success: false، الريبو هيرمي Exception والكيوبت هيمسكه هنا
      if (!isClosed) emit(HospitalDetailsError(e.toString()));
    }
  }

  // ==========================================
  // 2. UTILITY FUNCTIONS
  // ==========================================

  Future<void> openGoogleMaps(String mapUrl) async {
    try {
      final Uri url = Uri.parse(mapUrl);
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        emit(HospitalDetailsMapError('Could not open the map application.'));
      }
    } catch (e) {
      emit(HospitalDetailsMapError('An error occurred while opening the map.'));
    }
  }

  void searchHospitals(String query) {
    if (state is HospitalsLoaded) {
      final currentState = state as HospitalsLoaded;
      final all = currentState.allHospitals;
      
      if (query.trim().isEmpty) {
        emit(HospitalsLoaded(allHospitals: all, filteredHospitals: all));
        return;
      }
      
      final lower = query.toLowerCase();
      final filtered = all.where((h) => h.name.toLowerCase().contains(lower)).toList();
      emit(HospitalsLoaded(allHospitals: all, filteredHospitals: filtered));
    }
  }

  void searchDoctors(String query) {
    if (state is DoctorsLoaded) {
      final currentState = state as DoctorsLoaded;
      final all = currentState.allDoctors;
      
      if (query.trim().isEmpty) {
        emit(DoctorsLoaded(allDoctors: all, filteredDoctors: all));
        return;
      }
      
      final lower = query.toLowerCase();
      final filtered = all.where((d) {
        return d.name.toLowerCase().contains(lower) || 
               d.specialization.toLowerCase().contains(lower);
      }).toList();
      emit(DoctorsLoaded(allDoctors: all, filteredDoctors: filtered));
    }
  }
}
