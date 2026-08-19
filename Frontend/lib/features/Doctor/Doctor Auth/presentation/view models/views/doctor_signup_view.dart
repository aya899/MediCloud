import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medi_cloud_app/Core/utils/app_router.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custome_app_bar.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Auth/cubit/doctor_auth_cubit.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Auth/data/doctor_auth_repo.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Auth/presentation/view%20models/views/widgets/doctor_step1_account_details.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Auth/presentation/view%20models/views/widgets/doctor_step2_personal_details.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Auth/presentation/view%20models/views/widgets/doctor_step3_work_details.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Auth/presentation/views/widgets/custome_signup_stepper.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Auth/presentation/views/widgets/success_registration_view.dart';
// TODO: Import DoctorStep2 and DoctorStep3 when they are created
// import 'widgets/doctor_step2_details.dart';
// import 'widgets/doctor_step3_details.dart';

class DoctorSignUpView extends StatefulWidget {
  const DoctorSignUpView({super.key});

  @override
  State<DoctorSignUpView> createState() => _DoctorSignUpViewState();
}

class _DoctorSignUpViewState extends State<DoctorSignUpView> {
  final PageController _pageController = PageController();
  int _currentStep = 1;
  final int _totalSteps = 3; // Doctor sign up has 3 steps

  void nextStep() {
    // 3 steps + 1 success screen = 4 total pages
    if (_currentStep <= _totalSteps) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    }
  }

  void previousStep() {
    // لو ينفع يرجع (يعني جاي من الـ Role Selection) بنعمل pop
    // الـ pop هي اللي بتمسح الـ StatefulWidget والـ GlobalKey بتاعه من الذاكرة
    if (GoRouter.of(context).canPop()) {
      GoRouter.of(context).pop();
    } else {
      // لو دخل مباشرة بـ Link مثلاً، بنوديه للوجن الموحد
      GoRouter.of(context).go(AppRouter.kPatientLoginView);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => DoctorAuthCubit(DoctorAuthRepo()),
      child: Scaffold(
        backgroundColor: kBackgroundColor,
        appBar: CustomAuthAppBar(
          title: "Sign Up",
          titleColor: kDoctorPrimaryColor,
          onBack: previousStep,
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
              child: CustomeSignupStepper(
                currentStep: _currentStep,
                totalSteps: _totalSteps,
                activeColor: kDoctorPrimaryColor,
                // Let inactive steps be the default style or define a doctor specific one if needed
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (index) {
                  setState(() {
                    _currentStep = index + 1;
                  });
                },
                children: [
                  DoctorStep1AccountDetails(onNext: nextStep),

                  DoctorStep2PersonalDetails(onNext: nextStep),

                  DoctorStep3WorkDetails(onNext: nextStep),

                  // Shared success view but customized for doctor
                  SuccessRegistrationView(
                    buttonColor: kDoctorPrimaryColor,
                    onLoginTap: () {
                      // Navigate to Doctor Login screen
                      GoRouter.of(context).go(AppRouter.kDoctorAuthView);
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
