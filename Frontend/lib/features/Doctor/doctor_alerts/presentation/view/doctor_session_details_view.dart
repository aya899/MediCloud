import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custome_inner_app_bar.dart';
import 'package:medi_cloud_app/constant.dart';
import '../../data/models/doctor_session_details_model.dart';
import '../../data/repos/doctor_alerts_repo.dart';
import '../view_model/doctor_session_action_cubit.dart';
import 'session_detail_widgets.dart';

class DoctorSessionDetailsView extends StatelessWidget {
  final String? sessionId;
  final int? readingId;
  const DoctorSessionDetailsView({super.key, this.sessionId, this.readingId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => DoctorSessionActionCubit(DoctorAlertsRepo())
        ..fetchSessionDetails(sessionId: sessionId, readingId: readingId),
      child: const _SessionDetailsBody(),
    );
  }
}

class _SessionDetailsBody extends StatefulWidget {
  const _SessionDetailsBody();
  @override
  State<_SessionDetailsBody> createState() => _SessionDetailsBodyState();
}

class _SessionDetailsBodyState extends State<_SessionDetailsBody> {
  final _notesCtrl = TextEditingController();

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackgroundColor,
      appBar: const CustomInnerAppBar(title: 'Emergency Dashboard'),
      body: BlocConsumer<DoctorSessionActionCubit, DoctorSessionActionState>(
        listener: (context, state) {
          if (state is DoctorSessionActionSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Row(children: [
                const Icon(Icons.check_circle, color: Colors.white, size: 20),
                const SizedBox(width: 8),
                Expanded(child: Text(state.message)),
              ]),
              backgroundColor: const Color(0xFF43A047),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ));
            Navigator.pop(context);
          } else if (state is DoctorSessionActionFailure) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text(state.error),
              backgroundColor: const Color(0xFFE53935),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ));
          }
        },
        builder: (context, state) {
          DoctorSessionDetailsModel? session;
          bool isSubmitting = false;

          if (state is DoctorSessionActionLoading) {
            return const Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                CircularProgressIndicator(color: kPrimaryColor),
                SizedBox(height: 16),
                Text('Loading session data...', style: TextStyle(color: kGreyColor)),
              ]),
            );
          } else if (state is DoctorSessionActionDetailsLoaded) {
            session = state.session;
          } else if (state is DoctorSessionActionSubmitting) {
            session = state.session;
            isSubmitting = true;
          }

          if (session == null) {
            return Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.error_outline, size: 48, color: Colors.grey.shade400),
                const SizedBox(height: 12),
                const Text('Unable to load session data.', style: TextStyle(color: kGreyColor, fontSize: 16)),
              ]),
            );
          }

          return Column(children: [
            // ── Scrollable content ──
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                children: [
                  // 1) Severity Banner (status, severity, startedAt, completedAt)
                  SeverityBanner(session: session),
                  const SizedBox(height: 16),

                  // 2) Patient Profile (name, age, gender, phone, bloodType, flags)
                  if (session.patient != null) ...[
                    PatientProfileCard(patient: session.patient!),
                    const SizedBox(height: 16),
                  ],

                  // 3) Emergency Trigger (triggerSource, linkedReadingId, triggerReading, deviceHealth, chatbot)
                  if (session.triggerReading != null ||
                      session.linkedReadingId != null ||
                      session.deviceHealth != null ||
                      session.chatbotStarted) ...[
                    EmergencyTriggerCard(session: session),
                    const SizedBox(height: 16),
                  ],

                  // 3b) Patient Symptoms (structured symptom list from assessment)
                  PatientSymptomsCard(symptoms: session.symptoms),
                  const SizedBox(height: 16),

                  // 4) Live Vitals (liveReadings list)
                  if (session.liveReadings.isNotEmpty) ...[
                    LiveVitalsSection(readings: session.liveReadings),
                    const SizedBox(height: 16),
                  ],

                  // 4b) Symptoms Summary (standalone, any trigger source)
                  if (session.symptomsSummary != null && session.symptomsSummary!.isNotEmpty) ...[
                    SymptomsSummaryCard(summary: session.symptomsSummary!),
                    const SizedBox(height: 16),
                  ],

                  // 5a) Patient Declined Chat banner
                  if (session.patientDeclinedChat) ...[
                    const DeclinedChatBanner(),
                    const SizedBox(height: 16),
                  ],

                  // 5b) Clinical Context (symptomsSummary + chatMessages)
                  if ((session.symptomsSummary != null && session.symptomsSummary!.isNotEmpty) ||
                      session.chatMessages.isNotEmpty) ...[
                    ClinicalContextSection(
                      symptomsSummary: session.symptomsSummary,
                      chatMessages: session.chatMessages,
                    ),
                    const SizedBox(height: 16),
                  ],

                  // 6) Emergency Contacts (relatives)
                  if (session.relatives.isNotEmpty) ...[
                    RelativesSection(relatives: session.relatives),
                    const SizedBox(height: 16),
                  ],

                  // 7) Previous Doctor Decision / Notes
                  if ((session.doctorDecision != null && session.doctorDecision!.isNotEmpty) ||
                      (session.doctorNotes != null && session.doctorNotes!.isNotEmpty)) ...[
                    DoctorPreviousNotesCard(
                      decision: session.doctorDecision,
                      notes: session.doctorNotes,
                    ),
                    const SizedBox(height: 16),
                  ],

                  // 8) Clinical Notes input
                  _ClinicalNotesField(controller: _notesCtrl),
                  const SizedBox(height: 90),
                ],
              ),
            ),

            // ── Sticky Decision Footer ──
            _DecisionFooter(
              session: session,
              notesCtrl: _notesCtrl,
              isSubmitting: isSubmitting,
            ),
          ]);
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Clinical Notes Input Card
// ─────────────────────────────────────────────────────────────
class _ClinicalNotesField extends StatelessWidget {
  final TextEditingController controller;
  const _ClinicalNotesField({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [AppDecorations.defaultShadow],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SectionHeader(icon: Icons.edit_note, title: 'Clinical Notes', color: Color(0xFF546E7A)),
        TextField(
          controller: controller,
          maxLines: 4,
          style: Styles.textStyle14.copyWith(color: kDarkTextColor),
          decoration: InputDecoration(
            hintText: 'Enter your clinical notes and observations...',
            hintStyle: Styles.textStyle14.copyWith(color: Colors.grey.shade400),
            filled: true,
            fillColor: kBackgroundColor,
            contentPadding: const EdgeInsets.all(14),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: kPrimaryColor, width: 1.5),
            ),
          ),
        ),
      ]),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Sticky Decision Footer (full-width, 55px tall buttons)
