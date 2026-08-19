import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/insurance_claim_model.dart';
import '../../data/repos/hospital_insurance_repo.dart';

part 'hospital_insurance_state.dart';

class HospitalInsuranceCubit extends Cubit<HospitalInsuranceState> {
  final HospitalInsuranceRepo _repo;
  String _currentStatus = 'pending';

  HospitalInsuranceCubit(this._repo) : super(HospitalInsuranceInitial());

  Future<void> getClaims(String status) async {
    _currentStatus = status;
    emit(HospitalInsuranceLoading());
    try {
      final result = await _repo.fetchClaims(
        status: status == 'all' ? null : status,
      );
      emit(HospitalInsuranceSuccess(
        result['claims'] as List<InsuranceClaimModel>,
        total: result['total'] as int?,
        summary: result['summary'] as Map<String, dynamic>?,
      ));
    } catch (e) {
      emit(HospitalInsuranceFailure(e.toString()));
    }
  }

  Future<void> submitReview({
    required String claimId,
    required String decision,
    String? reason,
  }) async {
    emit(HospitalInsuranceActionLoading());
    try {
      await _repo.reviewClaim(
        claimId: claimId,
        decision: decision,
        reason: reason,
      );
      // Refresh the current list after success
      await getClaims(_currentStatus);
    } catch (e) {
      emit(HospitalInsuranceFailure(e.toString()));
    }
  }
}
