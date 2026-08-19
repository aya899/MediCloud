import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Lap/data/data_model/lab_test_type_model.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Lap/data/repo/hospital_lab_repo.dart';

abstract class UploadLabResultState {}

class UploadLabResultInitial extends UploadLabResultState {}

class LabTestTypesLoading extends UploadLabResultState {}
class LabTestTypesLoaded extends UploadLabResultState {
  final List<LabTestTypeModel> testTypes;
  LabTestTypesLoaded(this.testTypes);
}

class FilePicked extends UploadLabResultState {
  final File file;
  final String fileName;
  FilePicked(this.file, this.fileName);
}

class UploadingResult extends UploadLabResultState {}
class UploadSuccess extends UploadLabResultState {}
class UploadFailure extends UploadLabResultState {
  final String errMessage;
  UploadFailure(this.errMessage);
}

class UploadLabResultCubit extends Cubit<UploadLabResultState> {
  final HospitalLabRepo hospitalLabRepo;
  File? selectedFile;
  String? selectedFileName;
  List<LabTestTypeModel> testTypes = [];

  UploadLabResultCubit(this.hospitalLabRepo) : super(UploadLabResultInitial());

  Future<void> fetchTestTypes() async {
    emit(LabTestTypesLoading());
    try {
      testTypes = await hospitalLabRepo.fetchLabTestTypes();
      emit(LabTestTypesLoaded(testTypes));
    } catch (e) {
      emit(UploadFailure(e.toString()));
    }
  }

  Future<void> pickPDF() async {
    try {
      FilePickerResult? result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );

      if (result != null && result.files.single.path != null) {
        selectedFile = File(result.files.single.path!);
        selectedFileName = result.files.single.name;
        emit(FilePicked(selectedFile!, selectedFileName!));
      }
    } catch (e) {
      emit(UploadFailure('Error picking file: $e'));
    }
  }

  Future<void> uploadResult({
    required String patientId,
    required LabTestTypeModel? testType,
  }) async {
    if (selectedFile == null) {
      emit(UploadFailure('Please select a PDF file first.'));
      return;
    }
    if (testType == null) {
      emit(UploadFailure('Please select a test type.'));
      return;
    }

    emit(UploadingResult());
    try {
      await hospitalLabRepo.uploadLabResult(
        patientId: patientId,
        testTypeId: testType.id,
        pdfFile: selectedFile!,
      );
      emit(UploadSuccess());
    } catch (e) {
      emit(UploadFailure(e.toString()));
    }
  }
}
