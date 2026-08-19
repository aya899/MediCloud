// lib/features/Patient/Patient Shared Insights/presentation/view/shared_report_detail_view.dart

import 'package:flutter/material.dart';
import 'package:medi_cloud_app/features/Manager/cubit/manger_cubit.dart';
import 'package:medi_cloud_app/features/Manager/presentation/views/widgets/manager_logo_header.dart';
import 'package:medi_cloud_app/features/Manager/presentation/views/widgets/query_result_table.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Shared%20Insights/cubit/pateint_shared_insights_cubit.dart';


class SharedReportDetailView extends StatefulWidget {
  final Map<String, dynamic> reportData;

  const SharedReportDetailView({super.key, required this.reportData});

  @override
  State<SharedReportDetailView> createState() => _SharedReportDetailViewState();
}

class _SharedReportDetailViewState extends State<SharedReportDetailView> {
  Map<String, dynamic>? fullReport;
  bool isLoading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    _loadReportDetails();
  }

  // جلب البيانات التفصيلية من سوبابيز
  void _loadReportDetails() async {
    final cubit = PateintSharedInsightsCubit();
    final result = await cubit.fetchSingleReport(widget.reportData['share_id']);

    if (mounted) {
      setState(() {
        if (result != null) {
          fullReport = result;
        } else {
          error = "Could not load report details.";
        }
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color kHeaderBlue = Color(0xff1A4B61);
    const Color kRowBlue = Color(0xffF4F9FF);

    // استخدام البيانات الجديدة (الكاملة) إذا وجدت، وإلا نعتمد على الأساسية
    final displayData = fullReport ?? widget.reportData;

    // سحب الصفوف من المفتاح الصحيح 'query_payload' أو 'payload'
    final List<dynamic> rows =
        displayData['query_payload'] ?? displayData['payload'] ?? [];
    final List<dynamic> columns = _generateColumns(rows);

    final mockState = MangerSuccess(
      data: {
        'query_title': displayData['query_title'] ?? 'Report Detail',
        'rows': rows,
        'columns': columns,
      },
    );

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: kHeaderBlue),
        title: Text(
          displayData['query_title'] ?? "Detail",
          style: const TextStyle(
            color: kHeaderBlue,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child:
            isLoading
                ? const Center(
                  child: CircularProgressIndicator(),
                ) // لودينج أثناء جلب الجدول
                : Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 10,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const ManagerLogosHeader(),
                      const SizedBox(height: 20),
                      Expanded(
                        child:
                            rows.isEmpty
                                ? Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(
                                        Icons.folder_open,
                                        size: 50,
                                        color: Colors.grey,
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        error ??
                                            "No data rows found in this report.",
                                      ),
                                    ],
                                  ),
                                )
                                : QueryResultTable(
                                  state: mockState,
                                  headerColor: kHeaderBlue,
                                  rowColor: kRowBlue,
                                  showActions: false,
                                ),
                      ),

                      // عرض رسالة المدير إذا وجدت
                      if (displayData['message'] != null &&
                          displayData['message'].toString().isNotEmpty)
                        _buildNote(displayData['message']),
                    ],
                  ),
                ),
      ),
    );
  }

  Widget _buildNote(dynamic msg) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Color(0xffF4F9FF),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        "Manager Note: $msg",
        style: const TextStyle(fontStyle: FontStyle.italic),
      ),
    );
  }

  List<Map<String, String>> _generateColumns(List<dynamic> rows) {
    if (rows.isEmpty) return [];
    try {
      final firstRow = rows.first as Map<String, dynamic>;
      return firstRow.keys
          .map(
            (key) => {
              'key': key,
              'label': key.replaceAll('_', ' ').toUpperCase(),
            },
          )
          .toList();
    } catch (e) {
      return [];
    }
  }
}
