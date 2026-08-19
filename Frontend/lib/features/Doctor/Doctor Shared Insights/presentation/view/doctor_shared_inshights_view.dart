// lib/features/Doctor/presentation/views/doctor_shared_insights_view.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custome_app_bar.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Shared%20Insights/cubit/doctor_shared_insights_cubit.dart';

class DoctorSharedInsightsView extends StatefulWidget {
  const DoctorSharedInsightsView({super.key});

  @override
  State<DoctorSharedInsightsView> createState() =>
      _DoctorSharedInsightsViewState();
}

class _DoctorSharedInsightsViewState extends State<DoctorSharedInsightsView> {
  @override
  void initState() {
    super.initState();
    context.read<DoctorSharedInsightsCubit>().fetchDoctorInbox();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
     appBar: const CustomAppBar(title: "Management Insights"),
      backgroundColor: const Color(0xffF8FAFF),
      body: BlocBuilder<DoctorSharedInsightsCubit, DoctorSharedInsightsState>(
        builder: (context, state) {
          if (state is DoctorSharedInsightsLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is DoctorSharedInsightsFailure) {
            return Center(
              child: Text(
                state.error,
                style: const TextStyle(color: Colors.red),
              ),
            );
          }

          if (state is DoctorSharedInsightsSuccess) {
            final reports = state.reports;
            if (reports.isEmpty) {
              return const Center(child: Text("No shared insights yet."));
            }

            return RefreshIndicator(
              onRefresh:
                  () =>
                      context
                          .read<DoctorSharedInsightsCubit>()
                          .fetchDoctorInbox(),
              child: ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: reports.length,
                itemBuilder: (context, index) {
                  final report = reports[index];
                  final bool isRead = report['is_read'] ?? false;

                  return Card(
                    elevation: 0,
                    margin: const EdgeInsets.only(bottom: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: Colors.grey.shade200),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      leading: CircleAvatar(
                        backgroundColor:
                            isRead
                                ? Colors.grey.shade100
                                : kPrimaryColor.withOpacity(0.1),
                        child: Icon(
                          Icons.analytics_outlined,
                          color: isRead ? Colors.grey : kPrimaryColor,
                        ),
                      ),
                      title: Text(
                        report['query_title'] ?? "Untitled Report",
                        style: TextStyle(
                          fontWeight:
                              isRead ? FontWeight.normal : FontWeight.bold,
                          color: isRead ? Colors.black87 : kPrimaryColor,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text("From: ${report['manager_name'] ?? 'Manager'}"),
                          Text(
                            DateFormat(
                              'dd MMM yyyy, hh:mm a',
                            ).format(DateTime.parse(report['sent_at'])),
                            style: const TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                      trailing:
                          isRead
                              ? const Icon(
                                Icons.check_circle_outline,
                                color: Colors.grey,
                                size: 18,
                              )
                              : const Icon(
                                Icons.mark_as_unread,
                                color: Colors.orange,
                                size: 18,
                              ),
                      onTap: () {
                        // الانتقال لصفحة التفاصيل
                        context.push(
                          '/doctorSharedReportDetailView',
                          extra: report['share_id'],
                        );
                      },
                    ),
                  );
                },
              ),
            );
          }
          return const SizedBox();
        },
      ),
    );
  }
}
