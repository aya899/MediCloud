import 'package:flutter/material.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/constant.dart';
import '../../data/models/doctor_session_details_model.dart';

// ─────────────────────────────────────────────────────────────
// Reusable Section Header
// ─────────────────────────────────────────────────────────────
class SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;
  const SectionHeader({super.key, required this.icon, required this.title, this.color = kPrimaryColor});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, top: 4),
      child: Row(children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Color.lerp(color, Colors.white, 0.88),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: color),
        ),
        const SizedBox(width: 10),
        Text(title, style: Styles.textStyle16Bold.copyWith(color: kDarkTextColor)),
      ]),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// 1) Severity Banner  (status, severity, startedAt, completedAt)
// ─────────────────────────────────────────────────────────────
class SeverityBanner extends StatelessWidget {
  final DoctorSessionDetailsModel session;
  const SeverityBanner({super.key, required this.session});

  @override
  Widget build(BuildContext context) {
    final sev = (session.severity ?? 'unknown').toLowerCase();
    final Color c;
    final IconData ic;
    if (sev == 'critical') {
      c = const Color(0xFFE53935);
      ic = Icons.warning_amber_rounded;
    } else if (sev == 'high' || sev == 'warning') {
      c = Colors.orange;
      ic = Icons.error_outline;
    } else {
      c = kPrimaryColor;
      ic = Icons.info_outline;
    }

    String startFmt = _fmtTime(session.startedAt);
    String? endFmt = session.completedAt != null ? _fmtTime(session.completedAt) : null;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [c, Color.lerp(c, Colors.black, 0.15)!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Top row: icon + severity + status badge
        Row(children: [
          Icon(ic, color: Colors.white, size: 28),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(
                session.isWearable ? 'Critical Sensor Alert' : 'Chatbot Assessment Alert',
                style: Styles.textStyle12.copyWith(color: Colors.white70),
              ),
              Text(
                'Severity: ${session.severity?.toUpperCase() ?? 'N/A'}',
                style: Styles.textStyle16Bold.copyWith(color: Colors.white),
              ),
            ]),
          ),
          _StatusBadge(session: session),
        ]),
        const SizedBox(height: 10),
        // Time row
        Row(children: [
          const Icon(Icons.access_time, size: 14, color: Colors.white60),
          const SizedBox(width: 4),
          Text('Started: $startFmt', style: Styles.textStyle12.copyWith(color: Colors.white70)),
          if (endFmt != null) ...[
            const SizedBox(width: 12),
            const Icon(Icons.check_circle_outline, size: 14, color: Colors.white60),
            const SizedBox(width: 4),
            Text('Completed: $endFmt', style: Styles.textStyle12.copyWith(color: Colors.white70)),
          ],
        ]),
      ]),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final DoctorSessionDetailsModel session;
  const _StatusBadge({required this.session});

  @override
  Widget build(BuildContext context) {
    // Prefer patientChatStatus (live state) over session status (lifecycle)
    final String displayStatus = (session.patientChatStatus != null && session.patientChatStatus!.isNotEmpty)
        ? session.patientChatStatus!
        : session.status;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: _badgeColor(displayStatus),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        displayStatus.replaceAll('_', ' ').toUpperCase(),
        style: Styles.textStyle12.copyWith(color: Colors.white, fontWeight: FontWeight.w600),
      ),
    );
  }

  Color _badgeColor(String status) {
    final s = status.toLowerCase();
    if (s == 'completed' || s == 'chatting') return const Color(0xFF43A047);
    if (s == 'awaiting_patient' || s == 'pending') return Colors.orange;
    if (s == 'declined' || s == 'cancelled') return const Color(0xFFE53935);
    return Colors.white24;
  }
}

// ─────────────────────────────────────────────────────────────
// 2) Patient Profile Card (name, age, gender, phone, med flags)
// ─────────────────────────────────────────────────────────────
class PatientProfileCard extends StatelessWidget {
  final SessionPatient patient;
  const PatientProfileCard({super.key, required this.patient});

