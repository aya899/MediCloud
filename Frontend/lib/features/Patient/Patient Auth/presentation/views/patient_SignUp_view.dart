import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custome_app_bar.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Auth/cubit/patient_auth_cubit.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Auth/data/repo/patient_auth_repo.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Auth/presentation/views/widgets/step3_body_measurments.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Auth/presentation/views/widgets/success_registration_view.dart';
import 'widgets/custome_signup_stepper.dart';
import 'widgets/step1_account_details.dart';
import 'widgets/step2_personal_details.dart';

class PatientSignupView extends StatefulWidget {
  const PatientSignupView({super.key});

  @override
  State<PatientSignupView> createState() => _PatientSignupViewState();
}

class _PatientSignupViewState extends State<PatientSignupView> {
  final PageController _pageController = PageController();
  int _currentStep = 1;

  void nextStep() {
    if (_currentStep < 4) {
      // 3 خطوات محتوى + صفحة النجاح
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    }
  }

  void previousStep() {
    if (_currentStep > 1) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => PatientAuthCubit(PatientAuthRepo()),
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: CustomAuthAppBar(title: "Sign Up", onBack: previousStep),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
              child: CustomeSignupStepper(
                currentStep: _currentStep,
                totalSteps: 3,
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
                  Step1AccountDetails(onNext: nextStep),
                  Step2PersonalDetails(onNext: nextStep),
                  Step3BodyMeasurements(onNext: nextStep),
                  const SuccessRegistrationView(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}