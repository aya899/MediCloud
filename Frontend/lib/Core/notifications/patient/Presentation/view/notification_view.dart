import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/Core/notifications/patient/Presentation/view_model/notification_cubit.dart';
import 'package:medi_cloud_app/Core/notifications/patient/Presentation/widgets/notification_view_body.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custome_inner_app_bar.dart';
import 'package:medi_cloud_app/constant.dart';

import 'package:medi_cloud_app/Core/notifications/patient/data/repo/notification_repo.dart';

class NotificationView extends StatelessWidget {
  const NotificationView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      // تأكد إن الـ create موجود هنا
      create: (context) => NotificationCubit(NotificationRepo())..fetchNotifications(),
      child: const Scaffold(
        backgroundColor: kBackgroundColor,
        appBar: CustomInnerAppBar(
          title: 'Notifications',
          showBackButton: true,
        ),
        body: NotificationViewBody(),
      ),
    );
  }
}