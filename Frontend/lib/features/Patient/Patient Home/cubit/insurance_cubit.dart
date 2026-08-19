import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Data/models/insurance_benefit_model.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Data/models/insurance_claim_model.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Data/models/insurance_coverage_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
// تأكد من استيراد الموديلات اللي عملناها الخطوة اللي فاتت
// import 'package:medi_cloud_app/features/Patient/Patient Home/data/models/insurance_coverage_model.dart';
// import 'package:medi_cloud_app/features/Patient/Patient Home/data/models/insurance_benefit_model.dart';
// import 'package:medi_cloud_app/features/Patient/Patient Home/data/models/insurance_claim_model.dart';

part 'insurance_state.dart';

class InsuranceCubit extends Cubit<InsuranceState> {
  InsuranceCubit() : super(InsuranceInitial());

  final _supabase = Supabase.instance.client;

  Future<void> fetchInsuranceData() async {
    emit(InsuranceLoading());
    try {
      // 1. جلب التغطية أولاً للتأكد إن المريض عنده تأمين
      final coverageRes = await _supabase.rpc('get_insurance_coverage');

      if (coverageRes['success'] == true &&
          coverageRes['has_insurance'] == true) {
        final coverage = InsuranceCoverageModel.fromJson(
          coverageRes['coverage'],
        );

        // 2. جلب الـ Benefits والـ Claims معاً في نفس الوقت لتسريع الاستجابة
        final results = await Future.wait([
          _supabase.rpc('get_insurance_benefits'),
          _supabase.rpc('get_my_insurance_claims'),
        ]);

        final benefitsRes = results[0];
        final claimsRes = results[1];

        final List<InsuranceBenefitModel> benefits =
            benefitsRes['success'] == true
                ? (benefitsRes['benefits'] as List)
                    .map((e) => InsuranceBenefitModel.fromJson(e))
                    .toList()
                : [];

        final List<InsuranceClaimModel> claims =
            claimsRes['success'] == true
                ? (claimsRes['claims'] as List)
                    .map((e) => InsuranceClaimModel.fromJson(e))
                    .toList()
                : [];

        emit(
          InsuranceSuccess(
            coverage: coverage,
            benefits: benefits,
            claims: claims,
          ),
        );
      } else {
        // المريض ليس لديه تأمين
        emit(InsuranceSuccess(coverage: null, benefits: [], claims: []));
      }
    } catch (e) {
      debugPrint("🔥 Insurance Cubit Error: $e");
      emit(
        InsuranceFailure(
          "Failed to connect to insurance service: ${e.toString()}",
        ),
      );
    }
  }

  // --- تقديم مطالبة جديدة (Function 8: submit_insurance_claim) ---
  Future<void> submitClaim({
    required String procedure,
    required double cost,
  }) async {
    try {
      final res = await _supabase.rpc(
        'submit_insurance_claim',
        params: {'p_procedure_name': procedure, 'p_estimated_cost': cost},
      );

      if (res['success'] == true) {
        // بعد النجاح، بنادي الـ fetch تاني عشان نحدث قائمة الـ claims
        await fetchInsuranceData();
      } else {
        emit(InsuranceFailure(res['error'] ?? 'Failed to submit claim'));
      }
    } catch (e) {
      emit(InsuranceFailure(e.toString()));
    }
  }

  // --- إلغاء مطالبة (Function 9: cancel_insurance_claim) ---
  Future<void> cancelClaim(String claimId) async {
    try {
      final res = await _supabase.rpc(
        'cancel_insurance_claim',
        params: {'p_claim_id': claimId},
      );

      if (res['success'] == true) {
        await fetchInsuranceData();
      }
    } catch (e) {
      emit(InsuranceFailure(e.toString()));
    }
  }
}
