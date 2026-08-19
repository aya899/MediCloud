import 'package:flutter/material.dart';
import 'package:medi_cloud_app/Core/utils/app_images.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custom_button.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Data/models/patient_home_model.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Wearable%20Device/presentation/views/verify_wearable_pin_sheet.dart';

class ConnectWerableDevice extends StatelessWidget {
  /// The device info from PatientHomeModel — null means no device linked.
  final DeviceInfo? device;

  /// Callback fired after a successful PIN verification so the parent
  /// can refresh.
  final VoidCallback? onDeviceLinked;

  const ConnectWerableDevice({
    super.key,
    this.device,
    this.onDeviceLinked,
  });

  @override
  Widget build(BuildContext context) {
    // ─── Connected state: hide completely — managed via Drawer now ───
    if (device != null && device!.status == 'online') {
      return const SizedBox.shrink();
    }

    // ─── Disconnected state: show CTA to connect ───
    return _buildDisconnectedCard(context);
  }

  // ══════════════════════════════════════════════════════════════
  // DISCONNECTED — "Connect to Wearable Device" CTA
  // ══════════════════════════════════════════════════════════════
  Widget _buildDisconnectedCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: kWhiteColor,
        borderRadius: AppDecorations.borderRadius25,
        boxShadow: [AppDecorations.defaultShadow],
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // --- Text Section ---
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Connect to\nWerable Device',
                      style: Styles.textStyle20Bold.copyWith(
                        color: kShadePrimaryColor,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Sync all health data in one Place. Apple Watch and Powerbeats Pro 2 supported',
                      style: Styles.textStyle14.copyWith(
                        color: kLightPrimaryColor,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 16),

              // --- Image Section ---
              Transform.scale(
                scale: 1.4,
                child: Image.asset(
                  Assets.imagesSmartWatch,
                  width: 100,
                  height: 100,
                  fit: BoxFit.contain,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // --- Action Button ---
          CustomButton(
            text: 'Connect',
            onPressed: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: kWhiteColor,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(25),
                  ),
                ),
                builder: (context) => VerifyWearablePinSheet(
                  onDeviceLinked: onDeviceLinked,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}