import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/Core/notifications/hospital/presentation/view_model/hospital_notification_cubit.dart';
import 'package:medi_cloud_app/Core/notifications/hospital/presentation/view/widgets/hospital_notification_view_body.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custome_inner_app_bar.dart';
import 'package:medi_cloud_app/constant.dart';

class HospitalNotificationView extends StatefulWidget {
  const HospitalNotificationView({super.key});

  @override
  State<HospitalNotificationView> createState() => _HospitalNotificationViewState();
}

class _HospitalNotificationViewState extends State<HospitalNotificationView> {
  @override
  void initState() {
    super.initState();
    // Trigger mark all as read when opening the screen
    context.read<HospitalNotificationCubit>().markAllAsRead();
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: kBackgroundColor,
      appBar: CustomInnerAppBar(
        title: 'Notifications',
        showBackButton: true,
      ),
      body: HospitalNotificationViewBody(),
    );
  }
}
