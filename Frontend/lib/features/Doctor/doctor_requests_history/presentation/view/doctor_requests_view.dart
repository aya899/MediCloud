import 'package:flutter/material.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custome_inner_app_bar.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custom_standard_tab_bar.dart';
import 'package:medi_cloud_app/constant.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medi_cloud_app/Core/utils/app_router.dart';
import 'package:medi_cloud_app/features/Doctor/doctor_requests_history/data/models/doctor_medical_request_model.dart';
import 'package:medi_cloud_app/features/Doctor/doctor_requests_history/data/repos/doctor_requests_repo.dart';
import 'package:medi_cloud_app/features/Doctor/doctor_requests_history/presentation/view_model/doctor_requests_cubit.dart';

class DoctorRequestsView extends StatefulWidget {
  const DoctorRequestsView({super.key});

  @override
  State<DoctorRequestsView> createState() => _DoctorRequestsViewState();
}

class _DoctorRequestsViewState extends State<DoctorRequestsView> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late DoctorRequestsCubit _cubit;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _cubit = DoctorRequestsCubit(DoctorRequestsRepo())..fetchRequests();
    
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        _cubit.fetchRequests(tabIndex: _tabController.index);
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _cubit,
      child: Scaffold(
        backgroundColor: kBackgroundColor,
        appBar: CustomInnerAppBar(
          title: 'Requests History',
          bottom: CustomStandardTabBar(
            controller: _tabController,
            tabs: const [
              'Pending',
              'Processing',
              'Sent',
            ],
            margin: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          ),
        ),
        body: BlocBuilder<DoctorRequestsCubit, DoctorRequestsState>(
          builder: (context, state) {
            if (state is DoctorRequestsLoading && !state.isPagination) {
               return const Center(child: CircularProgressIndicator(color: kPrimaryColor));
            } else if (state is DoctorRequestsFailure) {
               return Center(child: Text(state.error, style: const TextStyle(color: Colors.red)));
            } else if (state is DoctorRequestsSuccess) {
               final requests = state.response.requests;
               if (requests.isEmpty) {
                 return Center(
                   child: Text("No ${state.activeTabStatus} requests.", 
                    style: const TextStyle(color: Colors.grey, fontSize: 16)),
                 );
               }
               return TabBarView(
                 controller: _tabController,
                 children: [
                   _RequestList(requests: requests, status: 'Pending'),
                   _RequestList(requests: requests, status: 'Processing'),
                   _RequestList(requests: requests, status: 'Sent'),
                 ],
               );
            }
            return const SizedBox();
          },
        ),
      ),
    );
  }
}

// ── List Widget ──────────────────────────────────────────────────────────────

class _RequestList extends StatelessWidget {
  final List<DoctorMedicalRequestModel> requests;
  final String status;

  const _RequestList({required this.requests, required this.status});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(20),
      itemCount: requests.length,
      separatorBuilder: (_, __) => const SizedBox(height: 14),
      itemBuilder: (context, index) {
        return _RequestCard(request: requests[index], status: status);
      },
    );
  }
}

// ── Card Widget ──────────────────────────────────────────────────────────────

class _RequestCard extends StatelessWidget {
  final DoctorMedicalRequestModel request;
  final String status;

  const _RequestCard({required this.request, required this.status});

  Color get _statusColor {
    switch (status) {
      case 'Pending':
        return const Color(0xFFFFA726); // Amber
      case 'Processing':
        return kSecondaryColor; // Blue
      case 'Sent':
        return kPrimaryColor; // Teal/Green
      default:
        return kGreyColor;
    }
  }

  String get _statusLabel {
    switch (status) {
      case 'Sent':
        return 'Completed';
      default:
        return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: AppDecorations.borderRadius16,
        boxShadow: const [AppDecorations.defaultShadow],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Row 1: Hospital + Status ──
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: kSecondaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.local_hospital_outlined,
                  color: kSecondaryColor,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      request.hospital.name,
                      style: Styles.textStyle14.copyWith(
                        color: kDarkTextColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Medical Report',
                      style: Styles.textStyle12.copyWith(color: kGreyColor),
                    ),
                  ],
                ),
              ),
              // Status badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: _statusColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _statusLabel,
                  style: Styles.textStyle12.copyWith(
                    color: _statusColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Divider(color: kGreyColor.withOpacity(0.15), height: 1),

          const SizedBox(height: 12),

          // ── Row 2: Patient + Date ──
          Row(
            children: [
              Icon(Icons.person_outline, size: 16, color: kGreyColor),
              const SizedBox(width: 4),
              Text(
                request.patient.fullName,
                style: Styles.textStyle14.copyWith(color: kDarkTextColor),
              ),
              const Spacer(),
              Icon(Icons.calendar_today_outlined, size: 14, color: kGreyColor),
              const SizedBox(width: 4),
              Text(
                request.requestedAt.split('T').first,
                style: Styles.textStyle12.copyWith(color: kGreyColor),
              ),
            ],
          ),

          // ── Action Button ──
          if (status == 'Pending') ...[
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              height: 40,
              child: OutlinedButton.icon(
                onPressed: () {
                  context.read<DoctorRequestsCubit>().cancelRequest(request.requestId);
                },
                icon: const Icon(Icons.close, size: 16),
                label: const Text('Cancel Request'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFE53935),
                  side: const BorderSide(
                    color: Color(0xFFE53935),
                    width: 1.2,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  textStyle: Styles.textStyle14.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],

          if (status == 'Sent') ...[
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              height: 40,
              child: ElevatedButton.icon(
                onPressed: () {
                   if (request.hasReport && request.reportUrl != null) {
                     GoRouter.of(context).push(AppRouter.kCustomPdfView, extra: {'pdfUrl': request.reportUrl, 'title': 'Test Result Document'});
                   } else {
                     ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Report PDF is empty.')));
                   }
                },
                icon: const Icon(Icons.picture_as_pdf_outlined, size: 16),
                label: const Text('View Report PDF'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: kPrimaryColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  elevation: 0,
                  textStyle: Styles.textStyle14.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
