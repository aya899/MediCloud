part of 'insurance_cubit.dart';

@immutable
abstract class InsuranceState {}

class InsuranceInitial extends InsuranceState {}

class InsuranceLoading extends InsuranceState {}

class InsuranceSuccess extends InsuranceState {
  final InsuranceCoverageModel? coverage; // بيانات شركة التأمين ورقم الكارت
  final List<InsuranceBenefitModel> benefits; // الخدمات المتاحة
  final List<InsuranceClaimModel> claims; // تاريخ المطالبات

  InsuranceSuccess({
    this.coverage,
    this.benefits = const [],
    this.claims = const [],
  });
}

class InsuranceFailure extends InsuranceState {
  final String errMessage;
  InsuranceFailure(this.errMessage);
}

// State إضافية عشان لما المريض يبعت Claim جديد بنجاح
class InsuranceClaimSubmitted extends InsuranceState {}
