import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medi_cloud_app/Core/utils/app_router.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custom_button.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custome_app_bar.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custome_textfield.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Auth/cubit/hospital_auth_cubit_cubit.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Auth/data/hospital_auth_repo.dart';
// تأكد من صحة مسارات الـ Cubit والـ Repo عندك

import 'package:medi_cloud_app/features/Patient/Patient%20Auth/presentation/views/widgets/forget_password_text.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Auth/presentation/views/widgets/title_text.dart';

class HospitalLoginView extends StatelessWidget {
  const HospitalLoginView({super.key});

  // الـ Key الخاص بالـ Form للتحقق من الحقول

  @override
  Widget build(BuildContext context) {
    final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
    return BlocProvider(
      // إنشاء الكيوبيت وتوفيره للشاشة
      create: (context) => HospitalAuthCubit(HospitalAuthRepo()),
      child: Builder(
        builder: (context) {
          // سحب نسخة من الكيوبيت باستخدام الـ context الجديد الخاص بالـ Builder
          final cubit = context.read<HospitalAuthCubit>();

          return Scaffold(
            backgroundColor: kBackgroundColor,
            appBar: const CustomAuthAppBar(
              title: "Hospital Sign In",
              titleColor: kDoctorPrimaryColor,
            ),
            body: BlocConsumer<HospitalAuthCubit, HospitalAuthState>(
              listener: (context, state) {
                if (state is HospitalAuthSuccess) {
                  // عند النجاح نتوجه للشاشة الرئيسية للمستشفى
                  GoRouter.of(context).go(AppRouter.kHospitalMainScreenView);
                } else if (state is HospitalAuthFailure) {
                  // عند الفشل نظهر رسالة الخطأ
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.errMessage),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
              builder: (context, state) {
                return SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 30,
                      vertical: 61,
                    ),
                    child: Form(
                      key: _formKey,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const TitleText(
                            text: "Welcome",
                            color: kDoctorPrimaryColor,
                          ),
                          const SizedBox(height: 84),

                          // حقل البريد الإلكتروني للمستشفى
                          CustomLabeledTextField(
                            controller: cubit.emailController,
                            label: "Hospital Email / Auth ID",
                            labelColor: const Color(0xff0d1b33),
                            hintText: "info@hospital.com",
                            hintColor: kDoctorPrimaryColor.withOpacity(0.6),
                            textColor: kDoctorPrimaryColor,
                            keyboardType: TextInputType.emailAddress,
                            fillColor: kDoctorTextFieldFillColor,
                            validator: (val) {
                              if (val == null || val.isEmpty)
                                return "Enter hospital email";
                              if (!val.contains('@'))
                                return 'Enter a valid email address';
                              return null;
                            },
                          ),
                          const SizedBox(height: 18),

                          // حقل كلمة المرور
                          CustomLabeledTextField(
                            controller: cubit.passwordController,
                            label: "Password",
                            labelColor: const Color(0xff0d1b33),
                            hintText: "************",
                            hintColor: kDoctorPrimaryColor.withOpacity(0.6),
                            textColor: kDoctorPrimaryColor,
                            obscureIconColor: kDoctorPrimaryColor,
                            isPassword: true,
                            fillColor: kDoctorTextFieldFillColor,
                            validator: (val) {
                              if (val == null || val.isEmpty)
                                return "Enter password";
                              if (val.length < 6) return "Password too short";
                              return null;
                            },
                          ),

                          const ForgetPasswordText(color: kDoctorPrimaryColor),

                          const SizedBox(height: 100),

                          // زر تسجيل الدخول مع حالة التحميل
                          Center(
                            child:
                                (state is HospitalAuthLoading)
                                    ? const CircularProgressIndicator(
                                      color: kDoctorPrimaryColor,
                                    )
                                    : CustomButton(
                                      text: "Sign In",
                                      backgroundColor: kDoctorPrimaryColor,
                                      onPressed: () {
                                        if (_formKey.currentState!.validate()) {
                                          cubit.login();
                                        }
                                      },
                                      width: 190,
                                    ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
