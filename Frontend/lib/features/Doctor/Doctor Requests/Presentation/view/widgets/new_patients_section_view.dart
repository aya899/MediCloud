import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medi_cloud_app/Core/utils/app_images.dart';
import 'package:medi_cloud_app/Core/utils/app_router.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Requests/Presentation/view/widgets/new_patient_card_details.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Requests/cubit/doctor_follow_up_cubit.dart';

class NewPatientsSectionView extends StatelessWidget {
  final String? title;
  const NewPatientsSectionView({super.key, this.title});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DoctorFollowUpCubit, DoctorFollowUpState>(
      builder: (context, state) {
        // 1. حالة التحميل
        if (state is DoctorFollowUpLoading) {
          return Center(
            child: CircularProgressIndicator(color: kSecondaryColor),
          );
        }

        // 2. حالة الفشل
        if (state is DoctorFollowUpFailure) {
          return Center(child: Text(state.errMessage));
        }

        // 3. حالة النجاح (عرض الداتا)
        if (state is DoctorFollowUpSuccess) {
          final requests = state.pendingRequests;

          if (requests.isEmpty) {
            return Center(child: Text("No new requests at the moment"));
          }

          return ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            itemCount: requests.length,
            separatorBuilder: (context, index) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final request = requests[index];

              return NewPatientCard(
                name: request.patientName,
                // ✅ التصحيح هنا: بعتنا subTitle بدل email
                // وعرضنا بيانات تفيد الدكتور (السن وفصيلة الدم)
                subTitle: "Age: ${request.age}  |  Blood: ${request.bloodType}",

                buttonText: title ?? 'Confirm',
                imagePath: Assets.imagesNewPatient,
                onTap: () async {
                  // ✅ خليناها async
                  // 1. روح لصفحة التفاصيل واستنى الدكتور ياخد قرار ويرجع
                  await GoRouter.of(context).push(
                    AppRouter.kNewPatientFollowUpRequestDetailsView,
                    extra: request.requestId,
                  );

                  // 2. أول ما يرجع (الـ pop يحصل)، اعمل ريفريش للـ Cubit بتاع الصفحة الرئيسية
                  if (context.mounted) {
                    context.read<DoctorFollowUpCubit>().fetchPendingRequests();
                  }
                },
              );
            },
          );
        }

        return const SizedBox();
      },
    );
  }
}
