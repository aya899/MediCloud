import 'dart:developer';
import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'qr_validation_cubit_state.dart';

class QrValidationCubit extends Cubit<QrValidationState> {
  QrValidationCubit() : super(QrValidationInitial());

  final _supabase = Supabase.instance.client;

  Future<void> validateToken(String shareId, String token) async {
    emit(QrValidationLoading());
    try {
      log("📡 Validating Token for share: $shareId");

      final response = await _supabase.rpc(
        'validate_share_token',
        params: {'p_share_id': shareId, 'p_raw_token': token},
      );

      if (response['success'] == true) {
        log("✅ Validation Success!");
        emit(QrValidationSuccess(shareId));
      } else {
        log("❌ Validation Failed: ${response['message']}");
        emit(QrValidationFailure(response['message'] ?? 'Validation failed'));
      }
    } catch (e) {
      log("🔥 Error in validation: $e");
      emit(QrValidationFailure(e.toString()));
    }
  }
}
