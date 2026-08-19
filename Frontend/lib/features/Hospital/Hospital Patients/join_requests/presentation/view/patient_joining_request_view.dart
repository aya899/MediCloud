import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custome_app_bar.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Patients/join_requests/data/repo/join_requests_repo.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Patients/join_requests/presentation/view/widgets/hospital_join_requests_list_view.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Patients/join_requests/presentation/view_model/join_requests_cubit.dart';

class PatientJoiningRequest extends StatelessWidget {
  const PatientJoiningRequest({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => JoinRequestsCubit(JoinRequestsRepo())..getPendingRequests(),
      child: Scaffold(
        body: Column(
          children: [
            const Center(
              child: CustomAppBar(
                title: "Join Requests",
              ),
            ),
            const Expanded(
              child: HospitalJoinRequestsListView(),
            ),
          ],
        ),
      ),
    );
  }
}