// ─────────────────────────────────────────────────────────────
class _DecisionFooter extends StatelessWidget {
  final DoctorSessionDetailsModel session;
  final TextEditingController notesCtrl;
  final bool isSubmitting;
  const _DecisionFooter({required this.session, required this.notesCtrl, required this.isSubmitting});

  @override
  Widget build(BuildContext context) {
    final actions = session.availableActions;
    final bool showER = actions.contains('send_to_er') || actions.contains('no_er_needed');
    final bool showComplete = actions.contains('complete_review');

    if (!showER && !showComplete) return const SizedBox.shrink();

    return Container(
      padding: EdgeInsets.fromLTRB(16, 12, 16, MediaQuery.of(context).padding.bottom + 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Color(0x18000000), blurRadius: 20, offset: Offset(0, -4))],
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: isSubmitting
          ? const SizedBox(
              height: 55,
              child: Center(
                child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: kPrimaryColor)),
                  SizedBox(width: 12),
                  Text('Submitting decision...', style: TextStyle(color: kGreyColor, fontSize: 14)),
                ]),
              ),
            )
          : showER
              ? Row(children: [
                  Expanded(
                    child: SizedBox(
                      height: 55,
                      child: ElevatedButton.icon(
                        onPressed: () => _submitER(context),
                        icon: const Icon(Icons.local_hospital, size: 20),
                        label: const Text('Send to ER', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFE53935),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          elevation: 0,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 55,
                      child: ElevatedButton.icon(
                        onPressed: () => _submitNoER(context),
                        icon: const Icon(Icons.check_circle_outline, size: 20),
                        label: const Text('No ER Needed', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF43A047),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          elevation: 0,
                        ),
                      ),
                    ),
                  ),
                ])
              : SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton.icon(
                    onPressed: () => _submitComplete(context),
                    icon: const Icon(Icons.task_alt, size: 20),
                    label: const Text('Complete Review', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kPrimaryColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      elevation: 0,
                    ),
                  ),
                ),
    );
  }

  void _submitER(BuildContext context) {
    context.read<DoctorSessionActionCubit>().submitDecision(
          session.sessionId ?? '',
          'ER',
          session.patient!.patientId,
          notesCtrl.text,
        );
  }

  void _submitNoER(BuildContext context) {
    context.read<DoctorSessionActionCubit>().submitDecision(
          session.sessionId ?? '',
          'no ER needed',
          session.patient!.patientId,
          notesCtrl.text,
        );
  }

  void _submitComplete(BuildContext context) {
    context.read<DoctorSessionActionCubit>().submitChatNotes(
          session.sessionId ?? '',
          notesCtrl.text,
        );
  }
}