  @override
  Widget build(BuildContext context) {
    return _CardShell(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SectionHeader(icon: Icons.person_outline, title: 'Patient Profile'),
        Row(children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: Color.lerp(kPrimaryColor, Colors.white, 0.85),
            child: Text(
              patient.firstName.isNotEmpty ? patient.firstName[0].toUpperCase() : '?',
              style: Styles.textStyle20Bold.copyWith(color: kPrimaryColor),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(patient.fullName, style: Styles.textStyle16SemiBold),
              Text(
                '${patient.age} yrs • ${patient.gender ?? 'N/A'}',
                style: Styles.textStyle12.copyWith(color: kGreyColor),
              ),
              if (patient.phone != null && patient.phone!.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Row(children: [
                    const Icon(Icons.phone, size: 12, color: kGreyColor),
                    const SizedBox(width: 4),
                    Text(patient.phone!, style: Styles.textStyle12.copyWith(color: kGreyColor)),
                  ]),
                ),
            ]),
          ),
        ]),
        const SizedBox(height: 14),
        Wrap(spacing: 8, runSpacing: 8, children: [
          if (patient.bloodType != null)
            _MedFlag(icon: Icons.bloodtype, label: patient.bloodType!, color: const Color(0xFFE53935)),
          _MedFlag(
            icon: Icons.monitor_heart_outlined,
            label: 'Hypertension',
            color: patient.hasHypertension ? Colors.orange : Colors.green,
            active: patient.hasHypertension,
          ),
          _MedFlag(
            icon: Icons.water_drop_outlined,
            label: 'Diabetes',
            color: patient.hasDiabetes ? Colors.orange : Colors.green,
            active: patient.hasDiabetes,
          ),
          _MedFlag(
            icon: patient.isSmoker ? Icons.smoking_rooms : Icons.smoke_free,
            label: patient.isSmoker ? 'Smoker' : 'Non-Smoker',
            color: patient.isSmoker ? Colors.red : Colors.green,
            active: patient.isSmoker,
          ),
        ]),
      ]),
    );
  }
}

class _MedFlag extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final bool active;
  const _MedFlag({required this.icon, required this.label, required this.color, this.active = true});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Color.lerp(color, Colors.white, active ? 0.88 : 0.94),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Color.lerp(color, Colors.white, 0.6)!),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color)),
      ]),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// 3) Emergency Trigger Card (triggerSource, linkedReadingId, triggerReading)
// ─────────────────────────────────────────────────────────────
class EmergencyTriggerCard extends StatelessWidget {
  final DoctorSessionDetailsModel session;
  const EmergencyTriggerCard({super.key, required this.session});

