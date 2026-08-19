import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/Core/notifications/hospital/presentation/view_model/hospital_notification_cubit.dart';
import 'package:medi_cloud_app/Core/notifications/shared_widgets/empty_notification_state.dart';
import 'package:medi_cloud_app/Core/notifications/shared_widgets/notification_card.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custom_search_bar.dart';

class HospitalNotificationViewBody extends StatelessWidget {
  const HospitalNotificationViewBody({super.key});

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
              context.read<HospitalNotificationCubit>().searchNotifications(value);
            },
          ),
        ),

        Expanded(
          child: BlocBuilder<HospitalNotificationCubit, HospitalNotificationState>(
            builder: (context, state) {
              if (state is HospitalNotificationLoading) {
                return const EmptyNotificationState(isLoading: true);
              } else if (state is HospitalNotificationFailure) {
                return Center(
                  child: Text(
                    state.errMessage,
                    textAlign: TextAlign.center,
                    style: Styles.textStyle14.copyWith(
                      color: kErrorColor,
                    ),
                  ),
                );
              } else if (state is HospitalNotificationSuccess) {
                final notifications = state.filteredNotifications;

                if (notifications.isEmpty) {
                  return const EmptyNotificationState();
                }
                
                return RefreshIndicator(
                  backgroundColor: kWhiteColor,
                  color: kPrimaryColor,
                  onRefresh: () async {
                    await context.read<HospitalNotificationCubit>().fetchNotifications();
                  },
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.only(top: 8, bottom: 24),
                    itemCount: notifications.length,
                    itemBuilder: (context, index) {
                      final notification = notifications[index];
                      return GestureDetector(
                        onTap: () {
                          if (!notification.isRead) {
                            context.read<HospitalNotificationCubit>().markAsRead(notification.id);
                          }
                        },
                        child: NotificationCard(
                          notificationType: notification.notificationType,
                          message: notification.message,
                          isRead: notification.isRead,
                          createdAt: notification.createdAt,
                        ),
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
