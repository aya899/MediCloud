// lib/features/Doctor/presentation/views/doctor_shared_report_detail_view.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Shared%20Insights/cubit/doctor_shared_insights_cubit.dart';
import 'package:medi_cloud_app/features/Manager/cubit/manger_cubit.dart';
import 'package:medi_cloud_app/features/Manager/presentation/views/widgets/manager_logo_header.dart';
import 'package:medi_cloud_app/features/Manager/presentation/views/widgets/query_result_table.dart';

class DoctorSharedReportDetailView extends StatefulWidget {
  final String shareId; // بنستقبل الـ ID بس وبنجيب الداتا هنا

  const DoctorSharedReportDetailView({super.key, required this.shareId});

  @override
  State<DoctorSharedReportDetailView> createState() =>
      _DoctorSharedReportDetailViewState();
}

class _DoctorSharedReportDetailViewState
    extends State<DoctorSharedReportDetailView> {
  Map<String, dynamic>? reportContent;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchDetails();
  }

  void _fetchDetails() async {
    final result = await context
        .read<DoctorSharedInsightsCubit>()
        .fetchReportDetails(widget.shareId);
    if (mounted) {
      setState(() {
        reportContent = result;
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color kHeaderBlue = Color(0xff1A4B61);
    const Color kRowBlue = Color(0xffF4F9FF);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          reportContent?['query_title'] ?? "Report Detail",
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,

        backgroundColor: Colors.white,
        foregroundColor: kHeaderBlue,
        elevation: 0,
      ),
      body: SafeArea(
        child:
            isLoading
                ? const Center(child: CircularProgressIndicator())
                : reportContent == null
                ? const Center(child: Text("Error loading report content"))
                : Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 10,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1. اللوجوهات الرسمية (MTI, MediCloud, Faculty)
                      const ManagerLogosHeader(),
                      const SizedBox(height: 25),

                      // 2. عرض الجدول الفني (بإعادة استخدام الـ Widget الذكية)
                      Expanded(
                        child: QueryResultTable(
                          // بنحول الـ Map لـ MangerSuccess عشان الـ Table يفهمها
                          state: MangerSuccess(
                            data: {
                              'query_title': reportContent!['query_title'],
                              'rows': reportContent!['query_payload'] ?? [],
                              'columns': _generateColumns(
                                reportContent!['query_payload'] ?? [],
                              ),
                            },
                          ),
                          headerColor: kHeaderBlue,
                          rowColor: kRowBlue,
                          showActions:
                              false, // 👈 الدكتور بيشوف الجدول بس مبيعملش Share
                        ),
                      ),

                      // 3. عرض ملاحظة المدير (إذا وجدت)
                      if (reportContent!['message'] != null &&
                          reportContent!['message'].toString().isNotEmpty)
                        _buildManagerNote(reportContent!['message']),
                    ],
                  ),
                ),
      ),
    );
  }

  // ميثود مساعدة لبناء الـ Note
  Widget _buildManagerNote(String note) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 15),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xffF4F9FF),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blue.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Manager Note:",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 12,
              color: Colors.blueGrey,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            note,
            style: const TextStyle(fontStyle: FontStyle.italic, fontSize: 14),
          ),
        ],
      ),
    );
  }

  // توليد الأعمدة ديناميكياً بناءً على أول صف
  List<Map<String, String>> _generateColumns(List<dynamic> rows) {
    if (rows.isEmpty) return [];
    final firstRow = rows.first as Map<String, dynamic>;
    return firstRow.keys
        .map(
          (key) => {
            'key': key,
            'label': key.replaceAll('_', ' ').toUpperCase(),
          },
        )
        .toList();
  }
}
