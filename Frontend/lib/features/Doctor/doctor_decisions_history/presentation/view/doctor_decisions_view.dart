import 'package:flutter/material.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custome_inner_app_bar.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custom_standard_tab_bar.dart';
import 'package:medi_cloud_app/constant.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/features/Doctor/doctor_decisions_history/data/models/doctor_decision_history_model.dart';
import 'package:medi_cloud_app/features/Doctor/doctor_decisions_history/data/repos/doctor_decisions_repo.dart';
import 'package:medi_cloud_app/features/Doctor/doctor_decisions_history/presentation/view_model/doctor_decisions_cubit.dart';

class DoctorDecisionsView extends StatefulWidget {
  const DoctorDecisionsView({super.key});

  @override
  State<DoctorDecisionsView> createState() => _DoctorDecisionsViewState();
}

class _DoctorDecisionsViewState extends State<DoctorDecisionsView> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => DoctorDecisionsCubit(DoctorDecisionsRepo())..fetchDecisions(),
      child: _DoctorDecisionsContent(tabController: _tabController),
    );
  }
}

class _DoctorDecisionsContent extends StatelessWidget {
  final TabController tabController;
  const _DoctorDecisionsContent({required this.tabController});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomInnerAppBar(
        title: 'Decisions History',
        bottom: CustomStandardTabBar(
          controller: tabController,
          tabs: const ['All', 'ER', 'No ER'],
          onTap: (index) {
            // Need to trigger rebuild to show filtered results
            (context as Element).markNeedsBuild();
          },
          margin: const EdgeInsets.fromLTRB(20, 0, 20, 12),
        ),
      ),
      body: BlocBuilder<DoctorDecisionsCubit, DoctorDecisionsState>(
        builder: (context, state) {
          if (state is DoctorDecisionsLoading && !state.isPagination) {
            return const Center(child: CircularProgressIndicator(color: kPrimaryColor));
          } else if (state is DoctorDecisionsFailure) {
            return Center(child: Text(state.error, style: const TextStyle(color: kErrorColor)));
          } else if (state is DoctorDecisionsSuccess) {
            var decisions = state.response.decisions;
            
            // Filter based on tab index
            if (tabController.index == 1) {
              decisions = decisions.where((d) => d.decision == 'ER').toList();
            } else if (tabController.index == 2) {
              decisions = decisions.where((d) => d.decision != 'ER').toList();
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Total: ${state.response.total}', 
                        style: Styles.textStyle14.copyWith(color: kGreyColor)),
                      Row(
                        children: [
                          Text('ER: ${state.response.totalER}', 
                            style: Styles.textStyle14.copyWith(color: Colors.red, fontWeight: FontWeight.bold)),
                          const SizedBox(width: 10),
                          Text('No ER: ${state.response.totalNoER}', 
                            style: Styles.textStyle14.copyWith(color: kPrimaryColor, fontWeight: FontWeight.bold)),
                        ],
                      )
                    ],
                  ),
                ),
                if (decisions.isEmpty)
                  const Expanded(
                    child: Center(
                      child: Text("No decisions history.", 
                        style: TextStyle(color: Colors.grey, fontSize: 16)),
                    ),
                  )
                else
                  Expanded(
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                      itemCount: decisions.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 14),
                      itemBuilder: (context, index) {
                        return _DecisionCard(decision: decisions[index]);
                      },
                    ),
                  ),
              ],
            );
          }
          return const SizedBox();
        },
      ),
    );
  }
}


class _DecisionCard extends StatelessWidget {
  final DoctorDecisionHistoryModel decision;
  const _DecisionCard({required this.decision});

  @override
  Widget build(BuildContext context) {
    final bool sentToER = decision.decision == 'ER';
    final statusColor =
        sentToER ? kErrorColor : kPrimaryColor;
    final statusText = sentToER ? 'Sent to ER' : 'No ER Needed';
    final statusIcon =
        sentToER ? Icons.local_hospital : Icons.check_circle_outline;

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
          // ── Row 1: Name + Status Tag ──
          Row(
            children: [
              // Avatar placeholder
              CircleAvatar(
                radius: 22,
                backgroundColor: kPrimaryColor.withOpacity(0.1),
                child: Text(
                  decision.patient.name.isNotEmpty ? decision.patient.name[0] : 'P',
                  style: Styles.textStyle18Bold.copyWith(color: kPrimaryColor),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      decision.patient.name,
                      style: Styles.textStyle16SemiBold.copyWith(
                        color: kDarkTextColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Age ${decision.patient.age} • ${decision.patient.bloodType ?? '-'}',
                      style: Styles.textStyle12.copyWith(color: kGreyColor),
                    ),
                  ],
                ),
              ),
              // Status tag
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(statusIcon, size: 14, color: statusColor),
                    const SizedBox(width: 4),
                    Text(
                      statusText,
                      style: Styles.textStyle12.copyWith(
                        color: statusColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // ── Divider ──
          Divider(color: kGreyColor.withOpacity(0.15), height: 1),

          const SizedBox(height: 14),

          // ── Row 2: Date/Time + Vitals ──
          Row(
            children: [
              Icon(Icons.calendar_today_outlined, size: 14, color: kGreyColor),
              const SizedBox(width: 6),
              Text(
                decision.decidedAt.split('T').first,
                style: Styles.textStyle12.copyWith(color: kGreyColor),
              ),
              const Spacer(),
              // Heart Rate
              const Icon(Icons.favorite_outline, size: 14, color: kErrorColor),
              const SizedBox(width: 4),
              Text(
                '${decision.heartRate ?? '--'} bpm',
                style: Styles.textStyle12.copyWith(
                  color: kDarkTextColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 14),
              // SpO2
              Icon(Icons.water_drop_outlined, size: 14, color: kPrimaryColor),
              const SizedBox(width: 4),
              Text(
                '${decision.bloodOxygen ?? '--'}%',
                style: Styles.textStyle12.copyWith(
                  color: kDarkTextColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
