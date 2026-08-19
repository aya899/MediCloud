import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medi_cloud_app/Core/utils/app_images.dart';
import 'package:medi_cloud_app/Core/utils/app_router.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Presentation/views/widgets/drawer_footer.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Presentation/views/widgets/drawer_header.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Presentation/views/widgets/drawer_item.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/cubit/patient_profile_appearance_cubit.dart';

class CustomDrawer extends StatelessWidget {
  const CustomDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    double drawerWidth = MediaQuery.of(context).size.width * 0.9;
    return Drawer(
      width: drawerWidth,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      backgroundColor: const Color(0xffF1F8F8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // الـ BlocBuilder هنا بيضمن إن الصورة والاسم يتحدثوا فوراً
          BlocBuilder<
            PatientProfileAppearanceCubit,
            PatientProfileAppearanceState
          >(
            builder: (context, state) {
              String name = "Patient";
              String? photoUrl;

              // لو جلب البيانات نجح
              if (state is PatientProfileAppearanceSuccess) {
                name = state.patient.fullName;
                photoUrl = state.patient.photoUrl;
              }
              // لو بنحدث البيانات، بنعرض آخر بيانات كانت موجودة عشان ما تظهرش فاضية
              else if (state is PatientProfileAppearanceUpdating) {
                name = state.patient.fullName;
                photoUrl = state.patient.photoUrl;
              }

              return drawerHeader(
                name: name,
                photoUrl: photoUrl, // 👈 بنمرر رابط الصورة للهيدر
              );
            },
          ),

          const SizedBox(height: 20),

          Expanded(
            child: ListView(
              padding: EdgeInsets.zero, // لإزالة أي مسافة افتراضية علوية
              children: [
                drawerItem(
                  icon: Icons.person_outline,
                  title: 'Profile',
                  onTap: () {
                    Navigator.pop(context); // قفل الدراور
                    GoRouter.of(context).push(AppRouter.kPatientProfileView);
                  },
                ),
                drawerItem(
                  icon: Icons.watch_rounded,
                  title: 'My Wearable Device',
                  onTap: () {
                    Navigator.pop(context);
                    GoRouter.of(
                      context,
                    ).push(AppRouter.kWearableDeviceStatusView);
                    GoRouter.of(context).push(AppRouter.kWearableDeviceStatusView);
                  },
                ),

                drawerItem(
                  imagePath: Assets.imagesIncurance,
                  title: 'Insurance',
                  onTap: () {
                    Navigator.pop(context);
                    GoRouter.of(context).push(AppRouter.kInsuranceView);
                  },
                ),
                drawerItem(
                  imagePath: Assets.imagesMinistryOfHealth,
                  title: 'Ministry of Health',
                  onTap: () {
                    Navigator.pop(context);
                    GoRouter.of(context).push(AppRouter.kMinistryOfHealthView);
                  },
                ),
                drawerItem(
                  imagePath: Assets.imagesWHO,
                  title: 'World Health Organization',
                  onTap: () {
                    Navigator.pop(context);
                    GoRouter.of(
                      context,
                    ).push(AppRouter.kWorldHealthOrganizationView);
                  },
                ),
                drawerItem(
                  icon: Icons.insights_rounded,
                  title: 'Management Insights',
                  onTap: () {
                    Navigator.pop(context);
                    GoRouter.of(context).push(
                      '/patientSharedInsights',
                    ); // تأكد من المسار في AppRouter
                  },
                ),
              ],
            ),
          ),

          // تذييل الدراور (Log out غالباً)
          drawerFooter(context),
        ],
      ),
    );
  }
}
