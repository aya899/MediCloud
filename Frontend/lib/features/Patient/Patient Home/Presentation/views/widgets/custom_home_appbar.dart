import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medi_cloud_app/Core/utils/app_router.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/Core/utils/widgets/patient_main_screen.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Data/models/patient_home_model.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Presentation/view_model/patient_home_cubit.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Presentation/view_model/patient_home_state.dart';

class CustomHomeAppbar extends StatelessWidget {
  const CustomHomeAppbar({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PatientHomeCubit, PatientHomeState>(
      buildWhen: (previous, current) =>
          current is PatientHomeLoaded || current is PatientHomeActionLoading,
      builder: (context, state) {
        // Extract patient info from the loaded model
        PatientInfo? patient;
        int unreadCount = 0;

        if (state is PatientHomeLoaded) {
          patient = state.model.patient;
          unreadCount = state.model.unreadNotifications;
        } else if (state is PatientHomeActionLoading) {
          patient = state.model.patient;
          unreadCount = state.model.unreadNotifications;
        }

        final displayName = patient != null
            ? '${patient.gender == 'Male' ? 'Mr' : 'Ms'} ${patient.firstName}'
            : 'Patient';

        final photoUrl = patient?.photoUrl;

        return Row(
          children: [
            GestureDetector(
              onTap: () {
                PatientMainScreen.scaffoldKey.currentState!.openDrawer();
              },
              child: const Icon(
                Icons.menu,
                size: 32,
                color: kShadePrimaryColor,
              ),
            ),
            const SizedBox(width: 15),

            // Profile image
            CircleAvatar(
              radius: 22,
              backgroundColor: const Color(0xFFF0F4F8),
              child: (photoUrl != null && photoUrl.isNotEmpty)
                  ? ClipOval(
                      child: Image.network(
                        photoUrl,
                        width: 44,
                        height: 44,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(
                            Icons.person_rounded,
                            size: 26,
                            color: kGreyColor,
                          );
                        },
                      ),
                    )
                  : const Icon(
                      Icons.person_rounded,
                      size: 26,
                      color: kGreyColor,
                    ),
            ),
            const SizedBox(width: 10),

            // Greeting
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hello,',
                  style: Styles.textStyle14.copyWith(color: kGreyColor),
                ),
                Text(
                  displayName,
                  style: Styles.textStyle18Bold.copyWith(
                    color: kShadePrimaryColor,
                  ),
                ),
              ],
            ),

            const Spacer(),

            // My Requests Icon
            GestureDetector(
              onTap: () {
                GoRouter.of(context).push(AppRouter.kMyRequestsView);
              },
              child: const Icon(
                Icons.assignment_outlined,
                size: 28,
                color: kShadePrimaryColor,
              ),
            ),

            const SizedBox(width: 15),

            // Notifications Icon with badge
            GestureDetector(
              onTap: () {
                GoRouter.of(context).push(AppRouter.kNotificationView).then((_) {
                  if (context.mounted) {
                    context.read<PatientHomeCubit>().fetchHome(); 
                  }
                });
              },
              child: Badge(
                isLabelVisible: unreadCount > 0,
                label: Text(
                  unreadCount.toString(),
                  style: const TextStyle(color: Colors.white, fontSize: 10),
                ),
                backgroundColor: Colors.red,
                child: const Icon(
                  Icons.notifications_none_rounded,
                  size: 32,
                  color: kShadePrimaryColor,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
