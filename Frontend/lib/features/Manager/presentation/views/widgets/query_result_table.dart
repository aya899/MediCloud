import 'package:flutter/material.dart';

import 'package:medi_cloud_app/features/Manager/cubit/manger_cubit.dart';
import 'package:medi_cloud_app/features/Manager/presentation/views/widgets/query_result_actions.dart';

class QueryResultTable extends StatelessWidget {
  final MangerState state;
  final Color headerColor;
  final Color rowColor;
  final bool showActions; // 👈 متغير للتحكم في ظهور الأزرار

  const QueryResultTable({
    super.key,
    required this.state,
    required this.headerColor,
    required this.rowColor,
    this.showActions = true, // 👈 القيمة الافتراضية تظهر الأزرار
  });

  @override
  Widget build(BuildContext context) {
    if (state is MangerLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state is MangerFailure) {
      return Center(
        child: Text(
          (state as MangerFailure).error,
          style: const TextStyle(color: Colors.red),
        ),
      );
    }

    if (state is MangerSuccess) {
      final data = (state as MangerSuccess).data;
      final rows = data['rows'] as List;
      final columns = data['columns'] as List;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // --- منطقة الجدول ---
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SingleChildScrollView(
                    child: DataTable(
                      headingRowColor: WidgetStateProperty.all(headerColor),
                      dataRowColor: WidgetStateProperty.all(rowColor),
                      columnSpacing: 15,
                      horizontalMargin: 10,
                      headingRowHeight: 40,
                      dataRowHeight: 45,
                      columns:
                          columns.map((col) {
                            return DataColumn(
                              label: Text(
                                col['label'],
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11,
                                ),
                              ),
                            );
                          }).toList(),
                      rows:
                          rows.map((row) {
                            return DataRow(
                              cells:
                                  columns.map((col) {
                                    final value = row[col['key']].toString();
                                    return DataCell(
                                      _buildCellContent(col['key'], value),
                                    );
                                  }).toList(),
                            );
                          }).toList(),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // --- 👈 هنا بنقرر نظهر الأزرار ولا لأ بناءً على الـ Boolean ---
          if (showActions) ...[
            const SizedBox(height: 20),
            QueryResultActions(state: state), // الـ Widget المفصولة
          ],

          const SizedBox(height: 10),
        ],
      );
    }

    return const Center(
      child: Text(
        "Select a query to see the report",
        style: TextStyle(color: Colors.grey, fontSize: 16),
      ),
    );
  }

  // ميثود تنسيق محتوى الخلية (Badges)
  Widget _buildCellContent(String key, String value) {
    if (key == 'severity' || key == 'status' || key == 'reading_status') {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
        decoration: BoxDecoration(
          color: _getBadgeColor(value).withOpacity(0.1),
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: _getBadgeColor(value).withOpacity(0.4)),
        ),
        child: Text(
          value.toUpperCase(),
          style: TextStyle(
            color: _getBadgeColor(value),
            fontSize: 9,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
    }
    return Text(
      value,
      style: const TextStyle(
        fontSize: 10,
        color: Colors.black87,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  Color _getBadgeColor(String value) {
    value = value.toLowerCase();
    if (value.contains('high') ||
        value.contains('critical') ||
        value.contains('rejected')) {
      return Colors.red;
    }
    if (value.contains('medium') || value.contains('warning')) {
      return Colors.orange;
    }
    if (value.contains('active') ||
        value.contains('success') ||
        value.contains('normal')) {
      return Colors.blue;
    }
    return Colors.grey;
  }
}
