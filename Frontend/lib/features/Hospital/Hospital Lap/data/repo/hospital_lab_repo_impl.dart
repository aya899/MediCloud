import 'dart:developer';
import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Lap/data/data_model/hospital_patient_model.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Lap/data/data_model/lab_test_type_model.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Lap/data/repo/hospital_lab_repo.dart';

class HospitalLabRepoImpl implements HospitalLabRepo {
  final _supabase = Supabase.instance.client;

  @override
  Future<List<HospitalPatientModel>> fetchHospitalPatients({String? search, int? limit, int? offset}) async {
    try {
      final response = await _supabase.rpc('get_hospital_patients', params: {
        'p_search': search ?? '',
        'p_limit': limit ?? 50,
        'p_offset': offset ?? 0,
      });

      // Based on spec: returns JSON { "patients": [ ... ] }
      if (response != null && response['patients'] != null) {
        final List<dynamic> data = response['patients'] as List<dynamic>;
        return data.map((json) => HospitalPatientModel.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      throw Exception('Failed to fetch hospital patients: $e');
    }
  }

  @override
  Future<List<LabTestTypeModel>> fetchLabTestTypes() async {
    try {
      final response = await _supabase.rpc('get_lab_test_types');

      if (response != null && response['success'] == true && response['types'] != null) {
        final List<dynamic> data = response['types'] as List<dynamic>;
        return data.map((json) => LabTestTypeModel.fromJson(json as Map<String, dynamic>)).toList();
      }
      return [];
    } catch (e) {
      throw Exception('Failed to fetch lab test types: $e');
    }
  }

  @override
  Future<void> uploadLabResult({
    required String patientId,
    required int testTypeId,
    required File pdfFile,
  }) async {
    const String bucketName = 'lab-result-pdfs';

    try {
      // 1. Pre-Checks
      log('Step 0: Performing pre-upload checks...');
      final user = _supabase.auth.currentUser;
      if (user == null) {
        log('Error: User is not authenticated.');
        throw Exception('Authentication required for uploading reports.');
      }
      log('Check: User authenticated (ID: ${user.id}).');

      if (!await pdfFile.exists()) {
        log('Error: File does not exist at path: ${pdfFile.path}');
        throw Exception('The selected PDF file could not be found locally.');
      }
      log('Check: File exists and is readable.');

      final fileName = '${DateTime.now().millisecondsSinceEpoch}.pdf';
      final path = '${user.id}/$patientId/$fileName';
      log('Step 1: Initiating upload to Supabase Storage. Bucket: $bucketName, Path: $path');

      // 2. Storage Upload
      try {
        await _supabase.storage.from(bucketName).upload(
              path,
              pdfFile,
              fileOptions: const FileOptions(cacheControl: '3600', upsert: false),
            );
        log('Step 2: Storage upload completed successfully.');
      } on StorageException catch (se) {
        log('Critical Error (Storage): ${se.message}');
        // HARD FAIL: If storage fails, we stop here.
        throw Exception('Supabase Storage Error: ${se.message}');
      }

      // 3. Generating URL
      log('Step 3: Generating public URL for the uploaded file...');
      final String publicUrl = _supabase.storage.from(bucketName).getPublicUrl(path);
      log('Result: URL generated -> $publicUrl');

      // 4. Calling RPC
      log('Step 4: Calling add_lab_result RPC to save record to database...');
      try {
        await _supabase.rpc('add_lab_result', params: {
          'p_patient_id': patientId,
          'p_test_type_id': testTypeId,
          'p_pdf_url': publicUrl,
        });
        log('Step 5: RPC call successful. Lab result recorded.');
      } on PostgrestException catch (pe) {
        log('Critical Error (Database): ${pe.message} (Detail: ${pe.details})');
        throw Exception('Database Error: ${pe.message}');
      }
    } catch (e) {
      log('Upload cancelled or failed due to: $e');
      rethrow; // Re-throw to be caught by the UI/Cubit
    }
  }
}
