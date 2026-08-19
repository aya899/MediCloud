import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Auth/cubit/patient_auth_cubit.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Auth/presentation/views/widgets/add_othe_condition_section.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Auth/presentation/views/widgets/cm_and_kg_text_fields.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Auth/presentation/views/widgets/custome_blood_type_dropdown.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Auth/presentation/views/widgets/health_conditions_list.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Auth/presentation/views/widgets/health_profile_header.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Auth/presentation/views/widgets/registeration_submit_button.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Auth/presentation/views/widgets/title_text.dart';

class Step3BodyMeasurements extends StatefulWidget {
  final VoidCallback onNext;
  const Step3BodyMeasurements({super.key, required this.onNext});

  @override
  State<Step3BodyMeasurements> createState() => _Step3BodyMeasurementsState();
}

class _Step3BodyMeasurementsState extends State<Step3BodyMeasurements> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _otherController = TextEditingController();
  bool _isAdding = false;

  @override
  void dispose() {
    _otherController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authCubit = context.read<PatientAuthCubit>();
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 30),
      child: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const TitleText(text: "Health Profile"),
            const SizedBox(height: 30),
            CmAndKgTextFields(
              heightController: authCubit.heightController,
              weightController: authCubit.weightController,
              heightValidator:
                  (val) => (val == null || val.isEmpty) ? "Enter height" : null,
              weightValidator:
                  (val) => (val == null || val.isEmpty) ? "Enter weight" : null,
            ),
            const SizedBox(height: 25),
            CustomBloodTypeDropdown(
              value: authCubit.bloodType,
              onChanged: (val) => authCubit.bloodType = val,
              validator: (val) => val == null ? "Select type" : null,
            ),
            const Divider(height: 40),
            HealthProfileHeader(
              onSelectAll: () {
                bool all = authCubit.healthConditions.values.every((v) => v);
                setState(() {
                  authCubit.healthConditions.updateAll((k, v) => !all);
                });
              },
            ),
            const SizedBox(height: 20),
            HealthConditionsList(
              conditions: authCubit.healthConditions,
              onChanged:
                  (cond, val) =>
                      setState(() => authCubit.healthConditions[cond] = val),
              onRemove: (cond) {
                if (![
                  "Diabetes",
                  "Hypertension",
                  "Smoker",
                  "Consumes Alcohol",
                ].contains(cond)) {
                  setState(() => authCubit.healthConditions.remove(cond));
                }
              },
            ),
            AddOtherConditionSection(
              isAdding: _isAdding,
              controller: _otherController,
              onToggle: (val) => setState(() => _isAdding = val),
              onAdd: (newC) {
                if (newC.isNotEmpty)
                  setState(() {
                    authCubit.healthConditions[newC] = true;
                    _isAdding = false;
                    _otherController.clear();
                  });
              },
            ),
            const SizedBox(height: 40),
            RegistrationSubmitButton(
              authCubit: authCubit,
              onPressed: () {
                if (_formKey.currentState!.validate()) {
                  authCubit.height =
                      double.tryParse(authCubit.heightController.text) ?? 0;
                  authCubit.weight =
                      double.tryParse(authCubit.weightController.text) ?? 0;
                  return true;
                }
                return false;
              },
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}