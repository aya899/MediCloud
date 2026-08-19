import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/Core/theme/theme_app.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Presentation/view_model/patient_home_cubit.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Presentation/view_model/patient_home_state.dart';

class PendingRequestCard extends StatelessWidget {
  /// 'hospital' or 'doctor'
  final String requestType;

  /// The entity name (hospital or doctor name)
  final String entityName;

  /// Logo/photo URL (nullable)
  final String? imageUrl;

  /// Extra subtitle (e.g. city/address or specialization)
  final String subtitle;

  /// The request_id required for cancellation
  final String requestId;

  /// When the request was created
  final DateTime? createdAt;

  const PendingRequestCard({
    super.key,
    required this.requestType,
    required this.entityName,
    this.imageUrl,
    required this.subtitle,
    required this.requestId,
    this.createdAt,
  });

  @override
  Widget build(BuildContext context) {
    final isHospital = requestType == 'hospital';
    final title =
        isHospital ? 'Hospital Request Pending' : 'Doctor Request Pending';
    final icon = isHospital
        ? Icons.local_hospital_rounded
        : Icons.medical_services_rounded;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: kPrimaryColor.withValues(alpha: 0.07),
        borderRadius: AppDecorations.borderRadius25,
        border: Border.all(
          color: kPrimaryColor.withValues(alpha: 0.2),
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ─── Status Badge Row ──────────────────────────
          Row(
            children: [
              // Hourglass icon with circular background
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: kPrimaryColor.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.hourglass_top_rounded,
                  color: kPrimaryColor,
                  size: 22,
                ),
              ),

              const SizedBox(width: 12),

              // Status text
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Styles.textStyle16.copyWith(
                        color: kShadePrimaryColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Awaiting review...',
                      style: Styles.textStyle12.copyWith(
                        color: kPrimaryColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),

              // Pending chip
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: kSecondaryColor.withValues(alpha: 0.1),
                  borderRadius: AppDecorations.borderRadius20,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.schedule_rounded,
                      size: 14,
                      color: kSecondaryColor,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Pending',
                      style: Styles.textStyle12.copyWith(
                        color: kSecondaryColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // ─── Entity Info Row ───────────────────────────
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: kWhiteColor,
              borderRadius: AppDecorations.borderRadius16,
              boxShadow: [AppDecorations.defaultShadow],
            ),
            child: Row(
              children: [
                // Entity image
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0F4F8),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: (imageUrl != null && imageUrl!.isNotEmpty)
                        ? Image.network(
                            imageUrl!,
                            width: 50,
                            height: 50,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                Icon(icon, size: 28, color: kPrimaryColor),
                          )
                        : Icon(icon, size: 28, color: kPrimaryColor),
                  ),
                ),

                const SizedBox(width: 12),

                // Entity name & subtitle
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entityName,
                        style: Styles.textStyle16.copyWith(
                          color: kShadePrimaryColor,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        style: Styles.textStyle12.copyWith(color: kGreyColor),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // ─── Cancel button ─────────────────────────────
          BlocBuilder<PatientHomeCubit, PatientHomeState>(
            builder: (context, state) {
              final isLoading = state is PatientHomeActionLoading;
              return SizedBox(
                width: double.infinity,
                height: 44,
                child: OutlinedButton.icon(
                  onPressed: isLoading ? null : () => _showCancelConfirmation(context),
                  icon: const Icon(Icons.close_rounded, size: 18),
                  label: const Text('Cancel Request'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: kErrorColor,
                    side: const BorderSide(
                      color: kErrorColor,
                      width: 1.2,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: AppDecorations.borderRadius14,
                    ),
                    textStyle: Styles.textStyle14Bold,
                  ),
                ),
              );
            }
          ),
        ],
      ),
    );
  }

  /// Show a confirmation dialog before cancelling
  void _showCancelConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text('Cancel Request?'),
        content: Text(
          'Are you sure you want to cancel your ${requestType == 'hospital' ? 'hospital join' : 'doctor follow-up'} request?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(
              'No, Keep',
              style: TextStyle(color: kGreyColor),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              context.read<PatientHomeCubit>().cancelRequest(
                    requestId: requestId,
                    requestType: requestType,
                  );
            },
            child: Text(
              'Yes, Cancel',
              style: Styles.textStyle16Bold.copyWith(
                color: kErrorColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
