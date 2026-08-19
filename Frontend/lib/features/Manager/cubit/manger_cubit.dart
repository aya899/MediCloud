// lib/features/Manager/cubit/manger_cubit.dart

import 'dart:developer';
import 'package:bloc/bloc.dart';
import 'package:medi_cloud_app/features/Manager/presentation/views/widgets/whatsapp_share_helper.dart';
import 'package:meta/meta.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'manger_state.dart';

class MangerCubit extends Cubit<MangerState> {
  MangerCubit() : super(MangerInitial());

  final _supabase = Supabase.instance.client;

  final Map<String, Map<String, String>> queryMapping = {
    "Total Users by Role": {
      "rpc": "q_total_users_by_role",
      "desc": "Overview of patients, doctors, and hospitals registered.",
    },
    "AI Diagnosis Distribution": {
      "rpc": "q_ai_diagnosis_distribution",
      "desc":
          "Analysis of medical conditions categorized by AI diagnostic tools.",
    },
    "Wearable Adoption": {
      "rpc": "q_wearable_adoption",
      "desc":
          "Percentage of patients actively using health tracking wearables.",
    },
    "Critical Readings by Month": {
      "rpc": "q_critical_readings_by_month",
      "desc":
          "Monthly trends of critical health alerts and emergency triggers.",
    },
    "AI Accuracy Agreement": {
      "rpc": "q_ai_accuracy_doctor_agreement",
      "desc": "Rate of agreement between AI diagnosis and clinical decisions.",
    },
    "ACS Patients": {
      "rpc": "q_acs_patients",
      "desc":
          "List of patients with suspected Acute Coronary Syndrome symptoms.",
    },
    "Patients Critical Last 7d": {
      "rpc": "q_patients_critical_last_7d",
      "desc":
          "Emergency report for high-risk cases identified in the last 7 days.",
    },
    "Comorbidity Patients": {
      "rpc": "q_comorbidity_patients",
      "desc": "Identification of patients with multiple chronic conditions.",
    },
    "Top Emergency Patients": {
      "rpc": "q_top_emergency_patients",
      "desc": "Prioritized list of patients with the highest alert frequency.",
    },
    "High Risk Unassigned": {
      "rpc": "q_high_risk_unassigned",
      "desc": "High-risk patients currently not assigned to a physician.",
    },
    "Browse All Patients": {
      "rpc": "q_browse_all_patients",
      "desc": "Access and manage the full database of registered patients.",
    },
  };

  Future<void> executeQuery(String displayName) async {
    emit(MangerLoading());
    try {
      final functionName = queryMapping[displayName]?['rpc'];
      if (functionName == null) return;
      final response = await _supabase.rpc(functionName);
      if (response['success'] == true) {
        emit(MangerSuccess(data: response));
      } else {
        emit(MangerFailure(error: response['message'] ?? "Unknown error"));
      }
    } catch (e) {
      emit(MangerFailure(error: e.toString()));
    }
  }

  Future<List<Map<String, dynamic>>> getRecipientsList(String role) async {
    try {
      final response = await _supabase.rpc(
        'manager_get_recipients',
        params: {'p_role': role.toLowerCase()},
      );
      return List<Map<String, dynamic>>.from(response['recipients'] ?? []);
    } catch (e) {
      log("❌ Error fetching $role recipients: $e");
      return [];
    }
  }

  Future<bool> sendReportToMultiple({
    required List<String> recipientIds,
    required Map<String, dynamic> resultData,
    required String role,
  }) async {
    log("🚀 [SEND REPORT] Sending to ${recipientIds.length} $role(s)");

    final sendParams = {
      'p_query_code': resultData['query_code'],
      'p_query_title': resultData['query_title'],
      'p_payload': resultData['rows'],
      'p_parameters': resultData['parameters'] ?? {},
      'p_role': role,
      'p_recipient_ids': recipientIds,
    };

    try {
      final response = await _supabase.rpc(
        'manager_send_query_result',
        params: sendParams,
      );
      return response['success'] == true;
    } catch (e) {
      log("🔥 [SEND REPORT] EXCEPTION: $e");
      return false;
    }
  }

  // 🚀 الفانكشن الخاصة بالواتساب بعد تطبيق فكرة الـ Loop الذكية
  Future<bool> shareSingleViaWhatsApp({
    required Map<String, dynamic> recipient,
    required Map<String, dynamic> resultData,
    required String role,
  }) async {
    try {
      log("📱 Starting WhatsApp share for ${recipient['display_name']}");

      // 1. إرسال التقرير (هيكريت ريكورد جديد في الداتا بيز)
      final isSent = await sendReportToMultiple(
        recipientIds: [recipient['recipient_id']],
        resultData: resultData,
        role: role,
      );

      if (!isSent) return false;

      // 2. هنجيب كل الـ share_ids للمستلم ده للتقرير ده (عشان القديم مبيتمسحش)
      final shareRecords = await _supabase
          .from('shared_query_results')
          .select('share_id')
          .eq('manager_id', _supabase.auth.currentUser!.id)
          .eq('recipient_id', recipient['recipient_id'])
          .eq('query_code', resultData['query_code']);

      String? validShareId;
      String? validRawToken;

      // 3. هنجرب نولد توكن (القديم هيرفض، بس الجديد هيقبل)
      // بنعكس اللستة عشان نبدأ بأحدث حاجة اتضافت في الداتا بيز
      for (var record in shareRecords.reversed) {
        final currentShareId = record['share_id'];

        final tokenResponse = await _supabase.rpc(
          'generate_share_token',
          params: {'p_share_id': currentShareId},
        );

        if (tokenResponse['success'] == true) {
          validShareId = currentShareId;
          validRawToken = tokenResponse['raw_token'];
          break; // 🚀 لقينا التوكن السليم والجديد، نوقف اللوب فوراً!
        }
      }

      // 4. لو لقينا توكن سليم، نفتح الواتساب
      if (validShareId != null && validRawToken != null) {
        final phone = recipient['phone_number']?.toString() ?? "01000000000";

        await WhatsAppShareHelper.shareReportDirectly(
          targetPhoneNumber: phone,
          shareId: validShareId,
          rawToken: validRawToken,
        );
        return true;
      } else {
        // لو كلهم اترفضوا، ده معناه إن الـ SQL بيمنع إرسال نفس التقرير مرتين أساساً
        log("❌ All tokens rejected. DB might be blocking duplicate shares.");
        return false;
      }
    } catch (e) {
      log("🔥 Exception in WhatsApp Share: $e");
      return false;
    }
  }
}
