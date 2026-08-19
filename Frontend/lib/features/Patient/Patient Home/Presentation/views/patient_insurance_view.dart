import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custome_app_bar.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Presentation/views/widgets/insurance_details_body.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Presentation/views/widgets/make_claim_body.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Presentation/views/widgets/toggle_button_for_insurance.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/cubit/insurance_cubit.dart';

class InsuranceView extends StatefulWidget {
  const InsuranceView({super.key});

  @override
  State<InsuranceView> createState() => _InsuranceViewState();
}

class _InsuranceViewState extends State<InsuranceView> {
  bool isDetailsSelected = true;

  @override
  void initState() {
    super.initState();
    // نداء البيانات عند الفتح
    context.read<InsuranceCubit>().fetchInsuranceData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF8F9FB),
      body: Column(
        children: [
          const CustomAppBar(title: "Insurance"),
          const SizedBox(height: 20),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Expanded(
                  child: ToggleButton(
                    title: "Insurance details",
                    isSelected: isDetailsSelected,
                    onTap: () => setState(() => isDetailsSelected = true),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ToggleButton(
                    title: "Make claim",
                    isSelected: !isDetailsSelected,
                    onTap: () => setState(() => isDetailsSelected = false),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          Expanded(
            child: BlocBuilder<InsuranceCubit, InsuranceState>(
              builder: (context, state) {
                if (state is InsuranceLoading) {
                  return const Center(
                    child: CircularProgressIndicator(color: Color(0xff1C3E39)),
                  );
                } else if (state is InsuranceFailure) {
                  return Center(child: Text("Error: ${state.errMessage}"));
                } else if (state is InsuranceSuccess) {
                  // 👈 نمرر البيانات للـ Bodies مباشرة
                  return isDetailsSelected
                      ? InsuranceDetailsBody(benefits: state.benefits)
                      : MakeClaimBody(claims: state.claims);
                }
                return const Center(child: Text("Initializing..."));
              },
            ),
          ),
        ],
      ),
    );
  }
}
