import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Wearable%20Device/Data/models/wearable_device_model.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Wearable%20Device/Data/repos/wearable_device_repo.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Wearable%20Device/presentation/manager/wearable_device_cubit.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Wearable%20Device/presentation/manager/wearable_device_state.dart';

/// Full-screen view that shows the connected wearable device details
/// and allows the patient to deactivate (unlink) it.
class WearableDeviceStatusView extends StatelessWidget {
  const WearableDeviceStatusView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          WearableDeviceCubit(WearableDeviceRepo())..getDeviceStatus(),
      child: Scaffold(
        backgroundColor: kBackgroundColor,
        appBar: AppBar(
          title: Text(
            'My Wearable Device',
            style: Styles.textStyle20Bold.copyWith(color: kShadePrimaryColor),
          ),
          centerTitle: true,
          backgroundColor: kBackgroundColor,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, color: kShadePrimaryColor),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        body: BlocConsumer<WearableDeviceCubit, WearableDeviceState>(
          listener: (context, state) {
            if (state is WearableDeviceDeactivated) {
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
              // Pop back ONLY after explicit deactivation
              Navigator.of(context).pop(true);
            }
            if (state is WearableDeviceError) {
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
            // ─── Loading ───
            if (state is WearableDeviceLoading) {
              return const Center(
                child: CircularProgressIndicator(color: kPrimaryColor),
              );
            }

            // ─── Connected — show device info ───
            if (state is WearableDeviceConnected) {
              return _DeviceInfoBody(device: state.device);
            }

            // ─── Error ───
            if (state is WearableDeviceError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.error_outline_rounded,
                      size: 64,
                      color: kGreyColor.withValues(alpha: 0.5),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      state.message,
                      style: Styles.textStyle14.copyWith(color: kGreyColor),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () =>
                          context.read<WearableDeviceCubit>().getDeviceStatus(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kPrimaryColor,
                      ),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            }

            // ─── Disconnected — no device linked ───
            if (state is WearableDeviceDisconnected) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.watch_off_rounded,
                      size: 64,
                      color: kGreyColor.withValues(alpha: 0.5),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No device connected',
                      style: Styles.textStyle16SemiBold.copyWith(
                        color: kShadePrimaryColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Connect a wearable device from the Home Page\nto view its details here.',
                      style: Styles.textStyle14.copyWith(color: kGreyColor),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════
// Private widget — device details card with deactivate action
// ══════════════════════════════════════════════════════════════

class _DeviceInfoBody extends StatelessWidget {
  final WearableDeviceModel device;
  const _DeviceInfoBody({required this.device});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        children: [
          // ─── Device Header Card ───
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: kPrimaryColor,
              borderRadius: AppDecorations.borderRadius25,
              boxShadow: [AppDecorations.defaultShadow],
            ),
            child: Column(
              children: [
                // Device icon with battery indicator
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: kWhiteOpacity20,
                        borderRadius: BorderRadius.circular(40),
                      ),
                      child: const Icon(
                        Icons.watch_rounded,
                        size: 40,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  device.deviceName,
                  style: Styles.textStyle22Bold.copyWith(color: Colors.white),
                ),
                const SizedBox(height: 4),
                Text(
                  device.manufacturer,
                  style: Styles.textStyle14.copyWith(
                    color: Colors.white.withValues(alpha: 0.8),
                  ),
                ),
                const SizedBox(height: 16),

                // Battery indicator
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      device.isCharging
                          ? Icons.battery_charging_full_rounded
                          : _batteryIcon(device.batteryLevel),
                      color: Colors.white,
                      size: 22,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${device.batteryLevel}%',
                      style: Styles.textStyle16SemiBold.copyWith(
                        color: Colors.white,
                      ),
                    ),
                    if (device.isCharging) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: kWhiteOpacity20,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Charging',
                          style: Styles.textStyle12.copyWith(
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // ─── Device Details Section ───
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: kWhiteColor,
              borderRadius: AppDecorations.borderRadius25,
              boxShadow: [AppDecorations.defaultShadow],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Device Details',
                  style: Styles.textStyle18Bold.copyWith(
                    color: kShadePrimaryColor,
                  ),
                ),
                const SizedBox(height: 16),
                _DetailRow(label: 'Model', value: device.modelNumber),
                _DetailRow(
                  label: 'Firmware',
                  value: device.firmwareVersion,
                ),
                _DetailRow(
                  label: 'Status',
                  value: device.status.toUpperCase(),
                  valueColor: device.status == 'online'
                      ? const Color(0xFF4CAF50)
                      : kGreyColor,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // ─── Deactivate Button ───
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton.icon(
              onPressed: () => _showDeactivateDialog(context),
              icon: const Icon(Icons.link_off_rounded, color: kErrorColor),
              label: Text(
                'Disconnect Device',
                style: Styles.textStyle16SemiBold.copyWith(
                  color: kErrorColor,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: kErrorColor),
                shape: RoundedRectangleBorder(
                  borderRadius: AppDecorations.borderRadius16,
                ),
              ),
            ),
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  IconData _batteryIcon(int level) {
    if (level >= 90) return Icons.battery_full_rounded;
    if (level >= 60) return Icons.battery_5_bar_rounded;
    if (level >= 40) return Icons.battery_3_bar_rounded;
    if (level >= 20) return Icons.battery_2_bar_rounded;
    return Icons.battery_alert_rounded;
  }

  void _showDeactivateDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: AppDecorations.borderRadius16,
        ),
        title: Text(
          'Disconnect Device?',
          style: Styles.textStyle18Bold.copyWith(color: kShadePrimaryColor),
        ),
        content: Text(
          'This will unlink "${device.deviceName}" from your account. '
          'You can reconnect it later using a new PIN.',
          style: Styles.textStyle14.copyWith(
            color: kGreyColor,
            height: 1.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(
              'Cancel',
              style: Styles.textStyle14Bold.copyWith(color: kGreyColor),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              context
                  .read<WearableDeviceCubit>()
                  .deactivateDevice(device.deviceId);
            },
            child: Text(
              'Disconnect',
              style: Styles.textStyle14Bold.copyWith(color: kErrorColor),
            ),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════
// Helper widget — label-value row
// ══════════════════════════════════════════════════════════════

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _DetailRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Styles.textStyle14.copyWith(color: kGreyColor),
          ),
          Flexible(
            child: Text(
              value,
              style: Styles.textStyle14Bold.copyWith(
                color: valueColor ?? kShadePrimaryColor,
              ),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }
}
