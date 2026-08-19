import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custom_standard_tab_bar.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custome_inner_app_bar.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Requests/Presentation/view_model/requests_cubit.dart';
import 'widgets/requests_view_body.dart';

class MyRequestsView extends StatefulWidget {
  const MyRequestsView({super.key});

  @override
  State<MyRequestsView> createState() => _MyRequestsViewState();
}

class _MyRequestsViewState extends State<MyRequestsView> {
  @override
  void initState() {
    super.initState();
    // Fetch fresh data when navigating to this screen
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RequestsCubit>().fetchAllRequests();
    });
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2, // Hospital requests & Doctor requests
      child: Scaffold(
        backgroundColor: kBackgroundColor,
        appBar: const CustomInnerAppBar(
          title: 'My Requests',
          bottom: CustomStandardTabBar(
            tabs: ['Hospitals', 'Doctors'],
          ),
        ),
        body: const RequestsViewBody(),
      ),
    );
  }
}