import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:medi_cloud_app/Core/utils/user_roles.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:meta/meta.dart';

part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit() : super(AuthInitial());

  final _supabase = Supabase.instance.client;
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  void selectRole(UserRole role) {
    emit(RoleSelected(role: role));
  }

  Future<void> login({required String email, required String password}) async {
    emit(AuthLoading());
    try {
      final response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.user != null) {
        final String? roleSlug =
            response.user!.userMetadata?['role']?.toString().toLowerCase();

        print("DEBUG: User Role from Metadata: $roleSlug");

        UserRole finalRole;

        // المنطق الذكي لتحديد الصلاحية
        if (roleSlug == 'doctor') {
          finalRole = UserRole.doctor;
        } else if (roleSlug == 'hospital') {
          finalRole = UserRole.hospital;
        } else if (roleSlug == 'manager') {
          // ✅ إضافة فحص المدير
          finalRole = UserRole.manager;
        } else {
          finalRole = UserRole.patient;
        }

        emit(AuthSuccess(role: finalRole));
      }
    } catch (e) {
      emit(
        AuthFailure(errMessage: e.toString().replaceFirst("Exception: ", "")),
      );
    }
  }

  @override
  Future<void> close() {
    emailController.dispose();
    passwordController.dispose();
    return super.close();
  }
}