import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medi_cloud_app/Core/utils/app_router.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custom_search_bar.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custome_inner_app_bar.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Patients/Data/data_model/doctor_patient_model.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Patients/Presentation/view_model/my_patients_cubit.dart';

class MyPatientsViewBody extends StatefulWidget {
  const MyPatientsViewBody({super.key});

  @override
  State<MyPatientsViewBody> createState() => _MyPatientsViewBodyState();
}

class _MyPatientsViewBodyState extends State<MyPatientsViewBody> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      context.read<MyPatientsCubit>().loadMore();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const CustomInnerAppBar(
          title: 'My Patients',
          showBackButton: false,
        ),

        // Search bar
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: CustomSearchBar(
            hintText: 'Search by name or national ID...',
            onChanged: (query) =>
                context.read<MyPatientsCubit>().searchPatients(query),
          ),
        ),

        // Patient list
        Expanded(
          child: BlocBuilder<MyPatientsCubit, MyPatientsState>(
            builder: (context, state) {
              if (state is MyPatientsLoading) {
                return const Center(
                  child: CircularProgressIndicator(color: kSecondaryColor),
                );
              }

              if (state is MyPatientsFailure) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.error_outline,
                            size: 48, color: Colors.red.shade300),
                        const SizedBox(height: 12),
                        Text(
                          state.errMessage,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.red),
                        ),
                        const SizedBox(height: 16),
                        TextButton(
                          onPressed: () =>
                              context.read<MyPatientsCubit>().fetchPatients(),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                );
              }

              if (state is MyPatientsSuccess) {
                if (state.patients.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.people_outline,
                            size: 56, color: Colors.grey.shade300),
                        const SizedBox(height: 12),
                        Text(
                          'No patients found',
                          style: Styles.textStyle14.copyWith(
                            color: kGreyColor,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  controller: _scrollController,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  itemCount: state.patients.length + (state.hasMore ? 1 : 0),
                  itemBuilder: (context, index) {
                    // Loading indicator at the bottom for pagination
                    if (index == state.patients.length) {
                      return const Padding(
                        padding: EdgeInsets.all(16),
                        child: Center(
                          child: SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: kSecondaryColor,
                            ),
                          ),
                        ),
                      );
                    }

                    final patient = state.patients[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _PatientCard(patient: patient),
                    );
                  },
                );
              }

              return const SizedBox.shrink();
            },
          ),
        ),
      ],
    );
  }
}

/// Reusable patient card for the My Patients list.
class _PatientCard extends StatelessWidget {
  final DoctorPatientModel patient;

  const _PatientCard({required this.patient});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push(
        AppRouter.kPatientDoctorProfileView,
        extra: patient.patientId,
      ),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: kWhiteColor,
          borderRadius: AppDecorations.borderRadius20,
          boxShadow: const [AppDecorations.defaultShadow],
        ),
        child: Row(
          children: [
            // Avatar
            Container(
              height: 48,
              width: 48,
              decoration: BoxDecoration(
                color: kSecondaryColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  patient.firstName.isNotEmpty
                      ? patient.firstName[0].toUpperCase()
                      : '?',
                  style: Styles.textStyle20Bold.copyWith(
                    color: kSecondaryColor,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),

            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    patient.fullName,
                    style: Styles.textStyle16Bold.copyWith(
                      color: kDarkTextColor,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: kBackgroundColor,
                      borderRadius: AppDecorations.borderRadius10,
                    ),
                    child: Text(
                      patient.nationalId,
                      style: Styles.textStyle10Bold.copyWith(
                        color: kSecondaryColor,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // View button
            ElevatedButton(
              onPressed: () => context.push(
                AppRouter.kPatientDoctorProfileView,
                extra: patient.patientId,
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: kSecondaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: AppDecorations.borderRadius20,
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 8,
                ),
                elevation: 0,
              ),
              child: Text(
                'view',
                style: Styles.textStyle16Bold.copyWith(
                  color: kWhiteColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
