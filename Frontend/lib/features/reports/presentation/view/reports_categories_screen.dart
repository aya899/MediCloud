import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medi_cloud_app/Core/utils/app_router.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custome_inner_app_bar.dart';
import 'package:medi_cloud_app/constant.dart';
import '../../data/repos/reports_repo.dart';
import '../view_model/system_reports_cubit.dart';
import '../view_model/system_reports_state.dart';
import '../widgets/report_category_card.dart';

/// Main categories screen showing grouped report types.
///
/// Accepts a [UserRole] to filter which report categories are visible.
/// Used by all 3 roles — Patient, Doctor, Hospital — with the same codebase.
class ReportsCategoriesScreen extends StatelessWidget {
  final UserRole role;

  const ReportsCategoriesScreen({super.key, required this.role});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SystemReportsCubit(ReportsRepo(), role: role)..fetchReports(),
      child: _CategoriesBody(role: role),
    );
  }
}

class _CategoriesBody extends StatelessWidget {
  final UserRole role;
  const _CategoriesBody({required this.role});

  @override
  Widget build(BuildContext context) {
    // Only show AppBar with back button when NOT embedded in a tab
    // (Patient tab = no back button, Doctor tab = no back button,
    //  Hospital push = show back button)
    final bool isEmbeddedTab = role == UserRole.patient || role == UserRole.doctor;

    return Scaffold(
      backgroundColor: kBackgroundColor,
      appBar: CustomInnerAppBar(
        title: 'Reports',
        showBackButton: !isEmbeddedTab,
      ),
      body: BlocBuilder<SystemReportsCubit, SystemReportsState>(
        builder: (context, state) {
          // ── Loading ──
          if (state is SystemReportsLoading) {
            return const Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                CircularProgressIndicator(color: kPrimaryColor),
                SizedBox(height: 16),
                Text('Loading reports...', style: TextStyle(color: kGreyColor)),
              ]),
            );
          }

          // ── Error ──
          if (state is SystemReportsError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.error_outline, size: 48, color: Colors.grey.shade400),
                  const SizedBox(height: 12),
                  Text(
                    'Failed to load reports',
                    style: Styles.textStyle16Bold.copyWith(color: kDarkTextColor),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    state.message,
                    style: Styles.textStyle12.copyWith(color: kGreyColor),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: () => context.read<SystemReportsCubit>().fetchReports(),
                    icon: const Icon(Icons.refresh, size: 18),
                    label: const Text('Retry'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kPrimaryColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ]),
              ),
            );
          }

          // ── Loaded ──
          if (state is SystemReportsLoaded) {
            final cubit = context.read<SystemReportsCubit>();
            final filtered = cubit.getReportsForRole();
            final grouped = SystemReportsCubit.groupReportsByType(filtered, role: role);

            if (grouped.isEmpty) {
              return Center(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.folder_open_outlined, size: 56, color: Colors.grey.shade300),
                  const SizedBox(height: 14),
                  Text(
                    'No reports available',
                    style: Styles.textStyle16SemiBold.copyWith(color: kGreyColor),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Reports for your role will appear here.',
                    style: Styles.textStyle12.copyWith(color: kGreyColor),
                  ),
                ]),
              );
            }

            final categories = grouped.keys.toList();

            return RefreshIndicator(
              color: kPrimaryColor,
              onRefresh: () => context.read<SystemReportsCubit>().fetchReports(),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                child: GridView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    childAspectRatio: 1.05,
                  ),
                  itemCount: categories.length,
                  itemBuilder: (context, index) {
                    final type = categories[index];
                    final reports = grouped[type]!;
                    // Derive display name from the type key itself (safe for 0-report categories)
                    final displayName = _formatTypeName(type);

                    return ReportCategoryCard(
                      title: displayName,
                      reportCount: reports.length,
                      reportType: type,
                      onTap: () {
                        GoRouter.of(context).push(
                          AppRouter.kReportHistoryScreen,
                          extra: {
                            'title': displayName,
                            'reports': reports,
                          },
                        );
                      },
                    );
                  },
                ),
              ),
            );
          }

          // ── Initial / Fallback ──
          return const SizedBox.shrink();
        },
      ),
    );
  }

  /// Converts a snake_case `report_type` key to Title Case.
  /// e.g. `"weekly_connectivity_audit"` → `"Weekly Connectivity Audit"`
  static String _formatTypeName(String type) {
    if (type.isEmpty) return 'Unknown Report';
    return type
        .split('_')
        .map((w) => w.isEmpty ? '' : '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }
}
