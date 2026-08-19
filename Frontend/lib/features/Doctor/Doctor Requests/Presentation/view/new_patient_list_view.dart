import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custome_inner_app_bar.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Requests/Presentation/view/widgets/new_patients_section_view.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Requests/cubit/doctor_follow_up_cubit.dart';

class NewPatientsView extends StatelessWidget {
  const NewPatientsView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => DoctorFollowUpCubit()..fetchPendingRequests(),
      child: Scaffold(
        backgroundColor: kBackgroundColor,
        appBar: const CustomInnerAppBar(title: "Patients Management"),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 20, 20, 10),
              child: Text(
                "New Requests",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            const Expanded(flex: 3, child: NewPatientsSectionView()),

            const Divider(height: 1, thickness: 1),

            const Padding(
              padding: EdgeInsets.fromLTRB(20, 20, 20, 10),
              child: Text(
                "All History & Approved",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            Expanded(flex: 3, child: _buildHistorySection()),
          ],
        ),
      ),
    );
  }

  Widget _buildHistorySection() {
    return BlocBuilder<DoctorFollowUpCubit, DoctorFollowUpState>(
      builder: (context, state) {
        if (state is DoctorFollowUpSuccess) {
          final history = state.historyRequests;
          if (history.isEmpty) {
            return const Center(child: Text("No history available"));
          }
          return ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: history.length,
            separatorBuilder: (context, index) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final item = history[index];
              final bool isApproved = item.status == 'approved';
              return Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor:
                        isApproved
                            ? Colors.green.withOpacity(0.1)
                            : Colors.red.withOpacity(0.1),
                    child: Icon(
                      isApproved ? Icons.check : Icons.close,
                      color: isApproved ? Colors.green : Colors.red,
                      size: 20,
                    ),
                  ),
                  title: Text(
                    item.patientName,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    "Status: ${item.status}",
                    style: TextStyle(
                      color: isApproved ? Colors.green : Colors.red,
                      fontSize: 12,
                    ),
                  ),
                  trailing: Text(
                    item.requestedAt.length > 10
                        ? item.requestedAt.substring(0, 10)
                        : item.requestedAt,
                    style: const TextStyle(color: Colors.grey, fontSize: 11),
                  ),
                ),
              );
            },
          );
        }
        return const Center(
          child: CircularProgressIndicator(color: kSecondaryColor),
        );
      },
    );
  }
}
