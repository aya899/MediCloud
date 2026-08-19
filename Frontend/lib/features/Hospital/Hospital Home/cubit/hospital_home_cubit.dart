import 'package:flutter_bloc/flutter_bloc.dart';

part 'hospital_home_state.dart';

class HospitalHomeCubit extends Cubit<HospitalHomeState> {
  HospitalHomeCubit() : super(HospitalHomeInitial());

  void loadData() {
    emit(HospitalHomeLoading());

    // Dummy data (replace with real API calls later)
    final labResults = [
      LabResultModel(
        patientName: 'Ahmed Mohamed',
        testType: 'Complete Blood Count',
        date: '2026-03-20',
      ),
      LabResultModel(
        patientName: 'Sara Ali',
        testType: 'Lipid Panel',
        date: '2026-03-19',
      ),
      LabResultModel(
        patientName: 'Omar Hassan',
        testType: 'Thyroid Function',
        date: '2026-03-18',
      ),
    ];

    final joiningRequests = [
      JoiningRequestModel(
        patientName: 'Youssef Khalid',
        requestDate: '2026-03-21',
        status: 'Pending',
      ),
      JoiningRequestModel(
        patientName: 'Nour Ibrahim',
        requestDate: '2026-03-20',
        status: 'Pending',
      ),
    ];

    final medicalReports = [
      MedicalReportModel(
        patientName: 'Ahmed Mohamed',
        reportType: 'Hospital Stay Summary',
        requestDate: '2026-03-21',
      ),
      MedicalReportModel(
        patientName: 'Fatma Gamal',
        reportType: 'Surgery Report',
        requestDate: '2026-03-19',
      ),
    ];

    emit(
      HospitalHomeLoaded(
        labResults: labResults,
        joiningRequests: joiningRequests,
        medicalReports: medicalReports,
      ),
    );
  }
}
