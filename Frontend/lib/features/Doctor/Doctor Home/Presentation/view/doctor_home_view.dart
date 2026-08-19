import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medi_cloud_app/Core/utils/app_router.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/Core/notifications/doctor/presentation/view_model/doctor_notification_cubit.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custome_app_bar.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Home/cubit/doctor_profile_appearance_cubit.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Home/cubit/doctor_home_badge_cubit.dart';
import 'package:medi_cloud_app/features/Doctor/doctor_alerts/data/repos/doctor_alerts_repo.dart';
import 'package:medi_cloud_app/features/Doctor/doctor_decisions_history/data/repos/doctor_decisions_repo.dart';
import 'package:medi_cloud_app/features/Doctor/doctor_decisions_history/presentation/view_model/doctor_decisions_cubit.dart';
import 'package:medi_cloud_app/features/Doctor/doctor_care_plans_history/data/repos/doctor_care_plans_repo.dart';
import 'package:medi_cloud_app/features/Doctor/doctor_care_plans_history/presentation/view_model/doctor_care_plans_cubit.dart';
import 'package:medi_cloud_app/features/Doctor/doctor_requests_history/data/repos/doctor_requests_repo.dart';
import 'package:medi_cloud_app/features/Doctor/doctor_requests_history/presentation/view_model/doctor_requests_cubit.dart';
// ✅ 1. ضفنا الامبورت بتاع الكيوبيت الخاص بالطلبات
import 'package:medi_cloud_app/features/Doctor/Doctor%20Requests/cubit/doctor_follow_up_cubit.dart';

