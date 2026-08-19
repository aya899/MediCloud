import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medi_cloud_app/Core/utils/app_router.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custom_button.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custome_app_bar.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custome_textfield.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Auth/cubit/doctor_auth_cubit.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Auth/data/doctor_auth_repo.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Auth/presentation/views/widgets/title_text.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Auth/presentation/views/widgets/signout_or_signin_row_text.dart';

class DoctorLoginView extends StatefulWidget {
  const DoctorLoginView({super.key});

  @override
  State<DoctorLoginView> createState() => _DoctorLoginViewState();
}

class _DoctorLoginViewState extends State<DoctorLoginView> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => DoctorAuthCubit(DoctorAuthRepo()),
      child: BlocListener<DoctorAuthCubit, DoctorAuthState>(
        listener: (context, state) {
          if (state is DoctorAuthSuccess) {
            // دلوقتي بس نقدر ندخله الـ Home
            GoRouter.of(context).go(AppRouter.kDoctorMainScreen);
          } else if (state is DoctorAuthFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.err), backgroundColor: Colors.red),
            );
          }
        },
        child: Scaffold(
          backgroundColor: kBackgroundColor,
          appBar: const CustomAuthAppBar(
            title: "Sign In",
            titleColor: kDoctorPrimaryColor,
          ),
          body: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 61),
              child: Form(
                key: formKey,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const TitleText(
                      text: "Welcome",
                      color: kDoctorPrimaryColor,
                    ),
                    const SizedBox(height: 84),

                    // Email Field
                    CustomLabeledTextField(
                      controller: emailController,
                      label: "Email or Mobile Number",
                      labelColor: kDoctorPrimaryColor,
                      hintText: "doctor@hospital.com",
                      hintColor: kDoctorPrimaryColor.withOpacity(0.6),
                      textColor: kDoctorPrimaryColor,
                      keyboardType: TextInputType.emailAddress,
                      fillColor: kDoctorTextFieldFillColor,
                      validator: (val) {
                        if (val == null || val.isEmpty)
                          return "Enter your email";
                        if (!val.contains('@')) {
                          return 'Enter a valid email address';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 18),

                    // Password Field
                    CustomLabeledTextField(
                      controller: passwordController,
                      label: "Password",
                      labelColor: kDoctorPrimaryColor,
                      hintText: "************",
                      hintColor: kDoctorPrimaryColor.withOpacity(0.6),
                      textColor: kDoctorPrimaryColor,
                      obscureIconColor: kDoctorPrimaryColor,
                      isPassword: true,
                      fillColor: kDoctorTextFieldFillColor,
                      validator: (val) {
                        if (val == null || val.isEmpty) {
                          return "Enter your password";
                        }
                        if (val.length < 8) {
                          return "Password must be at least 8 characters";
                        }
                        return null;
                      },
                    ),

                    // const ForgetPasswordText(color: kDoctorPrimaryColor),
                    const SizedBox(height: 100),

                    // Login Button
                    Center(
                      child: BlocBuilder<DoctorAuthCubit, DoctorAuthState>(
                        builder: (context, state) {
                          if (state is DoctorAuthLoading) {
                            return const CircularProgressIndicator(
                              color: kDoctorPrimaryColor,
                            );
                          }
                          return CustomButton(
                            text: "Log In",
                            backgroundColor: kDoctorPrimaryColor,
                            onPressed: () {
                              if (formKey.currentState!.validate()) {
                                context.read<DoctorAuthCubit>().loginDoctor(
                                  email: emailController.text.trim(),
                                  password: passwordController.text.trim(),
                                );
                              }
                            },
                            width: 190,
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 26),

                    // Sign Up Row
                    SignUpOrSignInRowText(
                      text: "Don't have an account?",
                      actionText: "Sign Up",
                      actionTextColor: kDoctorPrimaryColor,
                      onTap: () {
                        GoRouter.of(context).push(AppRouter.kDoctorSignUpView);
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
