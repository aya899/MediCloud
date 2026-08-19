import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custom_search_bar.dart';

import 'package:medi_cloud_app/Core/notifications/patient/Presentation/view_model/notification_cubit.dart';
import 'package:medi_cloud_app/Core/notifications/shared_widgets/empty_notification_state.dart';
import 'package:medi_cloud_app/Core/notifications/shared_widgets/notification_card.dart';

class NotificationViewBody extends StatelessWidget {
  const NotificationViewBody({super.key});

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
              context.read<NotificationCubit>().searchNotifications(value);
            },
          ),
        ),

        Expanded(
          child: BlocBuilder<NotificationCubit, NotificationState>(
            builder: (context, state) {
              if (state is NotificationLoading) {
                return const Center(
                  child: CircularProgressIndicator(color: kPrimaryColor),
                );
              } else if (state is NotificationError) {
                return Center(
                  child: Text(
                    state.message,
                    textAlign: TextAlign.center,
                    style: Styles.textStyle14.copyWith(
                      color: kErrorColor,
                    ),
                  ),
                );
              } else if (state is NotificationLoaded) {
                final notifications = state.filteredNotifications;

                if (notifications.isEmpty) {
                  return const Center(
                    child: EmptyNotificationState(),
                  );
                }
                
                return RefreshIndicator(
                  backgroundColor: kWhiteColor,
                  color: kPrimaryColor,
                  onRefresh: () async {
                    await context.read<NotificationCubit>().fetchNotifications();
                  },
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.only(top: 8, bottom: 24),
                    itemCount: notifications.length,
                    itemBuilder: (context, index) {
                      final notification = notifications[index];
                      return NotificationCard(
                        notificationType: notification.notificationType,
                        message: notification.message,
                        isRead: notification.isRead,
                        createdAt: notification.createdAt,
                      );
                    },
                  ),
                );
              }

              return RefreshIndicator(
                backgroundColor: kWhiteColor,
                color: kPrimaryColor,
                onRefresh: () async {
                  await context.read<NotificationCubit>().fetchNotifications();
                },
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    SizedBox(
                      height: MediaQuery.of(context).size.height * 0.6,
                      child: const Center(
                        child: EmptyNotificationState(),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

