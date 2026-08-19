import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custom_standard_tab_bar.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custome_inner_app_bar.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Doctors/cubit/hospital_doctor_profile_cubit.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Doctors/cubit/hospital_doctor_patient_cubit.dart'; // ✅ الجديد
import 'package:medi_cloud_app/features/Hospital/Hospital%20Doctors/presentation/view/hospital_doctor_profile_item_view.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Doctors/presentation/view/hospital_doctor_patients_list_view.dart'; // ✅ الجديد
import 'package:medi_cloud_app/features/Hospital/Hospital%20Doctors/presentation/view/widgets/hospital_doctor_report_item_view.dart';

// 🚀 ضيف مسار الـ import بتاع الـ CustomStandardTabBar هنا
// import 'مسار_الملف_بتاع_الكاستم_تاب_بار/custom_standard_tab_bar.dart';

class HospitalDoctorDetailsScreenView extends StatefulWidget {
  final String doctorId;
  const HospitalDoctorDetailsScreenView({super.key, required this.doctorId});

  @override
  State<HospitalDoctorDetailsScreenView> createState() =>
      _HospitalDoctorDetailsScreenViewState();
}

class _HospitalDoctorDetailsScreenViewState
    extends State<HospitalDoctorDetailsScreenView>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create:
              (context) =>
                  HospitalDoctorProfileCubit()
                    ..fetchDoctorProfile(doctorId: widget.doctorId),
        ),
        // ✅ توفير الكيوبيت الجديد لمرضى الدكتور
        BlocProvider(
          create:
              (context) =>
                  HospitalDoctorPatientCubit()
                    ..fetchPatientsForDoctor(doctorId: widget.doctorId),
        ),
      ],
      child: Scaffold(
        backgroundColor: const Color(0xffF8F9FB),
        appBar: const CustomInnerAppBar(title: "Doctor Profile"),
        body: Column(
          children: [
         CustomStandardTabBar(
                controller: _tabController,
                tabs: const ["Profile", "Patients", "Reports"],
              ),
            
            const SizedBox(height: 10),
            Expanded(
              child: BlocBuilder<
                HospitalDoctorProfileCubit,
                HospitalDoctorProfileState
              >(
                builder: (context, state) {
                  if (state is HospitalDoctorProfileLoading) {
                    return const Center(
                      child: CircularProgressIndicator(color: kPrimaryColor),
                    );
                  } else if (state is HospitalDoctorProfileSuccess) {
                    return TabBarView(
                      controller: _tabController,
                      children: [
                        HospitalDoctorProfileItemView(profile: state.profile),

                        // ✅ التابة الجديدة اللي حلت مشكلة الكراش
                        const HospitalDoctorPatientsListView(),

                        const HospitalDoctorReportItemView(),
                      ],
                    );
                  } else if (state is HospitalDoctorProfileFailure) {
                    return Center(child: Text(state.errMessage));
                  }
                  return const SizedBox();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
