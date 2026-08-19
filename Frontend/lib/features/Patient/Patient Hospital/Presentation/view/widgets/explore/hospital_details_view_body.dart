import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medi_cloud_app/Core/utils/app_router.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custom_button.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custom_expandable_section.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Hospital/Data/models/hospital_model.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Hospital/Presentation/view%20model/hospital_details_cubit.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Requests/Presentation/view_model/requests_cubit.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Requests/Presentation/view_model/requests_state.dart';
import 'hospital_details_header.dart';
import 'hospital_location_section.dart';

class HospitalDetailsViewBody extends StatelessWidget {
  final HospitalModel hospital;

  const HospitalDetailsViewBody({super.key, required this.hospital});

  @override
  Widget build(BuildContext context) {
    // 👈 ضفنا BlocListener عشان نسمع حالة النجاح ونعمل ريفريش أوتوماتيك
    return BlocListener<HospitalDetailsCubit, HospitalDetailsState>(
      listener: (context, state) {
        if (state is HospitalJoinSuccess) {
          // 1. نعمل ريفريش لبيانات المريض عشان الـ UI يتحدث بدون Hot Reload
          context.read<RequestsCubit>().fetchAllRequests();
          
          // 2. نروح لصفحة النجاح
          GoRouter.of(context).push(AppRouter.kSuccessHospitalJoinView, extra: hospital);
        } else if (state is HospitalDetailsError) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.message), backgroundColor: Colors.red));
        }
      },
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.zero,
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  HospitalDetailsHeader(hospital: hospital),
                  Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      children: [
                        CustomExpandableSection(
                          title: 'Hospital Descripion',
                          fullText: hospital.description ?? 'No description available.',
                        ),
                        const SizedBox(height: 16),
                        HospitalLocationSection(hospital: hospital),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          // --- Action Button ---
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.only(left: 24.0, right: 24.0, bottom: 24.0, top: 8.0),
              child: BlocBuilder<HospitalDetailsCubit, HospitalDetailsState>(
                builder: (context, state) {
                  return CustomButton(
                    // لو بيحمل، نعرض كلمة Loading
                    text: state is HospitalDetailsLoading ? 'Loading...' : 'Join To Hospital',
                    onPressed: state is HospitalDetailsLoading 
                        ? () {} // تعطيل الزرار وقت التحميل
                        : () {
                      
                      // 1. نقرأ حالة طلبات المريض الحالية
                      final requestState = context.read<RequestsCubit>().state;
                      
                      if (requestState is RequestsLoaded && requestState.hospitalRequests.isNotEmpty) {
                        final existingRequest = requestState.hospitalRequests.first;
                        
                        // لو بيحاول يطلب نفس المستشفى اللي هو فيها، نمنعه
                        if (existingRequest.hospital?.hospitalId == hospital.hospitalId) {
                           ScaffoldMessenger.of(context).showSnackBar(
                             const SnackBar(content: Text('You have already requested to join this hospital.'), backgroundColor: Colors.orange)
                           );
                           return;
                        }

                        // 2. 👈 السيناريو الخامس: عنده مستشفى تانية، نطلع تحذير إنه هيلغيها
                        showDialog(
                          context: context,
                          builder: (dialogContext) => AlertDialog(
                            title: const Text('Warning', style: TextStyle(color: Colors.red)),
                            content: Text('You already have a ${existingRequest.status} request at "${existingRequest.hospital?.name}". Joining a new hospital will cancel your current request. Do you want to proceed?'),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(dialogContext), 
                                child: const Text('Cancel')
                              ),
                              TextButton(
                                onPressed: () async {
                                  Navigator.pop(dialogContext);  
                                  
                                  await context.read<RequestsCubit>().cancelPatientRequest(
                                    table: 'hospital',
                                    requestId: existingRequest.requestId,
                                  );
                                  
                                  if (context.mounted) {
                                    context.read<HospitalDetailsCubit>().confirmJoinHospital(hospital.hospitalId);
                                  }
                                },
                                child: const Text('Proceed', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                              ),
                            ],
                          )
                        );
                      } else {
                        context.read<HospitalDetailsCubit>().confirmJoinHospital(hospital.hospitalId);
                      }
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}