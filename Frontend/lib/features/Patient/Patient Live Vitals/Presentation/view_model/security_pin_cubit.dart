import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Live%20Vitals/Data/repos/security_pin_repo.dart';

part 'security_pin_state.dart';

class SecurityPinCubit extends Cubit<SecurityPinState> {
  final SecurityPinRepo _repo;

  SecurityPinCubit(this._repo) : super(SecurityPinInitial());

  Future<void> generatePin() async {
    emit(SecurityPinLoading());
    try {
      final response = await _repo.generateSecurityPin();
      
      if (response['success'] == true && response['pin'] != null) {
        final pin = response['pin'] as String;
        final expiresAtStr = response['expires_at'] as String;
        final expiresAt = DateTime.parse(expiresAtStr);
        emit(SecurityPinSuccess(pin, expiresAt));
      } else {
        emit(SecurityPinError("Failed to generate PIN. Please try again."));
      }
    } catch (e) {
      emit(SecurityPinError(e.toString()));
    }
  }
}
