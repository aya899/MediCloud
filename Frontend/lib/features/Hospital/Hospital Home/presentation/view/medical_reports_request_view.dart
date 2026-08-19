import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medi_cloud_app/Core/utils/app_router.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custom_standard_tab_bar.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custome_inner_app_bar.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Home/cubit/medical_report_requests_cubit.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Home/presentation/view%20model/medical_report_requests_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
class MedicalReportRequestsView extends StatelessWidget {
  const MedicalReportRequestsView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => MedicalReportRequestsCubit()..fetchRequests(),
      // ✅ الـ Builder ده هو اللي بيحل المشكلة بيخلق context جديد تحت الـ Provider
      child: Builder(
        builder: (context) {
          return DefaultTabController(
            length: 6,
            child: Scaffold(
              backgroundColor: const Color(0xffF8FAFA),
            appBar: CustomInnerAppBar(
                title: 'Report Requests',
                bottom: CustomStandardTabBar(
                  margin: EdgeInsets.zero,
                  isScrollable: true, 
                  tabs: const [
                    "All",
                    "Pending",
                    "Processing",
                    "Success",
                    "Rejected",
                    "Cancelled",
                  ],
                  onTap: (index) {
                    final statusList = [
                      null,
                      'pending',
                      'processing',
                      'sent',
                      'rejected',
                      'cancelled',
                    ];
                    context.read<MedicalReportRequestsCubit>().fetchRequests(
                      status: statusList[index],
                    );
                  },
                ),
              ),
              body: BlocBuilder<
                MedicalReportRequestsCubit,
                MedicalReportRequestsState
              >(
                builder: (context, state) {
                  if (state is MedicalReportRequestsLoading) {
                    return const Center(
                      child: CircularProgressIndicator(color: kSecondaryColor),
                    );
                  }
                  if (state is MedicalReportRequestsFailure) {
                    return Center(child: Text(state.errMessage));
                  }

                  List<MedicalReportRequestModel> requests =
                      (state is MedicalReportRequestsSuccess)
                          ? state.requests
                          : [];
                  if (requests.isEmpty) {
                    return const Center(child: Text("No requests found"));
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: requests.length,
                    itemBuilder: (context, index) {
                      final request = requests[index];
                      return BlocBuilder<
                        MedicalReportRequestsCubit,
                        MedicalReportRequestsState
                      >(
                        builder: (context, actionState) {
                          final isLoading =
                              actionState is MedicalReportActionLoading &&
                              actionState.requestId == request.requestId;
                          return RequestCard(
                            request: request,
                            isActionLoading: isLoading,
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}

class RequestCard extends StatefulWidget {
  final MedicalReportRequestModel request;
  final bool isActionLoading;
  const RequestCard({
    super.key,
    required this.request,
    this.isActionLoading = false,
  });

  @override
  State<RequestCard> createState() => _RequestCardState();
}

class _RequestCardState extends State<RequestCard> {
  bool isPdfDownloading = false;

  Future<void> _handleViewReport() async {
    if (widget.request.reportPdfUrl == null ||
        widget.request.reportPdfUrl!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Error: PDF path is empty in database")),
      );
      return;
    }

    setState(() => isPdfDownloading = true);

    try {
      final String signedUrl = await Supabase.instance.client.storage
          .from('medical-reports')
          .createSignedUrl(widget.request.reportPdfUrl!, 3600);

      if (mounted) {
        GoRouter.of(context).push(
          AppRouter.kCustomPdfView,
          extra: {
            'pdfUrl': signedUrl,
            'title': 'Report: ${widget.request.patient.fullName}',
          },
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error generating PDF link: ${e.toString()}")),
        );
      }
    } finally {
      if (mounted) setState(() => isPdfDownloading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final actions = widget.request.availableActions;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                widget.request.patient.fullName,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                ),
              ),
              _buildStatusChip(widget.request.status),
            ],
          ),
          const SizedBox(height: 20),
          if (widget.isActionLoading)
            const Center(
              child: CircularProgressIndicator(color: kSecondaryColor),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (actions.contains("processing"))
                  _buildButton(
                    context,
                    label: "Processing",
                    color: Colors.orange,
                    isFullWidth: true,
                    onPressed:
                        () => context
                            .read<MedicalReportRequestsCubit>()
                            .respondToRequest(
                              requestId: widget.request.requestId,
                              action: 'processing',
                            ),
                  ),
                if (actions.contains("generate_report"))
                  _buildButton(
                    context,
                    label: "Generate",
                    color: Colors.green,
                    isFullWidth: true,
                    onPressed:
                        () => context
                            .read<MedicalReportRequestsCubit>()
                            .respondToRequest(
                              requestId: widget.request.requestId,
                              action: 'sent',
                            ),
                  ),
                if (widget.request.status == 'sent')
                  _buildButton(
                    context,
                    // 🚀 تم تغيير النص هنا لـ View فقط
                    label: isPdfDownloading ? "Loading..." : "View",
                    color: const Color(0xff415FA6),
                    isFullWidth: true,
                    onPressed: isPdfDownloading ? () {} : _handleViewReport,
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildButton(
    BuildContext context, {
    required String label,
    required Color color,
    required VoidCallback onPressed,
    bool isFullWidth = false,
  }) {
    final button = ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      child: Text(label, style: const TextStyle(color: Colors.white)),
    );
    return isFullWidth
        ? SizedBox(width: double.infinity, child: button)
        : button;
  }

  Widget _buildStatusChip(String status) {
    Color color = status == 'sent' ? Colors.green : Colors.orange;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
