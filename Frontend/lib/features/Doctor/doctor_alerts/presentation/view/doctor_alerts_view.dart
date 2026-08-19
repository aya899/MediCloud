import 'package:flutter/material.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custome_inner_app_bar.dart';
import 'package:medi_cloud_app/constant.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medi_cloud_app/features/Doctor/doctor_alerts/data/models/doctor_alert_model.dart';
import 'package:medi_cloud_app/features/Doctor/doctor_alerts/data/repos/doctor_alerts_repo.dart';
import 'package:medi_cloud_app/features/Doctor/doctor_alerts/presentation/view_model/doctor_alerts_cubit.dart';

class DoctorAlertsView extends StatelessWidget {
  const DoctorAlertsView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => DoctorAlertsCubit(DoctorAlertsRepo())..fetchAlerts(),
      child: const _DoctorAlertsContent(),
    );
  }
}

class _DoctorAlertsContent extends StatelessWidget {
  const _DoctorAlertsContent();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackgroundColor,
      appBar: const CustomInnerAppBar(title: 'Emergency Alerts'),
      body: BlocBuilder<DoctorAlertsCubit, DoctorAlertsState>(
        builder: (context, state) {
          if (state is DoctorAlertsLoading) {
            return const Center(child: CircularProgressIndicator(color: kPrimaryColor));
          } else if (state is DoctorAlertsFailure) {
            return Center(child: Text(state.error, style: const TextStyle(color: Colors.red)));
          } else if (state is DoctorAlertsSuccess) {
            final alerts = state.alerts;
            if (alerts.isEmpty) {
              return const Center(
                child: Text(
                  "No active emergencies.",
                  style: TextStyle(color: Colors.grey, fontSize: 16),
                ),
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: alerts.length,
              separatorBuilder: (_, __) => const SizedBox(height: 14),
              itemBuilder: (context, index) {
                return _AlertCard(alert: alerts[index]);
              },
            );
          }
          return const SizedBox();
        },
      ),
    );
  }
}

class _AlertCard extends StatelessWidget {
  final DoctorAlertModel alert;
  const _AlertCard({required this.alert});

  @override
  Widget build(BuildContext context) {
    final String severity = alert.severityLevel.toLowerCase();
    Color severityColor;
    if (severity == 'critical') {
      severityColor = kErrorColor;
    } else if (severity == 'warning') {
      severityColor = Colors.orange;
    } else if (severity == 'high') {
      severityColor = Colors.orangeAccent;
    } else {
      severityColor = kGreyColor;
    }
    final isWatch = alert.triggerSource.toLowerCase().contains('wearable');

    String desc = '';
    if (isWatch) {
      desc = 'Live HR: ${alert.liveHr ?? '--'} bpm, SpO2: ${alert.liveSpo2 ?? '--'}%';
    } else {
      desc = alert.symptomsSummary ?? 'Reported severe symptoms manually.';
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: AppDecorations.borderRadius16,
        boxShadow: const [AppDecorations.defaultShadow],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Row 1: Name, time, severity badge ──
          Row(
            children: [
              // Trigger source icon
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: kBackgroundColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  isWatch ? Icons.watch : Icons.smart_toy_outlined,
                  color: kPrimaryColor,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              // Name + time
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      alert.patientName,
                      style: Styles.textStyle16SemiBold.copyWith(
                        color: kDarkTextColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _formatChatStatus(alert.patientChatStatus ?? alert.currentStatus),
                      style: Styles.textStyle12.copyWith(
                        color: _chatStatusColor(alert.patientChatStatus),
                      ),
                    ),
                  ],
                ),
              ),
              // Severity badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: severityColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  alert.severityLevel.toUpperCase(),
                  style: Styles.textStyle12.copyWith(
                    color: severityColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // ── Description ──
          Text(
            desc,
            style: Styles.textStyle14.copyWith(
              color: kGreyColor,
              height: 1.4,
            ),
          ),

          const SizedBox(height: 14),

          // ── Action button ──
          SizedBox(
            width: double.infinity,
            height: 42,
            child: ElevatedButton.icon(
              onPressed: () async {
                await GoRouter.of(context).push('/doctorSessionDetails', extra: alert);
                if (context.mounted) {
                   context.read<DoctorAlertsCubit>().fetchAlerts();
                }
              },
              icon: const Icon(Icons.local_hospital_outlined, size: 18),
              label: Text(
                'Take Action',
                style: Styles.textStyle14.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: kSecondaryColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Formats a snake_case or raw status string into a human-readable label.
/// e.g. "awaiting_patient" → "AWAITING PATIENT", "chatting" → "CHATTING"
String _formatChatStatus(String raw) {
  return raw.replaceAll('_', ' ').toUpperCase();
}

/// Returns a semantic color for the patient chat status.
Color _chatStatusColor(String? status) {
  if (status == null) return kGreyColor;
  final s = status.toLowerCase();
  if (s == 'chatting') return const Color(0xFF43A047);
  if (s == 'declined') return const Color(0xFFE53935);
  if (s == 'awaiting_patient') return Colors.orange;
  return kGreyColor;
}
