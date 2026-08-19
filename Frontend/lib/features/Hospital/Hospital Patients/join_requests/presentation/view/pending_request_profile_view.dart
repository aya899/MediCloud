import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custome_app_bar.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Patients/join_requests/presentation/view/widgets/join_request_info_header.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Patients/join_requests/presentation/view/widgets/join_request_details_card.dart';
import 'package:medi_cloud_app/features/Hospital/Hospital%20Patients/join_requests/presentation/view_model/join_requests_cubit.dart';

class PendingRequestProfileView extends StatefulWidget {
  final String requestId;
  const PendingRequestProfileView({super.key, required this.requestId});

  @override
  State<PendingRequestProfileView> createState() =>
      _PendingRequestProfileViewState();
}

class _PendingRequestProfileViewState extends State<PendingRequestProfileView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<JoinRequestsCubit>().fetchPatientRequestProfile(
          widget.requestId,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<JoinRequestsCubit, JoinRequestsState>(
      buildWhen:
          (previous, current) =>
              current is JoinRequestProfileLoading ||
              current is JoinRequestProfileSuccess ||
              current is JoinRequestProfileFailure,
      builder: (context, state) {
        return Scaffold(
          backgroundColor: const Color(0xffF8F9FB),
          body: Column(
            children: [
              const CustomAppBar(title: "Review Request"),
              Expanded(child: _buildBody(state)),
              if (state is JoinRequestProfileSuccess)
                _buildActionButtons(context),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBody(JoinRequestsState state) {
    if (state is JoinRequestProfileLoading) {
      return const Center(child: CircularProgressIndicator());
    } else if (state is JoinRequestProfileFailure) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, color: Colors.red, size: 48),
              const SizedBox(height: 16),
              const Text(
                "Fetch Failed",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.red,
                ),
              ),
              const SizedBox(height: 8),
              SelectableText(
                state.errMessage,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14, color: Colors.black87),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: kSecondaryColor,
                  foregroundColor: Colors.white,
                ),
                onPressed: () {
                  context.read<JoinRequestsCubit>().fetchPatientRequestProfile(
                    widget.requestId,
                  );
                },
                child: const Text("Retry Fetch"),
              ),
            ],
          ),
        ),
      );
    } else if (state is JoinRequestProfileSuccess) {
      return SingleChildScrollView(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            JoinRequestInfoHeader(profile: state.profile),
            const SizedBox(height: 20),
            JoinRequestDetailsCard(profile: state.profile),
            const SizedBox(height: 30),
          ],
        ),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildActionButtons(BuildContext context) {
    return BlocConsumer<JoinRequestsCubit, JoinRequestsState>(
      listener: (context, state) {
        if (state is ReviewJoinRequestSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context);
          context.read<JoinRequestsCubit>().getPendingRequests();
        } else if (state is ReviewJoinRequestFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errMessage),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
      builder: (context, state) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child:
              state is ReviewJoinRequestLoading
                  ? const Center(child: CircularProgressIndicator())
                  : Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            context.read<JoinRequestsCubit>().rejectRequest(
                              widget.requestId,
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Colors.red),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            "Reject",
                            style: TextStyle(
                              color: Colors.red,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            context.read<JoinRequestsCubit>().confirmRequest(
                              widget.requestId,
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            "Approve",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
        );
      },
    );
  }
}
