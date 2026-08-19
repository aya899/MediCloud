import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Home/Presentation/view/doctor_home_view.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Home/Presentation/view/widgets/custome_doctor_drawer.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Home/Presentation/view/widgets/custome_doctor_nav_bar.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Home/cubit/doctor_profile_appearance_cubit.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Patients/Presentation/view/my_patients_view.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Patients/Presentation/view_model/my_patients_cubit.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Patients/Data/rebo/doctor_patients_repo.dart';
import 'package:medi_cloud_app/features/reports/presentation/view/reports_categories_screen.dart';
import 'package:medi_cloud_app/features/reports/presentation/view_model/system_reports_cubit.dart';

// 🚀 1. ضفنا الـ GlobalKey ده بره الكلاس عشان نقدر نوصله من أي حتة
final GlobalKey<ScaffoldState> doctorMainScaffoldKey =
    GlobalKey<ScaffoldState>();

class DoctorMainScreen extends StatefulWidget {
  const DoctorMainScreen({super.key});

  @override
  State<DoctorMainScreen> createState() => _DoctorMainScreenState();
}

class _DoctorMainScreenState extends State<DoctorMainScreen> {
  int _selectedIndex = 0;

  static final List<Widget> _views = [
    const DoctorHomeView(),
    BlocProvider(
      create: (_) => MyPatientsCubit(DoctorPatientsRepo())..fetchPatients(),
      child: const MyPatientsView(),
    ),
    const ReportsCategoriesScreen(role: UserRole.doctor),
  ];

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => DoctorProfileAppearanceCubit()..fetchDoctorProfile(),
      child: Scaffold(
        key: doctorMainScaffoldKey, // 🚀 2. ربطنا الـ Key بالـ Scaffold الأساسي
        extendBody: true,
        drawer: const CustomDoctorDrawer(), // الـ Drawer يفضل هنا زي ما هو
        body: _views[_selectedIndex],
        bottomNavigationBar: CustomDoctorBottomNavBar(
          currentIndex: _selectedIndex,
          onTap: (index) {
            setState(() {
              _selectedIndex = index;
            });
          },
        ),
      ),
    );
  }
}
