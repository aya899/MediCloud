import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custome_app_bar.dart';
import 'package:medi_cloud_app/constant.dart';
// ✅ استيراد الكيوبيت العام
import 'package:medi_cloud_app/features/Auth/auth_cubit/auth_cubit.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Auth/presentation/views/widgets/go_to_sign_up_row.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Auth/presentation/views/widgets/login_input_fields.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Auth/presentation/views/widgets/login_submit_button.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Auth/presentation/views/widgets/title_text.dart';

class PatientLoginView extends StatefulWidget {
  const PatientLoginView({super.key});

  @override
  State<PatientLoginView> createState() => _PatientLoginViewState();
}

class _PatientLoginViewState extends State<PatientLoginView> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    // ✅ هنا بنسحب الـ AuthCubit العام اللي متعرف في الـ MultiBlocProvider في الـ main
    final authCubit = context.read<AuthCubit>();

    return Scaffold(
      backgroundColor: kBackgroundColor,
      appBar: const CustomAuthAppBar(title: "Log In", showBackButton: false),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 61),
          child: Form(
            key: formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const TitleText(text: "Welcome"),
                const SizedBox(height: 84),

                // 1. حقول الإدخال (Email & Password)
                // ✅ اتأكد إن الـ LoginInputFields جواها بتاخد الـ AuthCubit
                LoginInputFields(authCubit: authCubit),

                // const ForgetPasswordText(),
                const SizedBox(height: 100),

                // 2. زرار الدخول الذكي
                // ✅ بعتنا الـ authCubit العام للزرار
                LoginSubmitButton(formKey: formKey, authCubit: authCubit),

                const SizedBox(height: 26),

                const GoToSignUpRow(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
