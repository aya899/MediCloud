// features/Patient Requests/Presentation/views/widgets/hospital_request_item.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Requests/Data/models/request_model.dart';
import '../../view_model/requests_cubit.dart';
import '../../view_model/requests_state.dart';
import 'request_status_badge.dart';

class HospitalRequestItem extends StatelessWidget {
  final PatientRequestModel request;
  const HospitalRequestItem({super.key, required this.request});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: kWhiteColor,
        borderRadius: AppDecorations.borderRadius16,
        boxShadow: [AppDecorations.defaultShadow],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // القديم: request.hospitalName
                      // الجديد:
                      Text(
                        request.hospital?.name ?? 'Unknown Hospital',
                        style: Styles.textStyle16Bold,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Submitted: ${request.createdAt.day}/${request.createdAt.month}/${request.createdAt.year}',
                        style: Styles.textStyle12.copyWith(color: kGreyColor),
                      ),
                    ],
                  ),
                ),
                RequestStatusBadge(status: request.status),
              ],
            ),
            if (request.status == 'pending') ...[
              const Divider(height: 24),
              BlocBuilder<RequestsCubit, RequestsState>(
                builder: (context, state) {
                  final isLoading = state is RequestCancelLoading;
                  return SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: isLoading ? null : () {
                        context.read<RequestsCubit>().cancelPatientRequest(
                          table: 'hospital', // 👈 التعديل هنا (كلمة واحدة بس)
                          requestId: request.requestId,
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: kErrorColor,
                        side: BorderSide(color: kErrorColor),
                        shape: RoundedRectangleBorder(
                          borderRadius: AppDecorations.borderRadius16,
                        ),
                      ),
                      child: const Text('Cancel Request'),
                    ),
                  );
                }
              ),
            ],
          ],
        ),
      ),
    );
  }
}
