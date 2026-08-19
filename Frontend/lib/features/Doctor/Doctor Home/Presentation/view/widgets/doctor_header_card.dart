import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/Core/utils/app_images.dart';
import 'package:medi_cloud_app/Core/utils/app_router.dart';
import 'package:go_router/go_router.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Home/cubit/doctor_profile_appearance_cubit.dart';
import 'package:medi_cloud_app/Core/notifications/doctor/presentation/view_model/doctor_notification_cubit.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/constant.dart';

class DoctorHeaderCard extends StatelessWidget {
  const DoctorHeaderCard({super.key});

  @override
  Widget build(BuildContext context) {
    // 👈 استخدمنا BlocBuilder عشان نراقب حالة الكيوبيت
    return BlocBuilder<
      DoctorProfileAppearanceCubit,
      DoctorProfileAppearanceState
    >(
      builder: (context, state) {
        String doctorName = "Doctor"; // الاسم الافتراضي في حالة التحميل

        if (state is DoctorProfileAppearanceSuccess) {
          // جلب الاسم الأول من الموديل اللي راجع من سوبابيز
          doctorName = state.doctor.firstName;
        } else if (state is DoctorProfileAppearanceUpdating) {
          doctorName = state.doctor.firstName;
        }

        return Row(
          children: [
            GestureDetector(
              onTap: () => Scaffold.of(context).openDrawer(),
              child: const Icon(Icons.menu, color: kShadePrimaryColor, size: 30),
            ),
            const SizedBox(width: 15),
            const CircleAvatar(
              radius: 25,
              backgroundColor: kTransparentColor,
              backgroundImage: AssetImage(Assets.imagesDoctor),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Hello,",
                  style: Styles.textStyle16.copyWith(color: kGreyColor),
                ),
                Text(
                  "Dr $doctorName", // 👈 عرض الاسم الديناميكي هنا
                  style: Styles.textStyle20Bold.copyWith(
                    color: kShadePrimaryColor,
                  ),
                ),
              ],
            ),
            const Spacer(),
            BlocBuilder<DoctorNotificationCubit, DoctorNotificationState>(
              builder: (context, notificationState) {
                int unreadCount = 0;
                if (notificationState is DoctorNotificationSuccess) {
                  unreadCount = notificationState.unreadCount;
                }

                return GestureDetector(
                  onTap: () {
                    GoRouter.of(context).push(AppRouter.kDoctorNotificationView);
                  },
                  child: Stack(
                    children: [
                      const Icon(
                        Icons.notifications_none_rounded,
                        color: kShadePrimaryColor,
                        size: 32,
                      ),
                      if (unreadCount > 0)
                        Positioned(
                          right: 0,
                          top: 0,
                          child: Container(
                            padding: const EdgeInsets.all(2),
                            decoration: const BoxDecoration(
                              color: kErrorColor,
                              shape: BoxShape.circle,
                            ),
                            constraints: const BoxConstraints(
                              minWidth: 16,
                              minHeight: 16,
                            ),
                            child: Center(
                              child: Text(
                                unreadCount > 99 ? '99+' : '$unreadCount',
                                style: Styles.textStyle10Bold.copyWith(
                                  color: kWhiteColor,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }
}
