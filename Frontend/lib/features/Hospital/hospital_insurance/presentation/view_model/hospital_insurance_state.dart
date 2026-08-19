part of 'hospital_insurance_cubit.dart';

abstract class HospitalInsuranceState {}

class HospitalInsuranceInitial extends HospitalInsuranceState {}

class HospitalInsuranceLoading extends HospitalInsuranceState {}

class HospitalInsuranceSuccess extends HospitalInsuranceState {
  final List<InsuranceClaimModel> claims;
  final int? total;
  final Map<String, dynamic>? summary;

  HospitalInsuranceSuccess(this.claims, {this.total, this.summary});
}

class HospitalInsuranceFailure extends HospitalInsuranceState {
  final String error;
  HospitalInsuranceFailure(this.error);
}

class HospitalInsuranceActionLoading extends HospitalInsuranceState {}
