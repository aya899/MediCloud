import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medi_cloud_app/Core/utils/app_router.dart';
import 'package:medi_cloud_app/Core/utils/user_roles.dart';
import 'package:medi_cloud_app/features/Auth/auth_cubit/auth_cubit.dart';
import 'package:medi_cloud_app/features/Main/Role%20Selection/presentation/views/widgets/custome_button.dart';
import 'package:medi_cloud_app/features/Main/Role%20Selection/presentation/views/widgets/selection_role_container.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/Core/utils/app_images.dart';

class RoleSelectionView extends StatelessWidget {
  const RoleSelectionView({super.key});

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 61),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🚀 التعديل هنا: شلنا الـ Text وحطينا الـ Row فيه زرار الرجوع
            Row(
              children: [
                IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  icon: const Icon(Icons.arrow_back, size: 32, color: Color(0xff363853)),
                  onPressed: () => context.pop(), // بيرجع لصفحة الـ Login
                ),
              ],
            ),
            const SizedBox(height: 20), // مسافة بسيطة تحت السهم
            
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  scrollDirection: Axis.vertical,
                  child: Column(
                    children: [
                      // choose your role text
                      Text(
                        "Choose Your role",
                        style: Styles.textStyle24Bold.copyWith(
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: 9),
                      // ... باقي الكود بتاع الـ Role Selection زي ما هو
                      SelectionRoleContainer(
                        imagePath: Assets.imagesPatientRole,
                      ),
                      const SizedBox(height: 27),
                      CustomeButton(
                        theme: theme,
                        text: "Patient",
                        color: theme.colorScheme.primary,
                        onTap: () {
                          context.read<AuthCubit>().selectRole(UserRole.patient);
                          context.pushReplacement(AppRouter.kPatientSignUpView);
                        },
                      ),
                      const SizedBox(height: 27),
                      SelectionRoleContainer(
                        imagePath: Assets.imagesDoctorRole,
                      ),
                      const SizedBox(height: 27),
                      CustomeButton(
                        theme: theme,
                        text: "Doctor",
                        color: theme.colorScheme.secondary,
                        onTap: () {
                          context.read<AuthCubit>().selectRole(UserRole.doctor);
                          context.pushReplacement(AppRouter.kDoctorSignUpView);
                        },
                      ),
                      const SizedBox(height: 27),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}