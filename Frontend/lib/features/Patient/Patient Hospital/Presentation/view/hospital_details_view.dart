import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medi_cloud_app/Core/utils/app_router.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Hospital/Data/models/hospital_model.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Hospital/Presentation/view%20model/hospital_details_cubit.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Hospital/Presentation/view/widgets/explore/hospital_details_view_body.dart';

class HospitalDetailsView extends StatelessWidget {
  final HospitalModel hospital;

  const HospitalDetailsView({super.key, required this.hospital});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackgroundColor,
      body: BlocListener<HospitalDetailsCubit, HospitalDetailsState>(
        listener: (context, state) {
          // ==========================================
          // لو الريكويست اتبعت بنجاح (هنا التعديل)
          // ==========================================
          if (state is HospitalJoinSuccess) {
            // 1. نظهر رسالة خضراء صغيرة من تحت
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.green,
                behavior: SnackBarBehavior.floating,
              ),
            );

            // 2. وننقله أوتوماتيك لصفحة الـ Success اللي إنت كنت عاملها للزرار
            // وبنبعت معاها الداتا بتاعت المستشفى زي ما إنت كنت عامل
            GoRouter.of(
              context,
            ).push(AppRouter.kSuccessHospitalJoinView, extra: hospital);
          }

          // ==========================================
          // لو حصل إيرور (مثلاً مفيش نت)
          // ==========================================
          if (state is HospitalDetailsError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        },
        child: HospitalDetailsViewBody(hospital: hospital),
      ),
    );
  }
}
