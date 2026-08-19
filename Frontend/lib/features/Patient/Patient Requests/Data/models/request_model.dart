import 'package:medi_cloud_app/features/Patient/Patient%20Doctor/Data/models/doctor_model.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Hospital/Data/models/hospital_model.dart';

class PatientRequestModel {
  final String requestId;
  final String patientId;
  final String status;
  final DateTime createdAt;
  final HospitalModel? hospital;
  final DoctorModel? doctor;

  PatientRequestModel({
    required this.requestId,
    required this.patientId,
    required this.status,
    required this.createdAt,
    this.hospital,
    this.doctor,
  });

  factory PatientRequestModel.fromJson(Map<String, dynamic> json) {
    // 1. التعامل الذكي مع بيانات المستشفى (سواء رجعت List أو Map)
    var hospitalData = json['hospitals'] ?? json['hospital'];
    HospitalModel? parsedHospital;
    
    if (hospitalData != null) {
      if (hospitalData is List && hospitalData.isNotEmpty) {
        parsedHospital = HospitalModel.fromJson(hospitalData[0]); // لو راجعة لستة
      } else if (hospitalData is Map<String, dynamic>) {
        parsedHospital = HospitalModel.fromJson(hospitalData); // لو راجعة ماب
      }
    }

    // 2. التعامل الذكي مع بيانات الدكتور
    var doctorData = json['doctors'] ?? json['doctor'];
    DoctorModel? parsedDoctor;
    
    if (doctorData != null) {
      if (doctorData is List && doctorData.isNotEmpty) {
        parsedDoctor = DoctorModel.fromJson(doctorData[0]);
      } else if (doctorData is Map<String, dynamic>) {
        parsedDoctor = DoctorModel.fromJson(doctorData);
      }
    }

    return PatientRequestModel(
      requestId: json['request_id'] ?? '',
      patientId: json['patient_id'] ?? '',
      status: json['status'] ?? 'pending',
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at']) 
          : DateTime.now(),
      hospital: parsedHospital,
      doctor: parsedDoctor,
    );
  }
}