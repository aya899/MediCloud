import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/Core/notifications/doctor/presentation/view/widgets/doctor_notification_view_body.dart';
import 'package:medi_cloud_app/Core/notifications/doctor/presentation/view_model/doctor_notification_cubit.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custome_inner_app_bar.dart';
import 'package:medi_cloud_app/constant.dart';

class DoctorNotificationView extends StatefulWidget {
  const DoctorNotificationView({super.key});

  @override
  State<DoctorNotificationView> createState() => _DoctorNotificationViewState();
}

class _DoctorNotificationViewState extends State<DoctorNotificationView> {
  @override
  void initState() {
    super.initState();
    // Trigger mark all as read when opening the screen
    context.read<DoctorNotificationCubit>().markAllAsRead();
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: kBackgroundColor,
      appBar: CustomInnerAppBar(
        title: 'Notifications',
        showBackButton: true,
      ),
      body: DoctorNotificationViewBody(),
    );
  }
}
