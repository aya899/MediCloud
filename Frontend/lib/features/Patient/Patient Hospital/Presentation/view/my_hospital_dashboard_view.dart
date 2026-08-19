import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custome_inner_app_bar.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custom_standard_tab_bar.dart'; 
import 'widgets/my_hospital_dashboard_body.dart'; 

import 'package:medi_cloud_app/features/Patient/Patient%20Requests/Data/repos/requests_repo.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Requests/Presentation/view_model/requests_cubit.dart';

import '../../Data/repos/patient_report_requests_repo.dart';
import '../view_model/patient_report_requests_cubit.dart';

class MyHospitalDashboardView extends StatelessWidget {
  const MyHospitalDashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => RequestsCubit(RequestsRepo())..fetchAllRequests(),
        ),
        BlocProvider(
          create: (context) => PatientReportRequestsCubit(PatientReportRequestsRepo())..fetchRequests(),
        ),
      ],
      child: DefaultTabController(
        length: 4,
        child: Scaffold(
          backgroundColor: kBackgroundColor,
          appBar: CustomInnerAppBar(
            title: 'My Hospital',
            bottom: const CustomStandardTabBar(
              isScrollable: true,
              tabs: [
                'Hospital Profile',
                'Care plan',
                'Test Results',
                'Health Report',
              ],
            ),
          ),
          body: const MyHospitalDashboardBody(),
        ),
      ),
    );
  }
}