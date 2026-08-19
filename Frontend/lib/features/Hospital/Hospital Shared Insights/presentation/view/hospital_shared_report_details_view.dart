// lib/features/Hospital/presentation/views/hospital_shared_report_detail_view.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Shared%20Insights/cubit/hospital_shared_insights_cubit.dart';
import 'package:medi_cloud_app/features/Manager/cubit/manger_cubit.dart';
import 'package:medi_cloud_app/features/Manager/presentation/views/widgets/manager_logo_header.dart';
import 'package:medi_cloud_app/features/Manager/presentation/views/widgets/query_result_table.dart';

class HospitalSharedReportDetailView extends StatefulWidget {
  final String shareId; // معرف التقرير

  const HospitalSharedReportDetailView({super.key, required this.shareId});

  @override
  State<HospitalSharedReportDetailView> createState() => _HospitalSharedReportDetailViewState();
}

class _HospitalSharedReportDetailViewState extends State<HospitalSharedReportDetailView> {
  Map<String, dynamic>? reportContent;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchDetails();
  }

  void _fetchDetails() async {
    // 👈 طلب التفاصيل من كيوبيت المستشفى
    final result = await context.read<HospitalSharedInsightsCubit>().fetchReportDetails(widget.shareId);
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
          reportContent?['query_title'] ?? "Hospital Report Details",
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: kHeaderBlue,
        elevation: 0,
      ),
      body: SafeArea(
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : reportContent == null
                ? const Center(child: Text("Error loading report content"))
                : Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 1. اللوجوهات الرسمية (Institutional Branding)
                        const ManagerLogosHeader(),
                        const SizedBox(height: 25),

                        // 2. عرض الجدول الفني للمستشفى
                        Expanded(
                          child: QueryResultTable(
                            state: MangerSuccess(data: {
                              'query_title': reportContent!['query_title'],
                              'rows': reportContent!['query_payload'] ?? [],
                              'columns': _generateColumns(reportContent!['query_payload'] ?? []),
                            }),
                            headerColor: kHeaderBlue,
                            rowColor: kRowBlue,
                            showActions: false, // المستشفى تستلم فقط
                          ),
                        ),

                        // 3. عرض الملاحظة الإضافية من المدير
                        if (reportContent!['message'] != null && reportContent!['message'].toString().isNotEmpty)
                          _buildManagerNote(reportContent!['message']),
                      ],
                    ),
                  ),
      ),
    );
  }

  // ميثود بناء ملاحظات المدير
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
          const Text("Manager Note:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.blueGrey)),
          const SizedBox(height: 4),
          Text(note, style: const TextStyle(fontStyle: FontStyle.italic, fontSize: 14)),
        ],
      ),
    );
  }

  // توليد الأعمدة ديناميكياً لتناسب أي كويري
  List<Map<String, String>> _generateColumns(List<dynamic> rows) {
    if (rows.isEmpty) return [];
    final firstRow = rows.first as Map<String, dynamic>;
    return firstRow.keys.map((key) => {
      'key': key,
      'label': key.replaceAll('_', ' ').toUpperCase(),
    }).toList();
  }
}

