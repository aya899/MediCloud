import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custome_app_bar.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Home/Presentation/view/widgets/Custome_expansion_card.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Home/Presentation/view/widgets/info_field.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Patients/admitted_patients/cubit/admitted_patient_insurance_details_cubit.dart';

class InsuranceDetailsView extends StatefulWidget {
  final String patientId;
  const InsuranceDetailsView({super.key, required this.patientId});

  @override
  State<InsuranceDetailsView> createState() => _InsuranceDetailsViewState();
}

class _InsuranceDetailsViewState extends State<InsuranceDetailsView> {
  @override
  void initState() {
    super.initState();
    context.read<AdmittedPatientInsuranceDetailsCubit>().fetchInsuranceDetails(
      widget.patientId,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF8F9FB),
      body: BlocBuilder<
        AdmittedPatientInsuranceDetailsCubit,
        AdmittedPatientInsuranceDetailsState
      >(
        builder: (context, state) {
          return Column(
            children: [
              const CustomAppBar(title: "Insurance Details"),
              if (state is AdmittedPatientInsuranceDetailsLoading)
                const Expanded(
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (state is AdmittedPatientInsuranceDetailsFailure)
                Expanded(child: Center(child: Text(state.errMessage)))
              else if (state is AdmittedPatientInsuranceDetailsSuccess)
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      //Policy Information
                      CustomExpansionCard(
                        title: "Policy Information",
                        content: Column(
                          children: [
                            InfoField(
                              label: "Insurance Number",
                              value:
                                  state.insurance.coverage?.insuranceNumber ??
                                  'N/A',
                            ),
                            InfoField(
                              label: "Plan Type",
                              value:
                                  state.insurance.coverage?.planType ?? 'N/A',
                            ),
                            InfoField(
                              label: "Expiry Date",
                              value:
                                  state.insurance.coverage?.expiryDate ?? 'N/A',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      //Insurance Provider
                      CustomExpansionCard(
                        title: "Insurance Provider",
                        content: Column(
                          children: [
                            InfoField(
                              label: "Company Name",
                              value: state.insurance.provider?.name ?? 'N/A',
                            ),
                            InfoField(
                              label: "Contact Phone",
                              value:
                                  state.insurance.provider?.contactPhone ??
                                  'N/A',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      //Coverage Benefits
                      CustomExpansionCard(
                        title: "Coverage Benefits",
                        content: Column(
                          children:
                              state.insurance.benefits
                                  .map(
                                    (benefit) => InfoField(
                                      label: benefit.benefitName,
                                      value:
                                          "${benefit.description} (${benefit.coveragePercentage}%)",
                                    ),
                                  )
                                  .toList(),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
