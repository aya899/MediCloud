import 'dart:io';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Lap/data/data_model/hospital_patient_model.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Lap/data/data_model/lab_test_type_model.dart';

abstract class HospitalLabRepo {
  Future<List<HospitalPatientModel>> fetchHospitalPatients({String? search, int? limit, int? offset});
  Future<List<LabTestTypeModel>> fetchLabTestTypes();
  Future<void> uploadLabResult({required String patientId, required int testTypeId, required File pdfFile});
}
