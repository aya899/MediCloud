import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:medi_cloud_app/Core/utils/app_router.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custome_inner_app_bar.dart';
import 'package:medi_cloud_app/Core/utils/widgets/generic_report_card.dart';
import 'package:medi_cloud_app/constant.dart';
import '../../data/models/system_report_model.dart';

/// Displays a chronological list of reports for a specific category.
///
/// Receives the category title and pre-filtered+sorted report list
/// from the categories screen via GoRouter `extra`.
class ReportHistoryScreen extends StatefulWidget {
  /// The human-readable category name displayed in the AppBar.
  final String title;

  /// Reports for this category, pre-sorted by date descending.
  final List<SystemReportModel> reports;

  const ReportHistoryScreen({
    super.key,
    required this.title,
    required this.reports,
  });

  @override
  State<ReportHistoryScreen> createState() => _ReportHistoryScreenState();
}

class _ReportHistoryScreenState extends State<ReportHistoryScreen> {
  String _selectedFilter = 'All';
  DateTime? _customDate;

  List<SystemReportModel> get filteredReports {
    final now = DateTime.now();
    return widget.reports.where((report) {
      if (_selectedFilter == 'All') {
        return true;
      } else if (_selectedFilter == 'Last 7 Days') {
        final difference = now.difference(report.reportDate).inDays;
        return difference <= 7;
      } else if (_selectedFilter == 'Last 30 Days') {
        final difference = now.difference(report.reportDate).inDays;
        return difference <= 30;
      } else if (_selectedFilter == 'Custom Date' && _customDate != null) {
        return report.reportDate.year == _customDate!.year &&
               report.reportDate.month == _customDate!.month &&
               report.reportDate.day == _customDate!.day;
      }
      return true;
    }).toList();
  }

  Future<void> _pickCustomDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _customDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: kPrimaryColor,
              onPrimary: Colors.white,
              onSurface: kDarkTextColor,
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedDate != null) {
      setState(() {
        _selectedFilter = 'Custom Date';
        _customDate = pickedDate;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final displayReports = filteredReports;

    return Scaffold(
      backgroundColor: kBackgroundColor,
      appBar: CustomInnerAppBar(title: widget.title),
      body: Column(
        children: [
          _buildFilterBar(),
          Expanded(
            child: displayReports.isEmpty
                ? Center(
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Icon(Icons.folder_off_outlined,
                          size: 48, color: Colors.grey.shade300),
                      const SizedBox(height: 12),
                      Text(
                        'No reports generated yet for this category or filter.',
                        style: Styles.textStyle16SemiBold
                            .copyWith(color: kGreyColor),
                        textAlign: TextAlign.center,
                      ),
                    ]),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                    itemCount: displayReports.length,
                    itemBuilder: (context, index) {
                      final report = displayReports[index];
                      return GenericReportCard(
                        title: report.displayName,
                        date: report.formattedDate,
                        icon: Icons.picture_as_pdf_rounded,
                        accentColor: kPrimaryColor,
                        onOpenPdf: () {
                          // Guard: prevent blank PDF screens for missing/invalid URLs
                          if (report.pdfUrl.isEmpty ||
                              !report.pdfUrl.startsWith('http')) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: const Text(
                                    'PDF file is not available for this report yet.'),
                                behavior: SnackBarBehavior.floating,
                                backgroundColor: kPrimaryColor,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            );
                            return;
                          }

                          GoRouter.of(context).push(
                            AppRouter.kCustomPdfView,
                            extra: {
                              'pdfUrl': report.pdfUrl,
                              'title': report.displayName,
                            },
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterBar() {
    final filters = ['All', 'Last 7 Days', 'Last 30 Days', 'Custom Date'];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: kBackgroundColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: filters.map((filter) {
            final isSelected = _selectedFilter == filter;
            return Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: FilterChip(
                label: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (filter == 'Custom Date') ...[
                      Icon(
                        Icons.calendar_month,
                        size: 16,
                        color: isSelected ? Colors.white : kPrimaryColor,
                      ),
                      const SizedBox(width: 4),
                    ],
                    Text(
                      filter,
                      style: TextStyle(
                        color: isSelected ? Colors.white : kDarkTextColor,
                        fontWeight:
                            isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
                selected: isSelected,
                selectedColor: kPrimaryColor,
                backgroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(
                    color: isSelected ? kPrimaryColor : Colors.grey.shade300,
                  ),
                ),
                onSelected: (selected) {
                  if (filter == 'Custom Date') {
                    _pickCustomDate();
                  } else {
                    setState(() {
                      _selectedFilter = filter;
                    });
                  }
                },
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
