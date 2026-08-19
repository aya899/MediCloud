import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medi_cloud_app/Core/utils/app_router.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custom_button.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custome_inner_app_bar.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Patients/Presentation/view_model/patient_access_cubit.dart';

class PatientDoctorInsightVerifyPinView extends StatefulWidget {
  final String patientId;
  const PatientDoctorInsightVerifyPinView({super.key, required this.patientId});

  @override
  State<PatientDoctorInsightVerifyPinView> createState() =>
      _PatientDoctorInsightVerifyPinViewState();
}

class _PatientDoctorInsightVerifyPinViewState
    extends State<PatientDoctorInsightVerifyPinView> {
  final List<TextEditingController> _controllers =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());

  String? _errorMessage;
  int? _remainingAttempts;
  bool _isLocked = false;

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  String get _enteredPin =>
      _controllers.map((c) => c.text).join();

  void _clearFields() {
    for (final c in _controllers) {
      c.clear();
    }
    if (_focusNodes.isNotEmpty) {
      _focusNodes[0].requestFocus();
    }
  }

  void _onVerify() {
    final pin = _enteredPin;
    if (pin.length < 6) {
      setState(() {
        _errorMessage = 'Please enter all 6 digits';
      });
      return;
    }
    context.read<PatientAccessCubit>().verifyPin(widget.patientId, pin);
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<PatientAccessCubit, PatientAccessState>(
      listener: (context, state) {
        if (state is PinSuccess) {
          context.pushReplacement(
            AppRouter.kPatientDoctorInsightMainView,
            extra: widget.patientId,
          );
        } else if (state is PinFailed) {
          setState(() {
            _errorMessage = state.error;
            _remainingAttempts = state.remainingAttempts;
            _isLocked = false;
          });
          _clearFields();
        } else if (state is PinLocked) {
          setState(() {
            _isLocked = true;
            _errorMessage =
                'Too many failed attempts. Please try again in 15 minutes.';
            _remainingAttempts = 0;
          });
        } else if (state is AccessError) {
          setState(() {
            _errorMessage = state.errMessage;
          });
        }
      },
      child: Scaffold(
        backgroundColor: kBackgroundColor,
        appBar: const CustomInnerAppBar(
          title: 'Patient Insights',
          showBackButton: true,
        ),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Instruction text
                      Text(
                        'Enter The Patient\nPIN & User name to access their Health data',
                        textAlign: TextAlign.center,
                        style: Styles.textStyle14.copyWith(
                          color: kSecondaryColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 40),

                      // Security PIN label
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Security PIN',
                          style: Styles.textStyle20Bold,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // 6-digit PIN boxes
                      Row(
                        children: List.generate(6, (index) {
                          return Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(
                                left: index == 0 ? 0 : 6,
                              ),
                              child: _PinBox(
                                controller: _controllers[index],
                                focusNode: _focusNodes[index],
                                enabled: !_isLocked,
                                hasError: _errorMessage != null,
                                onChanged: (value) {
                                  // Clear error on typing
                                  if (_errorMessage != null) {
                                    setState(() {
                                      _errorMessage = null;
                                      _remainingAttempts = null;
                                    });
                                  }

                                  if (value.length == 1 && index < 5) {
                                    _focusNodes[index + 1].requestFocus();
                                  } else if (value.isEmpty && index > 0) {
                                    _focusNodes[index - 1].requestFocus();
                                  }
                                },
                              ),
                            ),
                          );
                        }),
                      ),

                      // Error message
                      if (_errorMessage != null) ...[
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: kErrorColor.withOpacity(0.05),
                            borderRadius: AppDecorations.borderRadius12,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                _isLocked
                                    ? Icons.lock_outline
                                    : Icons.error_outline,
                                color: kErrorColor,
                                size: 20,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _errorMessage!,
                                      style: Styles.textStyle12.copyWith(
                                        color: kErrorColor,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    if (_remainingAttempts != null &&
                                        !_isLocked)
                                      Text(
                                        'Remaining attempts: $_remainingAttempts',
                                        style: Styles.textStyle10Bold.copyWith(
                                          color: kErrorColor.withOpacity(0.6),
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],

                      const SizedBox(height: 48),

                      // Verify PIN button
                      BlocBuilder<PatientAccessCubit, PatientAccessState>(
                        builder: (context, state) {
                          final isVerifying = state is PinVerifying;
                          return CustomButton(
                            text: isVerifying ? 'Verifying...' : 'Verify PIN',
                            backgroundColor: _isLocked
                                ? kGreyColor
                                : kSecondaryColor,
                            onPressed: (_isLocked || isVerifying)
                                ? () {}
                                : _onVerify,
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PinBox extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final bool enabled;
  final bool hasError;

  const _PinBox({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    this.enabled = true,
    this.hasError = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 44,
      height: 52,
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        maxLength: 1,
        enabled: enabled,
        onChanged: onChanged,
        decoration: InputDecoration(
          counterText: '',
          filled: true,
          fillColor: enabled ? Colors.white : Colors.grey.shade100,
          enabledBorder: OutlineInputBorder(
            borderRadius: AppDecorations.borderRadius12,
            borderSide: BorderSide(
              color: hasError ? kErrorColor : kGreyColor.withOpacity(0.3),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: AppDecorations.borderRadius12,
            borderSide: const BorderSide(color: kSecondaryColor, width: 2),
          ),
          disabledBorder: OutlineInputBorder(
            borderRadius: AppDecorations.borderRadius12,
            borderSide: BorderSide(color: kGreyColor.withOpacity(0.1)),
          ),
        ),
        style: Styles.textStyle20Bold.copyWith(
          color: kDarkTextColor,
        ),
      ),
    );
  }
}
