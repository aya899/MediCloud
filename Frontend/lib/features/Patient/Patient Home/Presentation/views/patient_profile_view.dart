import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custome_app_bar.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Presentation/views/widgets/custome_profile_field.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Presentation/views/widgets/custome_profile_image.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Presentation/views/widgets/custome_save_button.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/cubit/patient_profile_appearance_cubit.dart';

class PatientProfileView extends StatefulWidget {
  const PatientProfileView({super.key});

  @override
  State<PatientProfileView> createState() => _PatientProfileViewState();
}

class _PatientProfileViewState extends State<PatientProfileView> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController emergencyController = TextEditingController();
  final TextEditingController heightController = TextEditingController();
  final TextEditingController weightController = TextEditingController();

  String? selectedBloodType;
  bool hasDiabetes = false;
  bool hasHypertension = false;
  bool isSmoker = false;
  bool isDataInitialized = false;

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    emergencyController.dispose();
    heightController.dispose();
    weightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create:
          (context) => PatientProfileAppearanceCubit()..fetchPatientProfile(),
      child: Scaffold(
        backgroundColor: kBackgroundColor,
        body: BlocBuilder<
          PatientProfileAppearanceCubit,
          PatientProfileAppearanceState
        >(
          builder: (context, state) {
            if (state is PatientProfileAppearanceLoading) {
              return const Center(
                child: CircularProgressIndicator(color: kPrimaryColor),
              );
            }

            if (state is PatientProfileAppearanceSuccess ||
                state is PatientProfileAppearanceUpdating) {
              final cubit = context.read<PatientProfileAppearanceCubit>();
              final patient =
                  (state is PatientProfileAppearanceSuccess)
                      ? state.patient
                      : (state as PatientProfileAppearanceUpdating).patient;

              // ✅ تهيئة البيانات والتأكد من الـ Emergency Phone
              if (!isDataInitialized) {
                nameController.text = patient.fullName;
                emailController.text = patient.email;
                phoneController.text = patient.phoneNumber;
                emergencyController.text =
                    patient.emergencyContactInfo ?? ""; // تأكد من الاسم هنا
                heightController.text = patient.height.toInt().toString();
                weightController.text = patient.weight.toInt().toString();
                selectedBloodType = patient.bloodType;
                hasDiabetes = patient.healthConditions["Diabetes"] ?? false;
                hasHypertension =
                    patient.healthConditions["Hypertension"] ?? false;
                isSmoker = patient.healthConditions["Smoker"] ?? false;
                isDataInitialized = true;
              }

              return Column(
                children: [
                  CustomAppBar(
                    title: "Profile",
                    showEditIcon: true,
                    editIcon: cubit.isEditing ? Icons.close : null,
                    onEditTap: () {
                      setState(() {
                        isDataInitialized =
                            false; // مهم عشان يرجع الداتا الأصلية لو كنسل
                        cubit.toggleEditing();
                      });
                    },
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CustomeProfileImage(
                            photoUrl: patient.photoUrl,
                            isEditing: cubit.isEditing,
                          ),
                          const SizedBox(height: 10),
                          Center(
                            child: Text(
                              "Patient ID: ${patient.id?.substring(0, 8)}",
                              style: Styles.textStyle16.copyWith(
                                color: Colors.grey,
                              ),
                            ),
                          ),

                          _buildSectionTitle("Personal Information"),
                          customeProfileField(
                            label: "Full Name",
                            hint: "Full Name",
                            controller: nameController,
                            readOnly: !cubit.isEditing,
                          ),
                          customeProfileField(
                            label: "National ID",
                            hint: "National ID",
                            controller: TextEditingController(
                              text: patient.nationalId,
                            ),
                            readOnly: true,
                          ),

                          _buildSectionTitle("Contact Details"),
                          customeProfileField(
                            label: "Email",
                            hint: "Email",
                            controller: emailController,
                            readOnly: true,
                          ),
                          customeProfileField(
                            label: "Phone Number",
                            hint: "Phone",
                            controller: phoneController,
                            readOnly: !cubit.isEditing,
                            isPhone: true,
                          ),
                        
                          _buildSectionTitle("Biometrics"),
                          Row(
                            children: [
                              Expanded(
                                child: customeProfileField(
                                  label: "Height (cm)",
                                  hint: "170",
                                  controller: heightController,
                                  readOnly: !cubit.isEditing,
                                  isPhone: true,
                                ),
                              ),
                              const SizedBox(width: 15),
                              Expanded(
                                child: customeProfileField(
                                  label: "Weight (kg)",
                                  hint: "70",
                                  controller: weightController,
                                  readOnly: !cubit.isEditing,
                                  isPhone: true,
                                ),
                              ),
                            ],
                          ),

                          _buildSectionTitle("Medical Background"),
                          const Text(
                            "Blood Type",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 10),
                          DropdownButtonFormField<String>(
                            value: selectedBloodType,
                            decoration: InputDecoration(
                              filled: true,
                              fillColor:
                                  !cubit.isEditing
                                      ? const Color(0xffF5F5F5)
                                      : Colors.white,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide.none,
                              ),
                            ),
                            items:
                                [
                                      "A+",
                                      "A-",
                                      "B+",
                                      "B-",
                                      "AB+",
                                      "AB-",
                                      "O+",
                                      "O-",
                                    ]
                                    .map(
                                      (t) => DropdownMenuItem(
                                        value: t,
                                        child: Text(t),
                                      ),
                                    )
                                    .toList(),
                            onChanged:
                                cubit.isEditing
                                    ? (val) =>
                                        setState(() => selectedBloodType = val)
                                    : null,
                          ),

                          const SizedBox(height: 20),
                          _buildSwitchRow(
                            "Diabetes",
                            hasDiabetes,
                            (v) => setState(() => hasDiabetes = v),
                            cubit.isEditing,
                          ),
                          _buildSwitchRow(
                            "Hypertension",
                            hasHypertension,
                            (v) => setState(() => hasHypertension = v),
                            cubit.isEditing,
                          ),
                          _buildSwitchRow(
                            "Smoker",
                            isSmoker,
                            (v) => setState(() => isSmoker = v),
                            cubit.isEditing,
                          ),

                          if (cubit.isEditing) ...[
                            const SizedBox(height: 30),
                            Center(
                              child: customeSaveButton(
                                text:
                                    state is PatientProfileAppearanceUpdating
                                        ? "Saving..."
                                        : "Save Changes",
                                onPressed:
                                    state is PatientProfileAppearanceUpdating
                                        ? null
                                        : () async {
                                          await cubit.updatePatientProfile(
                                            fullName: nameController.text,
                                            phone: phoneController.text,
                                            emergencyPhone:
                                                emergencyController.text,
                                            height:
                                                int.tryParse(
                                                  heightController.text,
                                                ) ??
                                                0,
                                            weight:
                                                int.tryParse(
                                                  weightController.text,
                                                ) ??
                                                0,
                                            bloodType:
                                                selectedBloodType ?? "O+",
                                            hasDiabetes: hasDiabetes,
                                            hasHypertension: hasHypertension,
                                            isSmoker: isSmoker,
                                          );
                                          // ✅ إعادة تعيين الـ State عشان ياخد الداتا الجديدة ويقفل الـ Edit Mode
                                          setState(() {
                                            isDataInitialized = false;
                                          });
                                        },
                              ),
                            ),
                          ],
                          const SizedBox(height: 40),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            }
            return const SizedBox();
          },
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Text(
        title,
        style: Styles.textStyle18Bold.copyWith(color: kPrimaryColor),
      ),
    );
  }

  Widget _buildSwitchRow(
    String label,
    bool value,
    Function(bool) onChanged,
    bool enabled,
  ) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(
        label,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
      ),
      trailing: Switch(
        value: value,
        onChanged: enabled ? onChanged : null,
        activeColor: kPrimaryColor,
      ),
    );
  }
}
