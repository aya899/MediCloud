
import 'package:medi_cloud_app/features/Patient/Patient%20Requests/Data/models/request_model.dart';

abstract class RequestsState {}

class RequestsInitial extends RequestsState {}

class RequestsLoading extends RequestsState {}

class RequestsLoaded extends RequestsState {
  final List<PatientRequestModel> hospitalRequests;
  final List<PatientRequestModel> doctorRequests;

  RequestsLoaded({
    required this.hospitalRequests, 
    required this.doctorRequests,
  });
}

class RequestsError extends RequestsState {
  final String message;
  RequestsError(this.message);
}

class RequestCancelLoading extends RequestsState {
  final List<PatientRequestModel> hospitalRequests;
  final List<PatientRequestModel> doctorRequests;

  RequestCancelLoading({
    required this.hospitalRequests, 
    required this.doctorRequests,
  });
}

class RequestCancelSuccess extends RequestsState {
  final String message;
  RequestCancelSuccess(this.message);
}

class RequestSendSuccess extends RequestsState {
  final String message;
  RequestSendSuccess(this.message);
}