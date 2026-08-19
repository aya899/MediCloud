import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custom_standard_tab_bar.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custome_inner_app_bar.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Patients/admitted_patients/cubit/admitted_patient_profile_cubit.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Patients/admitted_patients/cubit/admitted_patietns_test_results_cubit.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Patients/admitted_patients/presentation/view/widgets/hospital_patient_profile_details_view.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Patients/admitted_patients/presentation/view/patient_report_item_view.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Patients/admitted_patients/presentation/view/test_results_item_view.dart';

// 🚀 ضيف مسار الـ import بتاع الـ CustomStandardTabBar هنا
// import 'مسار_الملف/custom_standard_tab_bar.dart';

class HospitalPatientProfileScreenView extends StatefulWidget {
  final String patientId;
  const HospitalPatientProfileScreenView({super.key, required this.patientId});

  @override
  State<HospitalPatientProfileScreenView> createState() =>
      _HospitalPatientProfileScreenViewState();
}

class _HospitalPatientProfileScreenViewState
    extends State<HospitalPatientProfileScreenView>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);

    // نداء الـ RPC عند فتح الشاشة
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<AdmittedPatientProfileCubit>().fetchPatientFullProfile(
          widget.patientId,
        );
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<
      AdmittedPatientProfileCubit,
      AdmittedPatientProfileState
    >(
      builder: (context, state) {
        return Scaffold(
          backgroundColor: const Color(0xffF8F9FB),
          appBar: const CustomInnerAppBar(title: "Patient Profile"),
          body: Column(
            children: [
              if (state is AdmittedPatientProfileLoading)
                const Expanded(
                  child: Center(
                    child: CircularProgressIndicator(color: kPrimaryColor),
                  ),
                )
              else if (state is AdmittedPatientProfileFailure)
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          color: Colors.red,
                          size: 48,
                        ),
                        const SizedBox(height: 16),
                        Text(state.errMessage, textAlign: TextAlign.center),
                        const SizedBox(height: 24),
                        ElevatedButton(
                          onPressed:
                              () => context
                                  .read<AdmittedPatientProfileCubit>()
                                  .fetchPatientFullProfile(widget.patientId),
                          child: const Text("Retry"),
                        ),
                      ],
                    ),
                  ),
                )
              else if (state is AdmittedPatientProfileSuccess) ...[
                CustomStandardTabBar(
                    controller: _tabController,
                    tabs: const ["Profile", "Test Results", "Reports"],
                  ),
                
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      HospitalPatientProfileDetailsView(profile: state.profile),

                      // ✅ تغليف تابة التحاليل بالكيوبيت بتاعها
                      BlocProvider(
                        create:
                            (context) =>
                                AdmittedPatientLabResultsCubit()
                                  ..fetchLabResults(widget.patientId),
                        child: const TestResultsItemView(),
                      ),

                      const PatientReportItemView(),
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
