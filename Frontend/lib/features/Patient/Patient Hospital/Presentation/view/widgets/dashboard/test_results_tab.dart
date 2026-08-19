import 'package:flutter/material.dart';
// استدعي ملف اللستة الجديد اللي لسه عاملينه
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Hospital/Data/repos/hospital_repo.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Hospital/Presentation/view%20model/test_results_cubit.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Hospital/Presentation/view/widgets/dashboard/test_results_list_view.dart';

class TestResultsTab extends StatelessWidget {
  const TestResultsTab({super.key});

  @override
  Widget build(BuildContext context) {
    // Very clean and modular: just returning the separated ListView component
    return BlocProvider(
      create: (context) => TestResultsCubit(HospitalRepo())..fetchLabResults(),
      child: const TestResultsListView(),
    );
  }
}