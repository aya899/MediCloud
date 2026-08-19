import 'package:medi_cloud_app/features/Patient/Patient%20Live%20Vitals/Presentation/view_model/live_vitals_cubit.dart';

import 'package:medi_cloud_app/features/Patient/Patient%20Live%20Vitals/Data/repos/live_vitals_repo.dart';

/// Extends [LiveVitalsCubit] so it emits the same state types.
/// This lets [GenericVitalsChart] (which uses BlocBuilder<LiveVitalsCubit, ...>)
/// receive events from this cubit when provided via BlocProvider<DoctorVitalsCubit>.
/// No logic changes needed — the chart just works.
///
/// TODO: Replace with dedicated RPCs when backend is ready:
///   - get_patient_heart_insights_dynamic
///   - get_patient_symptom_summary
///   - get_patient_session_history
class DoctorVitalsCubit extends LiveVitalsCubit {
  DoctorVitalsCubit() : super(LiveVitalsRepo());
}
