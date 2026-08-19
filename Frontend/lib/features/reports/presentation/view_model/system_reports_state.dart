import '../../data/models/system_report_model.dart';

/// Base state for the [SystemReportsCubit].
abstract class SystemReportsState {}

/// Initial state — no data loaded yet.
class SystemReportsInitial extends SystemReportsState {}

/// Data is being fetched from the backend.
class SystemReportsLoading extends SystemReportsState {}

/// All reports have been successfully loaded.
///
/// [allReports] holds the unfiltered list. The cubit provides
/// helper methods to filter by role and group by type.
class SystemReportsLoaded extends SystemReportsState {
  final List<SystemReportModel> allReports;
  SystemReportsLoaded(this.allReports);
}

/// An error occurred during data fetching.
class SystemReportsError extends SystemReportsState {
  final String message;
  SystemReportsError(this.message);
}
