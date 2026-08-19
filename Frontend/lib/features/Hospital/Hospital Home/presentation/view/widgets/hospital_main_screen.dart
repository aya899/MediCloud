import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart'; // ✅ لازم الـ import ده
import 'package:medi_cloud_app/features/Hospital/Hospital%20Doctors/presentation/view/hospital_doctors_view.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Patients/admitted_patients/cubit/hospital_admitted_patients_cubit.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Patients/admitted_patients/presentation/view/hospital_patients_view.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Home/presentation/view/hosptial_home_view.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Home/presentation/view/widgets/custome_hospital_nav_bar.dart';
// ✅ Import للكيوبيت

class HospitalMainScreen extends StatefulWidget {
  const HospitalMainScreen({super.key});

  @override
  State<HospitalMainScreen> createState() => _HospitalMainScreen();
}

class _HospitalMainScreen extends State<HospitalMainScreen> {
  int _selectedIndex = 0;

  // 1. شيلنا كلمة static و const عشان الـ BlocProvider بيتخلق وقت التشغيل
  late final List<Widget> _views;

  @override
  void initState() {
    super.initState();
    // 2. بنعرف اللستة هنا عشان نستخدم الـ BlocProvider صح
    _views = [
      const HosptialHomeView(),

      // ✅ تغليف شاشة المرضى بالكيوبيت بتاعها
      BlocProvider(
        create: (context) => HospitalAdmittedPatientsCubit(),
        child: const HospitalPatientsView(showAppBar: true),
      ),

      const HospitalDoctorsView(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: _views[_selectedIndex],
      bottomNavigationBar: CustomeHospitalNavBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
      ),
    );
  }
}
