import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/Core/notifications/hospital/presentation/view_model/hospital_notification_cubit.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Home/presentation/view/widgets/hosptial_home_view_body.dart';

class HosptialHomeView extends StatefulWidget {
  const HosptialHomeView({super.key});

  @override
  State<HosptialHomeView> createState() => _HosptialHomeViewState();
}

class _HosptialHomeViewState extends State<HosptialHomeView> {
  @override
  void initState() {
    super.initState();
    // Refresh notifications count when home is shown
    context.read<HospitalNotificationCubit>().fetchNotifications();
  }

  @override
  Widget build(BuildContext context) {
    return const SafeArea(
      child: Scaffold(
        body: HosptialHomeViewBody(),
      ),
    );
  }
}