  @override
  Widget build(BuildContext context) {
    const Color trigColor = Color(0xFFD84315);
    final tr = session.triggerReading;

    return _CardShell(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SectionHeader(icon: Icons.bolt, title: 'Emergency Trigger', color: trigColor),
        // Source + linked reading ID
        Row(children: [
          Icon(
            session.isWearable ? Icons.watch : Icons.front_hand_outlined,
            size: 20,
            color: trigColor,
          ),
          const SizedBox(width: 8),
          Text(
            'Source: ${session.triggerSource}',
            style: Styles.textStyle14Bold.copyWith(color: kDarkTextColor),
          ),
          const Spacer(),
          if (session.linkedReadingId != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: kBackgroundColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'ID #${session.linkedReadingId}',
                style: Styles.textStyle12.copyWith(color: kGreyColor),
              ),
            ),
        ]),
        // Device Health + Chatbot Status row
        const SizedBox(height: 10),
        Row(children: [
          // Device Health indicator (always visible)
          Builder(builder: (_) {
            final health = session.deviceHealth ?? 'Unknown';
            final isOnline = health.toLowerCase() == 'online';
            final dotColor = isOnline ? const Color(0xFF43A047) : const Color(0xFFE53935);
            return Row(mainAxisSize: MainAxisSize.min, children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(shape: BoxShape.circle, color: dotColor),
              ),
              const SizedBox(width: 6),
              Text(
                'Device: $health',
                style: Styles.textStyle12.copyWith(color: dotColor, fontWeight: FontWeight.w600),
              ),
            ]);
          }),
          const Spacer(),
          // Chatbot status indicator (always visible)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: session.chatbotStarted
                  ? const Color(0xFF00897B).withOpacity(0.12)
                  : Colors.grey.withOpacity(0.10),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: session.chatbotStarted
                    ? const Color(0xFF00897B).withOpacity(0.3)
                    : Colors.grey.withOpacity(0.25),
              ),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(
                Icons.smart_toy_outlined,
                size: 12,
                color: session.chatbotStarted ? const Color(0xFF00897B) : kGreyColor,
              ),
              const SizedBox(width: 4),
              Text(
                session.chatbotStarted ? 'AI Assessment: Initiated' : 'AI Assessment: Not Started',
                style: Styles.textStyle12.copyWith(
                  color: session.chatbotStarted ? const Color(0xFF00897B) : kGreyColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ]),
          ),
        ]),
        // Trigger reading vitals
        if (tr != null) ...[
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Color.lerp(trigColor, Colors.white, 0.93),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Color.lerp(trigColor, Colors.white, 0.7)!),
            ),
            child: Row(children: [
              // Heart Rate
              Expanded(
                child: Row(children: [
                  Icon(Icons.favorite, size: 22, color: tr.isHeartRateAbnormal ? const Color(0xFFE53935) : const Color(0xFF43A047)),
                  const SizedBox(width: 6),
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Heart Rate', style: Styles.textStyle12.copyWith(color: kGreyColor)),
                    Text(
                      '${tr.heartRate} bpm',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: tr.isHeartRateAbnormal ? const Color(0xFFE53935) : kDarkTextColor,
                      ),
                    ),
                  ]),
                ]),
              ),
              // SpO2
              if (tr.spO2 != null)
                Expanded(
                  child: Row(children: [
                    Icon(Icons.air, size: 22, color: tr.isSpO2Abnormal ? const Color(0xFFE53935) : const Color(0xFF1E88E5)),
                    const SizedBox(width: 6),
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('SpO2', style: Styles.textStyle12.copyWith(color: kGreyColor)),
                      Text(
                        '${tr.spO2!.toStringAsFixed(0)}%',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: tr.isSpO2Abnormal ? const Color(0xFFE53935) : kDarkTextColor,
                        ),
                      ),
                    ]),
                  ]),
                ),
              // Status badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _statusColor(tr.status),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  tr.status.toUpperCase(),
                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Colors.white),
                ),
              ),
            ]),
          ),
          // Timestamp
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                _fmtTime(tr.recordedAt),
                style: Styles.textStyle12.copyWith(color: kGreyColor),
              ),
            ),
          ),
        ],
      ]),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// 4) Live Vitals Section (horizontal scroll)
// ─────────────────────────────────────────────────────────────
class LiveVitalsSection extends StatelessWidget {
  final List<SessionLiveReading> readings;
  const LiveVitalsSection({super.key, required this.readings});

  @override
  Widget build(BuildContext context) {
    if (readings.isEmpty) return const SizedBox.shrink();
    return _CardShell(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SectionHeader(
          icon: Icons.monitor_heart,
          title: 'Live Vital Signs (${readings.length})',
          color: const Color(0xFFE53935),
        ),
        SizedBox(
          height: 105,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: readings.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (_, i) => _VitalCard(reading: readings[i]),
          ),
        ),
      ]),
    );
  }
}

class _VitalCard extends StatelessWidget {
  final SessionLiveReading reading;
  const _VitalCard({required this.reading});

  @override
  Widget build(BuildContext context) {
    final hrColor = reading.isHeartRateAbnormal ? const Color(0xFFE53935) : const Color(0xFF43A047);
    final spo2Color = reading.isSpO2Abnormal ? const Color(0xFFE53935) : const Color(0xFF1E88E5);
    final bool abnormal = reading.isHeartRateAbnormal || reading.isSpO2Abnormal;
    String time = _fmtTime(reading.recordedAt);

    return Container(
      width: 130,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: kBackgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: abnormal ? Border.all(color: const Color(0xFFE53935).withValues(alpha: 0.4), width: 1.5) : null,
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
        Row(children: [
          Icon(Icons.favorite, size: 14, color: hrColor),
          const SizedBox(width: 4),
          Text('${reading.heartRate}', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: hrColor)),
          Text(' bpm', style: TextStyle(fontSize: 10, color: hrColor)),
        ]),
        const SizedBox(height: 6),
        if (reading.spO2 != null)
          Row(children: [
            Icon(Icons.air, size: 14, color: spo2Color),
            const SizedBox(width: 4),
            Text('${reading.spO2!.toStringAsFixed(0)}%', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: spo2Color)),
          ]),
        const Spacer(),
        Text(time, style: Styles.textStyle12.copyWith(color: kGreyColor)),
      ]),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// 5a) Declined Chat Banner
