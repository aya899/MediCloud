// lib/features/Hospital/presentation/views/hospital_shared_insights_view.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custome_app_bar.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart'; // 👈 ضيف المكتبة دي لتنسيق التاريخ
import 'package:medi_cloud_app/features/Hospital/Hospital%20Shared%20Insights/cubit/hospital_shared_insights_cubit.dart';

class HospitalSharedInsightsView extends StatefulWidget {
  const HospitalSharedInsightsView({super.key});

  @override
  State<HospitalSharedInsightsView> createState() =>
      _HospitalSharedInsightsViewState();
}

class _HospitalSharedInsightsViewState
    extends State<HospitalSharedInsightsView> {
  @override
  void initState() {
    super.initState();
    context.read<HospitalSharedInsightsCubit>().fetchHospitalInbox();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
    appBar: const CustomAppBar(title: "Management Insights"),
      backgroundColor: const Color(0xffF8FAFF),
      body: BlocBuilder<
        HospitalSharedInsightsCubit,
        HospitalSharedInsightsState
      >(
        builder: (context, state) {
          if (state is HospitalSharedInsightsLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is HospitalSharedInsightsFailure) {
            return Center(
              child: Text(
                state.error,
                style: const TextStyle(color: Colors.red),
              ),
            );
          }

          if (state is HospitalSharedInsightsSuccess) {
            final reports = state.reports;
            if (reports.isEmpty) {
              return const Center(
                child: Text("No insights shared with the hospital yet."),
              );
            }

            return RefreshIndicator(
              onRefresh:
                  () =>
                      context
                          .read<HospitalSharedInsightsCubit>()
                          .fetchHospitalInbox(),
              child: ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: reports.length,
                itemBuilder: (context, index) {
                  final report = reports[index];
                  final bool isRead = report['is_read'] ?? false;

                  // 🕒 تنسيق التاريخ بشكل احترافي
                  String formattedDate = "";
                  if (report['sent_at'] != null) {
                    DateTime dt = DateTime.parse(report['sent_at']);
                    formattedDate = DateFormat(
                      'dd MMM yyyy, hh:mm a',
                    ).format(dt);
                  }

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
                          Icons.business_center_outlined,
                          color: isRead ? Colors.grey : kPrimaryColor,
                        ),
                      ),
                      title: Text(
                        report['query_title'] ?? "Hospital Report",
                        style: TextStyle(
                          fontWeight:
                              isRead ? FontWeight.normal : FontWeight.bold,
                          color:
                              isRead ? Colors.black87 : const Color(0xff1A4B61),
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text(
                            "From: ${report['sender_name'] ?? 'Management'}",
                            style: const TextStyle(fontSize: 13),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              const Icon(
                                Icons.access_time,
                                size: 12,
                                color: Colors.grey,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                formattedDate,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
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
                        context.push(
                          '/hospitalSharedReportDetailView',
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
