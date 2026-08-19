import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/features/Patient/tracking/data/repos/tracking_repo.dart';
import 'package:medi_cloud_app/features/Patient/tracking/presentation/manager/tracking_cubit.dart';
import 'package:medi_cloud_app/features/Patient/tracking/presentation/views/tracking_view.dart';

class EmergencyTrackingScreen extends StatelessWidget {
  const EmergencyTrackingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Read token from navigation arguments safely
    final String? token = ModalRoute.of(context)?.settings.arguments as String?;

    return BlocProvider(
      create: (context) => TrackingCubit(
        TrackingRepo(),
        token: token ?? '',
      )..loadTracking(),
      child: TrackingView(token: token ?? ''),
    );
  }
}