class DoctorHomeView extends StatelessWidget {
  const DoctorHomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create:
              (context) =>
                  DoctorHomeBadgeCubit(DoctorAlertsRepo())..fetchBadgeCount(),
        ),
        BlocProvider(
          create:
              (context) =>
                  DoctorDecisionsCubit(DoctorDecisionsRepo())..fetchDecisions(),
        ),
        BlocProvider(
          create:
              (context) =>
                  DoctorCarePlansCubit(DoctorCarePlansRepo())..fetchCarePlans(),
        ),
        BlocProvider(
          create:
              (context) =>
                  DoctorRequestsCubit(DoctorRequestsRepo())..fetchRequests(),
        ),
        // ✅ 2. وفرنا الـ Cubit هنا عشان الـ Home تقدر تقرأ منه الداتا
        BlocProvider(
          create: (context) => DoctorFollowUpCubit()..fetchPendingRequests(),
        ),
      ],
      child: Builder(
        builder: (context) {
          return Scaffold(
            backgroundColor: kBackgroundColor,
            appBar: PreferredSize(
              preferredSize: const Size.fromHeight(90.0),
              child: BlocBuilder<
                DoctorProfileAppearanceCubit,
                DoctorProfileAppearanceState
              >(
                builder: (context, state) {
                  String lastName = 'Doctor';
                  if (state is DoctorProfileAppearanceSuccess) {
                    lastName = state.doctor.lastName;
                  } else if (state is DoctorProfileAppearanceUpdating) {
                    lastName = state.doctor.lastName;
                  }
                  return CustomHomeAppbar(
                    title: 'Dr. $lastName',
                    subtitle: 'Welcome back,',
                    trailingIcon: BlocBuilder<
                      DoctorNotificationCubit,
                      DoctorNotificationState
                    >(
                      builder: (context, notifState) {
                        int unreadCount = 0;
                        if (notifState is DoctorNotificationSuccess) {
                          unreadCount = notifState.unreadCount;
                        }
                        return Stack(
                          alignment: Alignment.center,
                          clipBehavior: Clip.none,
                          children: [
                            GestureDetector(
                              onTap:
                                  () => GoRouter.of(
                                    context,
                                  ).push(AppRouter.kDoctorNotificationView),
                              child: const Icon(
                                Icons.notifications_none_rounded,
                                color: kDarkTextColor,
                                size: 28,
                              ),
                            ),
                            if (unreadCount > 0)
                              Positioned(
                                right: -4,
                                top: -4,
                                child: GestureDetector(
                                  onTap:
                                      () => GoRouter.of(
                                        context,
                                      ).push(AppRouter.kDoctorNotificationView),
                                  child: Container(
                                    padding: const EdgeInsets.all(2),
                                    decoration: const BoxDecoration(
                                      color: kErrorColor,
                                      shape: BoxShape.circle,
                                    ),
                                    constraints: const BoxConstraints(
                                      minWidth: 16,
                                      minHeight: 16,
                                    ),
                                    child: Center(
                                      child: Text(
                                        unreadCount > 99
                                            ? '99+'
                                            : '$unreadCount',
                                        style: Styles.textStyle10Bold.copyWith(
                                          color: kWhiteColor,
                                          fontSize: 9,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                  );
                },
              ),
            ),
            body: RefreshIndicator(
              color: kPrimaryColor,
              onRefresh: () async {
                await Future.wait([
                  context.read<DoctorHomeBadgeCubit>().fetchBadgeCount(),
                  context.read<DoctorDecisionsCubit>().fetchDecisions(
                    refresh: true,
                  ),
                  context.read<DoctorCarePlansCubit>().fetchCarePlans(
                    refresh: true,
                  ),
                  context.read<DoctorRequestsCubit>().fetchRequests(
                    refresh: true,
                  ),
                  context.read<DoctorNotificationCubit>().fetchNotifications(),
                  // ✅ 3. ضفناها في الريفريش عشان لو الدكتور سحب الشاشة لتحت تتحدث
                  context.read<DoctorFollowUpCubit>().fetchPendingRequests(),
                ]);
              },
              child: SafeArea(
                child: CustomScrollView(
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.all(20),
                      sliver: SliverList(
                        delegate: SliverChildListDelegate([
                          const SizedBox(height: 10),

                          // ── Emergency Alerts Card ──
                          BlocBuilder<
                            DoctorHomeBadgeCubit,
                            DoctorHomeBadgeState
                          >(
                            builder: (context, state) {
                              String countText = 'Loading...';
                              String subtitle = 'Checking emergency status';
                              if (state is DoctorHomeBadgeSuccess) {
                                countText = '${state.count} Active';
                                subtitle =
                                    '${state.count} patients need immediate action';
                              } else if (state is DoctorHomeBadgeFailure) {
                                countText = 'Error';
                                subtitle = 'Failed to load details';
                              }

                              return _PriorityCard(
                                onTap: () async {
                                  await GoRouter.of(
                                    context,
                                  ).push(AppRouter.kDoctorAlertsView);
                                  if (context.mounted) {
                                    context
                                        .read<DoctorHomeBadgeCubit>()
                                        .fetchBadgeCount();
                                  }
                                },
                                iconWidget: Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: kErrorColor.withOpacity(0.1),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.emergency,
                                    color: kErrorColor,
                                    size: 24,
                                  ),
                                ),
                                title: 'EMERGENCY ALERTS',
                                titleColor: kErrorColor,
                                countText: countText,
                                subtitle: subtitle,
                              );
                            },
                          ),

                          const SizedBox(height: 14),

                          // ── Follow-up Requests Card ──
                          // ✅ 4. لفينا الكارت بـ BlocBuilder عشان يقرا الرقم من الـ State
                          BlocBuilder<DoctorFollowUpCubit, DoctorFollowUpState>(
                            builder: (context, state) {
                              String countText = '...';
                              String subtitle = 'Loading...';

                              if (state is DoctorFollowUpSuccess) {
                                int count = state.pendingRequests.length;
                                countText = '$count New';
                                subtitle = '$count patients pending review';
                              } else if (state is DoctorFollowUpFailure) {
                                countText = 'Error';
                                subtitle = 'Could not load requests';
                              }

                              return _PriorityCard(
                                onTap: () async {
                                  await GoRouter.of(context).push(
                                    AppRouter
                                        .kNewPatientFollowUpRequestMainScreen,
                                  );
                                  // تحديث الرقم أول ما نرجع من صفحة الطلبات (لو وافق/رفض حد)
                                  if (context.mounted) {
                                    context
                                        .read<DoctorFollowUpCubit>()
                                        .fetchPendingRequests();
                                  }
                                },
                                iconWidget: Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: kPrimaryColor.withOpacity(0.1),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.calendar_month,
                                    color: kPrimaryColor,
                                    size: 24,
                                  ),
                                ),
                                title: 'FOLLOW-UP REQUESTS',
                                titleColor: kPrimaryColor,
                                countText: countText,
                                subtitle: subtitle,
                              );
                            },
                          ),

                          const SizedBox(height: 30),

                          // ── Recent Activity Header ──
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Recent Activity',
                                style: Styles.textStyle20Bold.copyWith(
                                  color: kDarkTextColor,
                                ),
                              ),
                              Text(
                                'View All',
                                style: Styles.textStyle14.copyWith(
                                  color: kPrimaryColor,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 18),

                          // ── Decisions History Card ──
                          BlocBuilder<
                            DoctorDecisionsCubit,
                            DoctorDecisionsState
                          >(
                            builder: (context, state) {
                              String subtitle = "...";
                              if (state is DoctorDecisionsSuccess) {
                                subtitle = "${state.response.total} Sessions";
                              } else if (state is DoctorDecisionsFailure) {
                                subtitle = "Error";
                              }
                              return _HistoryListTile(
                                onTap:
                                    () => GoRouter.of(
                                      context,
                                    ).push(AppRouter.kDoctorDecisionsView),
                                icon: Icons.psychology_outlined,
                                title: 'DECISIONS HISTORY',
                                subtitle: subtitle,
                              );
                            },
                          ),

                          const SizedBox(height: 14),

                          // ── Bottom row: Care Plans + Requests ──
                          Row(
                            children: [
                              Expanded(
                                child: BlocBuilder<
                                  DoctorCarePlansCubit,
                                  DoctorCarePlansState
                                >(
                                  builder: (context, state) {
                                    String subtitle = "...";
                                    if (state is DoctorCarePlansSuccess) {
                                      subtitle =
                                          "${state.response.total} Plans";
                                    } else if (state
                                        is DoctorCarePlansFailure) {
                                      subtitle = "Error";
                                    }
                                    return _HistoryGridCard(
                                      onTap:
                                          () => GoRouter.of(context).push(
                                            AppRouter.kDoctorCarePlansView,
                                          ),
                                      icon: Icons.description_outlined,
                                      title: 'CARE PLANS\nHISTORY',
                                      subtitle: subtitle,
                                      isDark: true,
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: BlocBuilder<
                                  DoctorRequestsCubit,
                                  DoctorRequestsState
                                >(
                                  builder: (context, state) {
                                    String subtitle = "...";
                                    if (state is DoctorRequestsSuccess) {
                                      subtitle =
                                          "${state.response.total} Reports";
                                    } else if (state is DoctorRequestsFailure) {
                                      subtitle = "Error";
                                    }
                                    return _HistoryGridCard(
                                      onTap:
                                          () => GoRouter.of(
                                            context,
                                          ).push(AppRouter.kDoctorRequestsView),
                                      icon: Icons.assignment_outlined,
                                      title: 'REQUESTS\nHISTORY',
                                      subtitle: subtitle,
                                      isDark: false,
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 100),
                        ]),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// ── PRIVATE WIDGETS (كما هي بدون تعديل) ──────────────────────────────────────────
// ═══════════════════════════════════════════════════════════════════════════════

class _PriorityCard extends StatelessWidget {
  final VoidCallback onTap;
  final Widget iconWidget;
  final String title;
  final Color titleColor;
  final String countText;
  final String subtitle;

  const _PriorityCard({
    required this.onTap,
    required this.iconWidget,
    required this.title,
    required this.titleColor,
    required this.countText,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppDecorations.borderRadius16,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: kWhiteColor,
          borderRadius: AppDecorations.borderRadius16,
          boxShadow: const [AppDecorations.defaultShadow],
        ),
        child: Row(
          children: [
            iconWidget,
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Styles.textStyle12.copyWith(
                      color: titleColor,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    countText,
                    style: Styles.textStyle22Bold.copyWith(
                      color: kDarkTextColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: Styles.textStyle12.copyWith(color: kGreyColor),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: kGreyColor, size: 24),
          ],
        ),
      ),
    );
  }
}

class _HistoryListTile extends StatelessWidget {
  final VoidCallback onTap;
  final IconData icon;
  final String title;
  final String subtitle;

  const _HistoryListTile({
    required this.onTap,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppDecorations.borderRadius16,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: kWhiteColor,
          borderRadius: AppDecorations.borderRadius16,
          boxShadow: const [AppDecorations.defaultShadow],
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: kBackgroundColor,
                borderRadius: AppDecorations.borderRadius14,
              ),
              child: Icon(icon, color: kDarkTextColor, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Styles.textStyle14.copyWith(
                      color: kDarkTextColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: Styles.textStyle12.copyWith(color: kPrimaryColor),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward, color: kGreyColor, size: 20),
          ],
        ),
      ),
    );
  }
}

class _HistoryGridCard extends StatelessWidget {
  final VoidCallback onTap;
  final IconData icon;
  final String title;
  final String subtitle;
  final bool isDark;

  const _HistoryGridCard({
    required this.onTap,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = isDark ? kSecondaryColor : kWhiteColor;
    final textColor = isDark ? kWhiteColor : kDarkTextColor;
    final subtitleColor = isDark ? kWhiteColor : kPrimaryColor;
    final iconBg = isDark ? kWhiteOpacity20 : kBackgroundColor;
    final iconColor = isDark ? kWhiteColor : kPrimaryColor;

    return InkWell(
      onTap: onTap,
      borderRadius: AppDecorations.borderRadius16,
      child: Container(
        padding: const EdgeInsets.all(16),
        height: 160,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: AppDecorations.borderRadius16,
          boxShadow: const [AppDecorations.defaultShadow],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: AppDecorations.borderRadius12,
              ),
              child: Icon(icon, color: iconColor, size: 22),
            ),
            const Spacer(),
            Text(
              title,
              style: Styles.textStyle12.copyWith(
                color: textColor,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.3,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: Styles.textStyle12.copyWith(color: subtitleColor),
            ),
          ],
        ),
      ),
    );
  }
}