// ─────────────────────────────────────────────────────────────
class DeclinedChatBanner extends StatelessWidget {
  const DeclinedChatBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.amber.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.amber.shade300),
      ),
      child: Row(children: [
        Icon(Icons.warning_amber_rounded, color: Colors.amber.shade800, size: 22),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            'Patient declined to provide additional symptoms or chat information.',
            style: Styles.textStyle14.copyWith(color: Colors.amber.shade900, height: 1.3),
          ),
        ),
      ]),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// 5b) Clinical Context (symptomsSummary + chatMessages)
// ─────────────────────────────────────────────────────────────
class ClinicalContextSection extends StatelessWidget {
  final String? symptomsSummary;
  final List<SessionChatMessage> chatMessages;
  const ClinicalContextSection({super.key, this.symptomsSummary, required this.chatMessages});

  @override
  Widget build(BuildContext context) {
    if ((symptomsSummary == null || symptomsSummary!.isEmpty) && chatMessages.isEmpty) {
      return const SizedBox.shrink();
    }
    const Color purple = Color(0xFF7B1FA2);
    return _CardShell(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SectionHeader(icon: Icons.psychology_outlined, title: 'Clinical Context', color: purple),
        // Symptoms summary box
        if (symptomsSummary != null && symptomsSummary!.isNotEmpty) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Color.lerp(purple, Colors.white, 0.94),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('AI Symptoms Summary', style: Styles.textStyle12.copyWith(color: purple, fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              Text(symptomsSummary!, style: Styles.textStyle14.copyWith(height: 1.5, color: kDarkTextColor)),
            ]),
          ),
          if (chatMessages.isNotEmpty) const SizedBox(height: 14),
        ],
        // Chat Q&A log
        if (chatMessages.isNotEmpty) ...[
          Text('Patient Q&A Log', style: Styles.textStyle14Bold.copyWith(color: kGreyColor)),
          const SizedBox(height: 8),
          ...chatMessages.map((msg) => _ChatBubble(msg: msg)),
        ],
      ]),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  final SessionChatMessage msg;
  const _ChatBubble({required this.msg});

  @override
  Widget build(BuildContext context) {
    String time = _fmtTime(msg.createdAt);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          margin: const EdgeInsets.only(top: 6),
          width: 8, height: 8,
          decoration: const BoxDecoration(color: Color(0xFF7B1FA2), shape: BoxShape.circle),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(msg.answer, style: Styles.textStyle14.copyWith(height: 1.4, color: kDarkTextColor)),
            const SizedBox(height: 2),
            Text(time, style: Styles.textStyle12.copyWith(color: kGreyColor, fontSize: 10)),
          ]),
        ),
      ]),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// 5c) Standalone Symptoms Summary Card
// ─────────────────────────────────────────────────────────────
class SymptomsSummaryCard extends StatelessWidget {
  final String summary;
  const SymptomsSummaryCard({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    const Color amber = Color(0xFFF57C00);
    return _CardShell(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SectionHeader(icon: Icons.assignment_ind, title: 'Symptoms Summary', color: amber),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Color.lerp(amber, Colors.white, 0.93),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            summary,
            style: Styles.textStyle14.copyWith(height: 1.5, color: kDarkTextColor),
          ),
        ),
      ]),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// 5d) Patient Symptoms Card (structured symptom list)
// ─────────────────────────────────────────────────────────────
class PatientSymptomsCard extends StatelessWidget {
  final List<PatientSymptom> symptoms;
  const PatientSymptomsCard({super.key, required this.symptoms});

