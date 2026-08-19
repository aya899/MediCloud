import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/Core/notifications/doctor/presentation/view_model/doctor_notification_cubit.dart';
import 'package:medi_cloud_app/Core/notifications/shared_widgets/empty_notification_state.dart';
import 'package:medi_cloud_app/Core/notifications/shared_widgets/notification_card.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custom_search_bar.dart';

class DoctorNotificationViewBody extends StatelessWidget {
  const DoctorNotificationViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 10),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: CustomSearchBar(
            hintText: 'Search . . .',
            onChanged: (value) {
              context.read<DoctorNotificationCubit>().searchNotifications(value);
            },
          ),
        ),

        Expanded(
          child: BlocBuilder<DoctorNotificationCubit, DoctorNotificationState>(
            builder: (context, state) {
              if (state is DoctorNotificationLoading) {
                return const EmptyNotificationState(isLoading: true);
              } else if (state is DoctorNotificationFailure) {
                return Center(
                  child: Text(
                    state.errMessage,
                    textAlign: TextAlign.center,
                    style: Styles.textStyle14.copyWith(
                      color: kErrorColor,
                    ),
                  ),
                );
              } else if (state is DoctorNotificationSuccess) {
                final notifications = state.filteredNotifications;

                if (notifications.isEmpty) {
                  return const EmptyNotificationState();
                }
                
                return RefreshIndicator(
                  backgroundColor: kWhiteColor,
                  color: kPrimaryColor,
                  onRefresh: () async {
                    await context.read<DoctorNotificationCubit>().fetchNotifications();
                  },
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.only(top: 8, bottom: 24),
                    itemCount: notifications.length,
                    itemBuilder: (context, index) {
                      final notification = notifications[index];
                      return NotificationCard(
                        notificationType: notification.type,
                        message: notification.message,
                        isRead: notification.isRead,
                        createdAt: notification.createdAt,
                      );
                    },
                  ),
                );
              }

              return const SizedBox();
            },
          ),
        ),
      ],
    );
  }
}
