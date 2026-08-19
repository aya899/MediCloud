import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medi_cloud_app/Core/utils/app_images.dart';
import 'package:medi_cloud_app/Core/utils/app_router.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Patients/join_requests/presentation/view_model/join_requests_cubit.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Patients/join_requests/presentation/view/widgets/hospital_join_request_card.dart';

class HospitalJoinRequestsListView extends StatelessWidget {
  const HospitalJoinRequestsListView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<JoinRequestsCubit, JoinRequestsState>(
      listener: (context, state) {
        if (state is ReviewJoinRequestSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Colors.green,
            ),
          );
        } else if (state is ReviewJoinRequestFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errMessage),
              backgroundColor: Colors.red,
            ),
          );
        } else if (state is JoinRequestsFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errMessage),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
      buildWhen: (previous, current) =>
          current is JoinRequestsSuccess ||
          current is JoinRequestsLoading ||
          current is JoinRequestsFailure,
      builder: (context, state) {
        if (state is JoinRequestsInitial || state is JoinRequestsLoading) {
          return const Center(child: CircularProgressIndicator());
        } else if (state is JoinRequestsSuccess) {
          if (state.requests.isEmpty) {
            return const Center(
              child: Text(
                "No pending join requests.",
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            itemCount: state.requests.length,
            separatorBuilder: (context, index) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final request = state.requests[index];
              return HospitalJoinRequestCard(
                buttonText: 'View Profile',
                name: request.patientName,
                email: request.patientEmail ?? 'No email provided',
                gender: request.patientGender,
                bloodType: request.patientBloodType,
                imagePath: Assets.imagesUser,
                onCardTap: () {
                  GoRouter.of(context).push(
                    AppRouter.kPendingRequestProfileView,
                    extra: request.requestId,
                  );
                },
                onButtonTap: () {
                  GoRouter.of(context).push(
                    AppRouter.kPendingRequestProfileView,
                    extra: request.requestId,
                  );
                },
              );
            },
          );
        } else if (state is JoinRequestsFailure) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Text(
                "Error: ${state.errMessage}",
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red),
              ),
            ),
          );
        }
        return const Center(child: CircularProgressIndicator());
      },
    );
  }
}
