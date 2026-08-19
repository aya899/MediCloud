import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custom_button.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Wearable%20Device/Data/repos/wearable_device_repo.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Wearable%20Device/presentation/manager/wearable_device_cubit.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Wearable%20Device/presentation/manager/wearable_device_state.dart';

/// A bottom sheet that lets the patient enter the 6-digit PIN
/// displayed on their wearable device to link it to their account.
class VerifyWearablePinSheet extends StatelessWidget {
  /// Callback fired after a successful PIN verification
  /// so the parent can refresh its own state.
  final VoidCallback? onDeviceLinked;

  const VerifyWearablePinSheet({super.key, this.onDeviceLinked});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => WearableDeviceCubit(WearableDeviceRepo()),
      child: _VerifyWearablePinSheetBody(onDeviceLinked: onDeviceLinked),
    );
  }
}

class _VerifyWearablePinSheetBody extends StatefulWidget {
  final VoidCallback? onDeviceLinked;
  const _VerifyWearablePinSheetBody({this.onDeviceLinked});

  @override
  State<_VerifyWearablePinSheetBody> createState() =>
      _VerifyWearablePinSheetBodyState();
}

class _VerifyWearablePinSheetBodyState
    extends State<_VerifyWearablePinSheetBody> {
  final _pinController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<WearableDeviceCubit, WearableDeviceState>(
      listener: (context, state) {
        if (state is WearableDevicePinVerified) {
          widget.onDeviceLinked?.call();
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              behavior: SnackBarBehavior.floating,
              backgroundColor: kPrimaryColor,
              shape: RoundedRectangleBorder(
                borderRadius: AppDecorations.borderRadius12,
              ),
            ),
          );
          Navigator.of(context).pop();
        }
        if (state is WearableDeviceError) {
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              behavior: SnackBarBehavior.floating,
              backgroundColor: Colors.redAccent,
              shape: RoundedRectangleBorder(
                borderRadius: AppDecorations.borderRadius12,
              ),
            ),
          );
        }
      },
      builder: (context, state) {
        final isLoading = state is WearableDeviceLoading;

        return Padding(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 24,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ─── Drag Handle ───
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: kGreyColor.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // ─── Title ───
                Text(
                  'Connect Wearable Device',
                  style: Styles.textStyle20Bold.copyWith(
                    color: kShadePrimaryColor,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Enter the 6-digit PIN displayed on your wearable device to link it to your account.',
                  style: Styles.textStyle14.copyWith(
                    color: kGreyColor,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 24),

                // ─── PIN Input ───
                TextFormField(
                  controller: _pinController,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  maxLength: 6,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(6),
                  ],
                  style: Styles.textStyle24Bold.copyWith(
                    color: kShadePrimaryColor,
                    letterSpacing: 12,
                  ),
                  decoration: InputDecoration(
                    hintText: '••••••',
                    hintStyle: Styles.textStyle24Bold.copyWith(
                      color: kGreyColor.withValues(alpha: 0.3),
                      letterSpacing: 12,
                    ),
                    counterText: '',
                    filled: true,
                    fillColor: kBackgroundColor,
                    border: OutlineInputBorder(
                      borderRadius: AppDecorations.borderRadius16,
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: AppDecorations.borderRadius16,
                      borderSide: const BorderSide(
                        color: kPrimaryColor,
                        width: 2,
                      ),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 18,
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter the PIN';
                    }
                    if (value.length != 6) {
                      return 'PIN must be exactly 6 digits';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),

                // ─── Submit Button ───
                isLoading
                    ? const Center(
                        child: CircularProgressIndicator(color: kPrimaryColor),
                      )
                    : CustomButton(
                        text: 'Verify & Connect',
                        onPressed: () {
                          if (_formKey.currentState!.validate()) {
                            context
                                .read<WearableDeviceCubit>()
                                .verifyPin(_pinController.text.trim());
                          }
                        },
                      ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );
  }
}