  @override
  Widget build(BuildContext context) {
    const Color tealAccent = Color(0xFF00897B);
    return _CardShell(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SectionHeader(
          icon: Icons.checklist_rtl,
          title: 'Patient Symptoms',
          color: tealAccent,
        ),
        if (symptoms.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Text(
              'No symptoms recorded',
              textAlign: TextAlign.center,
              style: Styles.textStyle14.copyWith(
                color: kGreyColor,
                fontStyle: FontStyle.italic,
              ),
            ),
          )
        else
          ...symptoms.asMap().entries.map((entry) {
            final symptom = entry.value;
            final isLast = entry.key == symptoms.length - 1;
            return Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 6),
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: tealAccent,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          symptom.symptom,
                          style: Styles.textStyle14.copyWith(
                            height: 1.4,
                            color: kDarkTextColor,
                          ),
                        ),
                        if (symptom.answeredAt != null &&
                            symptom.answeredAt!.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            _fmtTime(symptom.answeredAt),
                            style: Styles.textStyle12.copyWith(
                              color: kGreyColor,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
      ]),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// 6) Emergency Contacts / Relatives
// ─────────────────────────────────────────────────────────────
class RelativesSection extends StatelessWidget {
  final List<SessionRelative> relatives;
  const RelativesSection({super.key, required this.relatives});

  @override
  Widget build(BuildContext context) {
    if (relatives.isEmpty) return const SizedBox.shrink();
    return _CardShell(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SectionHeader(icon: Icons.contacts_outlined, title: 'Emergency Contacts', color: Color(0xFF00897B)),
        ...relatives.map((r) {
          final bool hasName = r.name.isNotEmpty;
          final String title = hasName ? r.name : 'Emergency Contact';
          // Only show subtitle if name exists AND relationship is different from the title
          final bool showSubtitle = hasName &&
              r.relationship.isNotEmpty &&
              r.relationship.toLowerCase() != r.name.toLowerCase();

          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: Color.lerp(const Color(0xFF00897B), Colors.white, 0.88),
                  child: const Icon(Icons.person, size: 18, color: Color(0xFF00897B)),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: Styles.textStyle14Bold),
                      if (showSubtitle)
                        Text(r.relationship, style: Styles.textStyle12.copyWith(color: kGreyColor)),
                      const SizedBox(height: 6),
                      // Phone(s) — full width, wraps instead of overflowing.
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: kBackgroundColor,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.phone, size: 12, color: kGreyColor),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                r.phone,
                                style: Styles.textStyle12.copyWith(color: kDarkTextColor),
                                softWrap: true,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }),
      ]),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// 7) Previous Doctor Notes / Decision
// ─────────────────────────────────────────────────────────────
class DoctorPreviousNotesCard extends StatelessWidget {
  final String? decision;
  final String? notes;
  const DoctorPreviousNotesCard({super.key, this.decision, this.notes});

  @override
  Widget build(BuildContext context) {
    const Color teal = Color(0xFF37474F);
    return _CardShell(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SectionHeader(icon: Icons.history, title: 'Previous Notes & Decision', color: teal),
        if (decision != null && decision!.isNotEmpty)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: decision!.toLowerCase().contains('er')
                  ? Color.lerp(const Color(0xFFE53935), Colors.white, 0.9)
                  : Color.lerp(const Color(0xFF43A047), Colors.white, 0.9),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(children: [
              Icon(
                decision!.toLowerCase().contains('er') ? Icons.local_hospital : Icons.check_circle,
                size: 18,
                color: decision!.toLowerCase().contains('er') ? const Color(0xFFE53935) : const Color(0xFF43A047),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Decision: ${decision!}',
                  style: Styles.textStyle14Bold.copyWith(color: kDarkTextColor),
                ),
              ),
            ]),
          ),
        if (notes != null && notes!.isNotEmpty)
          Text(notes!, style: Styles.textStyle14.copyWith(height: 1.5, color: kDarkTextColor)),
      ]),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Shared Card Shell
// ─────────────────────────────────────────────────────────────
class _CardShell extends StatelessWidget {
  final Widget child;
  const _CardShell({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [AppDecorations.defaultShadow],
      ),
      child: child,
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Shared Helpers
// ─────────────────────────────────────────────────────────────
String _fmtTime(String? raw) {
  if (raw == null || raw.isEmpty) return '--';
  try {
    final dt = DateTime.parse(raw).toLocal();
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '${dt.day}/${dt.month} $h:$m';
  } catch (_) {
    return raw;
  }
}

Color _statusColor(String s) {
  final low = s.toLowerCase();
  if (low.contains('critical') || low.contains('danger')) return const Color(0xFFE53935);
  if (low.contains('warning') || low.contains('abnormal')) return Colors.orange;
  return const Color(0xFF43A047);
}
