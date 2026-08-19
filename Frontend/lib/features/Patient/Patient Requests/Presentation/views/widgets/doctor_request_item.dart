import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Requests/Data/models/request_model.dart';
import '../../view_model/requests_cubit.dart';
import '../../view_model/requests_state.dart';
import 'request_status_badge.dart';

class DoctorRequestItem extends StatelessWidget {
  final PatientRequestModel request;
  const DoctorRequestItem({super.key, required this.request});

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
              children: [
                // 1. Doctor Photo
                CircleAvatar(
                  radius: 28,
                  backgroundColor: kGreyColor.withOpacity(0.1),
                  // التعديل: استخدمنا photoUrl من موديل الدكتور
                  backgroundImage: request.doctor?.photoUrl != null 
                      ? NetworkImage(request.doctor!.photoUrl!) 
                      : null,
                  child: request.doctor?.photoUrl == null 
                      ? const Icon(Icons.person, color: kPrimaryColor, size: 30) 
                      : null,
                ),
                const SizedBox(width: 12),
                
                // 2. Doctor Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        // التعديل: استخدمنا name من موديل الدكتور
                        request.doctor?.name ?? 'Unknown Doctor', 
                        style: Styles.textStyle16Bold,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        // التعديل: بنجيب اسم المستشفى من أوبجكت المستشفى أو من بيانات الدكتور
                        request.hospital?.name ?? request.doctor?.hospitalName ?? 'Hospital', 
                        style: Styles.textStyle14.copyWith(color: kGreyColor),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                
                // 3. Status Badge
                RequestStatusBadge(status: request.status),
              ],
            ),
            
            const Divider(height: 24),
            
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Date: ${request.createdAt.day}/${request.createdAt.month}/${request.createdAt.year}',
                  style: Styles.textStyle12.copyWith(color: kGreyColor),
                ),
                
               // Cancel Button - Only shows if status is pending
                if (request.status.toLowerCase() == 'pending')
                  BlocBuilder<RequestsCubit, RequestsState>(
                    builder: (context, state) {
                      final isLoading = state is RequestCancelLoading;
                      return TextButton(
                        onPressed: isLoading ? null : () {
                          context.read<RequestsCubit>().cancelPatientRequest(
                            table: 'doctor', // 👈 التعديل هنا (كلمة واحدة بس)
                            requestId: request.requestId,
                          );
                        },
                        child: Text(
                          'Cancel', 
                          style: Styles.textStyle14Bold.copyWith(
                            color: kErrorColor,
                          ),
                        ),
                      );
                    }
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}