import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custome_app_bar.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Home/cubit/doctor_profile_appearance_cubit.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Home/Presentation/view/widgets/custome_doctor_profile_image.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Presentation/views/widgets/custome_profile_field.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Presentation/views/widgets/custome_save_button.dart';

class DoctorProfileView extends StatelessWidget {
  const DoctorProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => DoctorProfileAppearanceCubit()..fetchDoctorProfile(),
      child: const _DoctorProfileContent(),
    );
  }
}

class _DoctorProfileContent extends StatefulWidget {
  const _DoctorProfileContent();

  @override
  State<_DoctorProfileContent> createState() => _DoctorProfileContentState();
}

class _DoctorProfileContentState extends State<_DoctorProfileContent> {
  late TextEditingController nameController,
      emailController,
      phoneController,
      hospitalController;
  bool isDataInitialized = false;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController();
    emailController = TextEditingController();
    phoneController = TextEditingController();
    hospitalController = TextEditingController();
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    hospitalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          kBackgroundColor, // 🚀 توحيد لون الخلفية عشان يمشي مع الـ AppBar
      body: SafeArea(
        bottom: false,
        child: BlocConsumer<
          DoctorProfileAppearanceCubit,
          DoctorProfileAppearanceState
        >(
          listener: (context, state) {
            if (state is DoctorProfileAppearanceSuccess) {
              // تصفير الفلاج عشان الـ Controllers تاخد الداتا الجديدة من الـ Build
              setState(() => isDataInitialized = false);
            }
            if (state is DoctorProfileAppearanceFailure) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.errMessage),
                  backgroundColor: kErrorColor,
                ),
              );
            }
          },
          builder: (context, state) {
            if (state is DoctorProfileAppearanceLoading) {
              return const Center(
                child: CircularProgressIndicator(color: kDoctorPrimaryColor),
              );
            }

            if (state is DoctorProfileAppearanceSuccess ||
                state is DoctorProfileAppearanceUpdating) {
              final cubit = context.read<DoctorProfileAppearanceCubit>();
              final doctor =
                  (state is DoctorProfileAppearanceSuccess)
                      ? state.doctor
                      : (state as DoctorProfileAppearanceUpdating).doctor;

              if (!isDataInitialized) {
                nameController.text = "${doctor.firstName} ${doctor.lastName}";
                emailController.text = doctor.email;
                phoneController.text = doctor.phoneNumber;
                hospitalController.text = doctor.hospitalName ?? "N/A";
                isDataInitialized = true;
              }

              // 🚀 التعديل الهيكلي: فصلنا الـ AppBar عن السكرول
              return Column(
                children: [
                  CustomAppBar(
                    title: "Profile",

                    showEditIcon: true,
                    showBackButton: true,
                    editIcon: cubit.isEditing ? Icons.close : Icons.edit,
                    iconColor: kDarkTextColor,
                    onEditTap: () {
                      setState(() {
                        isDataInitialized = false; // إعادة التهيئة عند التبديل
                        cubit.isEditing
                            ? cubit.cancelEditing()
                            : cubit.toggleEditing();
                      });
                    },
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        children: [
                          const SizedBox(height: 20),
                          CustomeDoctorProfileImage(),
                          const SizedBox(height: 12),
                          Text(
                            "Syndicate ID: ${doctor.syndicateNumber}",
                            style: Styles.textStyle16.copyWith(
                              color: kGreyColor,
                            ),
                          ),
                          const SizedBox(height: 30),
                          customeProfileField(
                            label: "Full Name",
                            hint: "Enter your name",
                            controller: nameController,
                            readOnly: !cubit.isEditing,
                            isPatient: false,
                          ),
                          customeProfileField(
                            label: "Email Address",
                            hint: "email@example.com",
                            controller: emailController,
                            readOnly: true,
                            isEmail: true,
                            isPatient: false,
                          ),
                          customeProfileField(
                            label: "Contact Number",
                            hint: "01*********",
                            controller: phoneController,
                            readOnly: !cubit.isEditing,
                            isPhone: true,
                            isPatient: false,
                          ),
                          customeProfileField(
                            label: "Assigned Hospital",
                            hint: "Hospital Name",
                            controller: hospitalController,
                            readOnly: true,
                            isPatient: false,
                          ),
                          if (cubit.isEditing) ...[
                            const SizedBox(height: 30),
                            customeSaveButton(
                              text:
                                  state is DoctorProfileAppearanceUpdating
                                      ? "Saving..."
                                      : "Save Changes",
                              color: kDoctorPrimaryColor,
                              onPressed:
                                  state is DoctorProfileAppearanceUpdating
                                      ? null
                                      : () => cubit.updateDoctorProfile(
                                        fullName: nameController.text,
                                        phone: phoneController.text,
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
            return const Center(child: Text("Error loading profile"));
          },
        ),
      ),
    );
  }
}
