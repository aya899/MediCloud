import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_web_plugins/url_strategy.dart';

// -- Core & Utils --
import 'package:medi_cloud_app/Core/theme/theme_app.dart';
import 'package:medi_cloud_app/Core/utils/app_router.dart';

// -- Cubits & Repos --
import 'package:medi_cloud_app/features/Auth/auth_cubit/auth_cubit.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Auth/cubit/patient_auth_cubit.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Auth/data/repo/patient_auth_repo.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Requests/Data/repos/requests_repo.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Requests/Presentation/view_model/requests_cubit.dart';
import 'package:medi_cloud_app/Core/notifications/hospital/presentation/view_model/hospital_notification_cubit.dart';
import 'package:medi_cloud_app/Core/notifications/hospital/data/repo/hospital_notification_repo.dart';
import 'package:medi_cloud_app/Core/notifications/doctor/presentation/view_model/doctor_notification_cubit.dart';
import 'package:medi_cloud_app/Core/notifications/doctor/data/repo/doctor_notification_repo.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  usePathUrlStrategy();

  await Supabase.initialize(
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImJicWd2b3h2cm9qaGN5a2JydmNuIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Njg4NDQ4OTEsImV4cCI6MjA4NDQyMDg5MX0.SV4Ki7OU3Z-7jyqOQ51cAGxBLQU77u43vovrALqcASU',
    url: 'https://bbqgvoxvrojhcykbrvcn.supabase.co',
  );

  runApp(const MediCloudApp());
}

class MediCloudApp extends StatelessWidget {
  const MediCloudApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => AuthCubit()),
        BlocProvider(create: (context) => PatientAuthCubit(PatientAuthRepo())),
        BlocProvider(
          create:
              (context) => RequestsCubit(RequestsRepo())..fetchAllRequests(),
        ),
        BlocProvider(
          create: (context) => HospitalNotificationCubit(HospitalNotificationRepo())..fetchNotifications(),
        ),
        BlocProvider(
          create: (context) => DoctorNotificationCubit(DoctorNotificationRepo())..fetchNotifications(),
        ),
      ],
      child: MaterialApp.router(
        routerConfig: AppRouter.router,
        theme: AppTheme.lightTheme,
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
