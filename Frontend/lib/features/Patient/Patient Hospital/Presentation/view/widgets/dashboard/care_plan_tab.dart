import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Hospital/Data/repos/care_plan_repo.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Hospital/Presentation/view%20model/care_plan_list_cubit.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Hospital/Presentation/view/widgets/dashboard/care_plan_card.dart';

class CarePlanTab extends StatelessWidget {
  const CarePlanTab({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => CarePlanListCubit(CarePlanRepo())..fetchCarePlans(),
      child: const Scaffold(
        backgroundColor: Colors.transparent,
        body: CarePlanTabBody(),
      ),
    );
  }
}

class CarePlanTabBody extends StatelessWidget {
  const CarePlanTabBody({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CarePlanListCubit, CarePlanListState>(
      builder: (context, state) {
        if (state is CarePlanListLoading || state is CarePlanListInitial) {
          return const Center(child: CircularProgressIndicator(color: kPrimaryColor));
        } else if (state is CarePlanListError) {
          return Center(
            child: Text(
              state.message,
              style: const TextStyle(color: Colors.red),
            ),
          );
        } else if (state is CarePlanListLoaded) {
          if (state.carePlans.isEmpty) {
            return const Center(
              child: Text(
                'No Plans',
                style: TextStyle(
                  fontSize: 16,
                  color: kGreyColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
            );
          }
          return RefreshIndicator(
            color: kPrimaryColor,
            onRefresh: () async {
              await context.read<CarePlanListCubit>().fetchCarePlans();
            },
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              itemCount: state.carePlans.length,
              itemBuilder: (context, index) {
                return CarePlanCard(plan: state.carePlans[index]);
              },
            ),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }
}