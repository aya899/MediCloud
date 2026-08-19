import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import '../../../view_model/patient_report_requests_cubit.dart';
import '../../../view_model/patient_report_requests_state.dart';
import '../../../../Data/models/patient_report_request_model.dart';
import 'report_request_card.dart';
import 'request_report_bottom_sheet.dart';

class HealthReportTab extends StatefulWidget {
  const HealthReportTab({super.key});

  @override
  State<HealthReportTab> createState() => _HealthReportTabState();
}

class _HealthReportTabState extends State<HealthReportTab> {
  String _selectedFilter = 'All';
  DateTimeRange? _customDateRange;

  final List<String> _filterOptions = [
    'All',
    'Last 7 Days',
    'Last 30 Days',
    'Custom Date'
  ];

  @override
  void initState() {
    super.initState();
    // Fetch requests when tab is opened
    context.read<PatientReportRequestsCubit>().fetchRequests();
  }

  void _showRequestBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (bottomSheetContext) => RequestReportBottomSheet(
        onRequest: () {
          context.read<PatientReportRequestsCubit>().requestMedicalReport();
        },
      ),
    );
  }

  Future<void> _selectCustomDateRange() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: kPrimaryColor,
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _customDateRange = picked;
        _selectedFilter = 'Custom Date';
      });
    } else if (_selectedFilter == 'Custom Date' && _customDateRange == null) {
      // Revert if cancelled and no custom date previously selected
      setState(() {
        _selectedFilter = 'All';
      });
    }
  }

  List<PatientReportRequestModel> _filterRequests(List<PatientReportRequestModel> requests) {
    if (_selectedFilter == 'All') return requests;

    final now = DateTime.now();
    return requests.where((req) {
      final requestedAt = req.requestedAt;

      if (_selectedFilter == 'Last 7 Days') {
        final diff = now.difference(requestedAt).inDays;
        return diff <= 7;
      } else if (_selectedFilter == 'Last 30 Days') {
        final diff = now.difference(requestedAt).inDays;
        return diff <= 30;
      } else if (_selectedFilter == 'Custom Date' && _customDateRange != null) {
        return requestedAt.isAfter(_customDateRange!.start.subtract(const Duration(days: 1))) &&
               requestedAt.isBefore(_customDateRange!.end.add(const Duration(days: 1)));
      }
      return true;
    }).toList();
  }

  Future<bool?> _showDeleteConfirmationDialog(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Delete Request?',
          style: Styles.textStyle20Bold.copyWith(color: kShadePrimaryColor),
        ),
        content: Text(
          'Are you sure you want to permanently remove this request from your history?',
          style: Styles.textStyle14.copyWith(color: kGreyColor, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(
              'Cancel',
              style: Styles.textStyle16.copyWith(color: kPrimaryColor),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(
              'Delete',
              style: Styles.textStyle16.copyWith(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: BlocConsumer<PatientReportRequestsCubit, PatientReportRequestsState>(
        listener: (context, state) {
          if (state is PatientReportActionSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message), backgroundColor: Colors.green),
            );
          } else if (state is PatientReportRequestsError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message), backgroundColor: kErrorColor),
            );
          }
        },
        builder: (context, state) {
          if (state is PatientReportRequestsLoading || state is PatientReportActionLoading) {
            return const Center(child: CircularProgressIndicator(color: kPrimaryColor));
          }

          if (state is PatientReportRequestsError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  'Error loading requests:\n${state.message}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            );
          }

          List<PatientReportRequestModel> allRequests = [];
          if (state is PatientReportRequestsLoaded) {
            allRequests = state.requests;
          }

          final filteredRequests = _filterRequests(allRequests);

          return Column(
            children: [
              // Filter Bar
              if (allRequests.isNotEmpty || _selectedFilter != 'All')
                Container(
                  height: 60,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _filterOptions.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final option = _filterOptions[index];
                      final isSelected = option == _selectedFilter;

                      return GestureDetector(
                        onTap: () {
                          if (option == 'Custom Date') {
                            _selectCustomDateRange();
                          } else {
                            setState(() {
                              _selectedFilter = option;
                            });
                          }
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                          decoration: BoxDecoration(
                            color: isSelected ? kPrimaryColor : Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isSelected ? kPrimaryColor : kGreyColor.withOpacity(0.3),
                            ),
                          ),
                          child: Center(
                            child: Text(
                              option,
                              style: Styles.textStyle14.copyWith(
                                color: isSelected ? Colors.white : kGreyColor,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

              // Content List
              Expanded(
                child: filteredRequests.isEmpty && state is PatientReportRequestsLoaded
                    ? Center(
                        child: Text(
                          _selectedFilter == 'All' 
                              ? 'No report requests yet' 
                              : 'No requests found for this filter',
                          style: const TextStyle(
                            fontSize: 16,
                            color: kGreyColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.only(top: 8, left: 16, right: 16, bottom: 80),
                        itemCount: filteredRequests.length,
                        itemBuilder: (context, index) {
                          final request = filteredRequests[index];
                          return Dismissible(
                            key: Key(request.requestId.toString()),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              margin: const EdgeInsets.only(bottom: 16),
                              padding: const EdgeInsets.symmetric(horizontal: 24),
                              decoration: BoxDecoration(
                                color: Colors.redAccent,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              alignment: Alignment.centerRight,
                              child: const Icon(
                                Icons.delete_outline,
                                color: Colors.white,
                                size: 32,
                              ),
                            ),
                            confirmDismiss: (direction) async {
                              return await _showDeleteConfirmationDialog(context);
                            },
                            onDismissed: (direction) {
                              context.read<PatientReportRequestsCubit>().deleteRequest(request.requestId);
                            },
                            child: ReportRequestCard(
                              request: request,
                              onCancel: () {
                                context.read<PatientReportRequestsCubit>().cancelRequest(request.requestId);
                              },
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 20.0, right: 8.0),
        child: FloatingActionButton(
          onPressed: _showRequestBottomSheet,
          backgroundColor: kPrimaryColor,
          elevation: 4,
          shape: const CircleBorder(),
          child: const Icon(Icons.add, color: Colors.white, size: 28),
        ),
      ),
    );
  }
}