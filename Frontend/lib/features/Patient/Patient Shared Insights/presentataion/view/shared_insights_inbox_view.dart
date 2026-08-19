import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custome_app_bar.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/Core/utils/app_router.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Shared%20Insights/cubit/pateint_shared_insights_cubit.dart';

class SharedInsightsInboxView extends StatefulWidget {
  const SharedInsightsInboxView({super.key});

  @override
  State<SharedInsightsInboxView> createState() =>
      _SharedInsightsInboxViewState();
}

class _SharedInsightsInboxViewState extends State<SharedInsightsInboxView> {
  void _showActivationDialog(
    BuildContext context,
    Map<String, dynamic> report,
    PateintSharedInsightsCubit cubit,
  ) {
    bool isActivating = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              title: const Row(
                children: [
                  Icon(Icons.lock_clock, color: Colors.orange, size: 28),
                  SizedBox(width: 10),
                  Text(
                    "Secure Activation",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                ],
              ),
              content: const Text(
                "This report is encrypted and protected. \n\nDo not generate the QR Code unless the authorized party is present and ready to scan. The access link will expire exactly 30 minutes after generation.",
                style: TextStyle(fontSize: 14, height: 1.5),
              ),
              actions: [
                TextButton(
                  onPressed:
                      isActivating ? null : () => Navigator.pop(dialogContext),
                  child: const Text(
                    "Cancel",
                    style: TextStyle(
                      color: Colors.grey,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kPrimaryColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed:
                      isActivating
                          ? null
                          : () async {
                            setDialogState(() => isActivating = true);

                            final sessionData = await cubit
                                .activateReportSession(
                                  report['share_id'].toString(),
                                );

                            if (dialogContext.mounted) {
                              Navigator.pop(dialogContext);

                              if (sessionData != null) {
                                context
                                    .push(
                                      AppRouter.kQrDisplayView,
                                      extra: {
                                        'reportTitle':
                                            report['query_title'] ??
                                            "Medical Report",
                                        'shareId':
                                            report['share_id'].toString(),
                                        'rawToken': sessionData['raw_token'],
                                        'expiresAtString':
                                            sessionData['expires_at'],
                                      },
                                    )
                                    .then((_) {
                                      // 🚀 تحديث الشاشة بعد الرجوع عشان الـ Badge يتغير لـ Active
                                      setState(() {});
                                    });
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      "Failed to activate session. Please try again.",
                                    ),
                                  ),
                                );
                              }
                            }
                          },
                  child:
                      isActivating
                          ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                          : const Text(
                            "Generate & View",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // 🚀 دالة لرسم الـ Badge الخاص بالحالة
  Widget _buildStatusBadge(bool isActive, bool isRead) {
    if (isActive) {
      // 🚀 خلينا شكلها زرار بارز عشان اليوزر يفهم إنه يقدر يدوس ويرجع للـ QR
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.orange,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.orange.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.qr_code_scanner, color: Colors.white, size: 16),
            SizedBox(width: 6),
            Text(
              "View QR",
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      );
    } else if (isRead) {
      // حالة: التقرير تمت قراءته (أو التوكن اتحرق)
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.done_all, color: Colors.grey, size: 14),
            SizedBox(width: 4),
            Text(
              "Seen",
              style: TextStyle(
                color: Colors.grey,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      );
    } else {
      // حالة: تقرير جديد لم يفتح بعد
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: kPrimaryColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.fiber_new, color: kPrimaryColor, size: 16),
            SizedBox(width: 4),
            Text(
              "New",
              style: TextStyle(
                color: kPrimaryColor,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => PateintSharedInsightsCubit()..fetchMyInsights(),
      child: Scaffold(
        backgroundColor: kBackgroundColor,
        appBar: const CustomAppBar(title: "Management Insights"),
        body: BlocBuilder<
          PateintSharedInsightsCubit,
          PateintSharedInsightsState
        >(
          builder: (context, state) {
            if (state is PateintSharedInsightsLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is PateintSharedInsightsFailure) {
              return Center(child: Text(state.error));
            }
            if (state is PateintSharedInsightsSuccess) {
              if (state.reports.isEmpty) {
                return const Center(child: Text("No reports received yet."));
              }

              final cubit = context.read<PateintSharedInsightsCubit>();

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: state.reports.length,
                itemBuilder: (context, index) {
                  final report = state.reports[index];
                  final String shareId = report['share_id'].toString();
                  final bool isRead = report['is_read'] ?? false;

                  // 🚀 التحقق من حالة الكاش لرسم الـ Badge وتحديد الأكشن
                  final cachedSession = cubit.getCachedSession(shareId);
                  final bool isActive = cachedSession != null;

                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(16),
                      leading: CircleAvatar(
                        backgroundColor:
                            isActive
                                ? Colors.orange.shade50
                                : const Color(0xffF4F9FF),
                        child: Icon(
                          Icons.qr_code_scanner,
                          color: isActive ? Colors.orange : kPrimaryColor,
                        ),
                      ),
                      title: Text(
                        report['query_title'] ?? "Untitled Report",
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          "From: ${report['sender_name']}\nSent: ${report['sent_at']}",
                          style: const TextStyle(height: 1.4),
                        ),
                      ),
                      // 🚀 وضع الـ Badge الجديد
                      trailing: _buildStatusBadge(isActive, isRead),
                      onTap: () {
                        if (isActive) {
                          // 🚀 فتح الـ QR فوراً لو لسه شغال
                          context
                              .push(
                                AppRouter.kQrDisplayView,
                                extra: {
                                  'reportTitle':
                                      report['query_title'] ?? "Medical Report",
                                  'shareId': shareId,
                                  'rawToken': cachedSession['raw_token'],
                                  'expiresAtString':
                                      cachedSession['expires_at'],
                                },
                              )
                              .then((_) {
                                setState(
                                  () {},
                                ); // تحديث الشاشة بعد الرجوع لاحتمالية انتهاء الوقت
                              });
                        } else {
                          // إظهار التحذير لو جديد أو منتهي
                          _showActivationDialog(context, report, cubit);
                        }
                      },
                    ),
                  );
                },
              );
            }
            return const SizedBox();
          },
        ),
      ),
    );
  }
}
