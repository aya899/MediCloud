import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medi_cloud_app/Core/utils/app_router.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Hospital/Presentation/view%20model/test_results_cubit.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Hospital/Presentation/view/widgets/dashboard/test_result_card.dart';

class TestResultsListView extends StatelessWidget {
  final bool isHospitalRole;
  final bool isShrinkWrap;
  const TestResultsListView({
    super.key,
    this.isHospitalRole = false,
    this.isShrinkWrap = false,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TestResultsCubit, TestResultsState>(
      builder: (context, state) {
        if (state is TestResultsLoading) {
          return const Center(child: CircularProgressIndicator());
        } else if (state is TestResultsFailure) {
          return Center(child: Text('Error: ${state.errorMessage}'));
        } else if (state is TestResultsSuccess) {
          if (state.results.isEmpty) {
            return const Center(child: Text('No test results found.'));
          }
          return ListView.separated(
            shrinkWrap: isShrinkWrap,
            padding: const EdgeInsets.all(16.0),
            itemCount: state.results.length,
            separatorBuilder: (context, index) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final result = state.results[index];
              return TestResultCard(
                model: result,
                isHospitalStyle: isHospitalRole,
                onTap: () {
                  GoRouter.of(context).push(
                    AppRouter.kCustomPdfView,
                    extra: {'pdfUrl': result.pdfUrl, 'title': 'Test Result Document'},
                  );
                },
              );
            },
          );
        }
        return const Center(child: Text('Start fetching results...'));
      },
    );
  }
}
