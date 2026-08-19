import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Patients/join_requests/data/models/join_request_model.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Patients/join_requests/data/repo/join_requests_repo.dart';

abstract class JoinRequestsState {}

class JoinRequestsInitial extends JoinRequestsState {}

class JoinRequestsLoading extends JoinRequestsState {}

class JoinRequestsSuccess extends JoinRequestsState {
  final List<JoinRequestModel> requests;
  JoinRequestsSuccess(this.requests);
}

class JoinRequestsFailure extends JoinRequestsState {
  final String errMessage;
  JoinRequestsFailure(this.errMessage);
}

class JoinRequestProfileLoading extends JoinRequestsState {}

class JoinRequestProfileSuccess extends JoinRequestsState {
  final DetailedPatientProfile profile;
  JoinRequestProfileSuccess(this.profile);
}

class JoinRequestProfileFailure extends JoinRequestsState {
  final String errMessage;
  JoinRequestProfileFailure(this.errMessage);
}

class ReviewJoinRequestLoading extends JoinRequestsState {}

class ReviewJoinRequestSuccess extends JoinRequestsState {
  final String message;
  ReviewJoinRequestSuccess(this.message);
}

class ReviewJoinRequestFailure extends JoinRequestsState {
  final String errMessage;
  ReviewJoinRequestFailure(this.errMessage);
}

class JoinRequestsCubit extends Cubit<JoinRequestsState> {
  final JoinRequestsRepo repo;
  List<JoinRequestModel> currentRequests = [];

  JoinRequestsCubit(this.repo) : super(JoinRequestsInitial());

  Future<void> getPendingRequests() async {
    emit(JoinRequestsLoading());
    try {
      currentRequests = await repo.fetchPendingRequests();
      emit(JoinRequestsSuccess(currentRequests));
    } catch (e) {
      emit(JoinRequestsFailure(e.toString()));
    }
  }

  Future<void> fetchPatientRequestProfile(String requestId) async {
    emit(JoinRequestProfileLoading());
    try {
      final profile = await repo.fetchPatientRequestProfile(requestId);
      emit(JoinRequestProfileSuccess(profile));
    } catch (e) {
      emit(JoinRequestProfileFailure(e.toString()));
    }
  }

  Future<void> confirmRequest(String requestId) async {
    emit(ReviewJoinRequestLoading());
    try {
      await repo.reviewPatientRequest(
        requestId: requestId,
        decision: 'approved',
      );

      currentRequests.removeWhere((req) => req.requestId == requestId);

      emit(ReviewJoinRequestSuccess('Request approved successfully.'));
      emit(JoinRequestsSuccess(List.from(currentRequests)));
    } catch (e) {
      emit(ReviewJoinRequestFailure(e.toString()));
    }
  }

  Future<void> rejectRequest(String requestId) async {
    emit(ReviewJoinRequestLoading());
    try {
      await repo.reviewPatientRequest(
        requestId: requestId,
        decision: 'rejected',
      );

      currentRequests.removeWhere((req) => req.requestId == requestId);

      emit(ReviewJoinRequestSuccess('Request rejected successfully.'));
      emit(JoinRequestsSuccess(List.from(currentRequests)));
    } catch (e) {
      emit(ReviewJoinRequestFailure(e.toString()));
    }
  }
}
