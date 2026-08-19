import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medi_cloud_app/Core/utils/app_images.dart';
import 'package:medi_cloud_app/Core/utils/app_router.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Home/cubit/doctor_profile_appearance_cubit.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Presentation/views/widgets/drawer_footer.dart';

class CustomDoctorDrawer extends StatelessWidget {
  const CustomDoctorDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    double drawerWidth = MediaQuery.of(context).size.width * 0.9;

    return Drawer(
      width: drawerWidth,
      backgroundColor: kBackgroundColor,
      child: BlocBuilder<
        DoctorProfileAppearanceCubit,
        DoctorProfileAppearanceState
      >(
        builder: (context, state) {
          String fullName = "Doctor";
          String? profileImageUrl;

          if (state is DoctorProfileAppearanceSuccess) {
            fullName = "${state.doctor.firstName} ${state.doctor.lastName}";
            profileImageUrl =
                state.doctor.photoUrl; // 🚀 ربطناها بالموديل بتاعك
          } else if (state is DoctorProfileAppearanceUpdating) {
            fullName = "${state.doctor.firstName} ${state.doctor.lastName}";
            profileImageUrl =
                state.doctor.photoUrl; // 🚀 ربطناها بالموديل بتاعك
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Header Section
              Container(
                width: double.infinity,
                padding: const EdgeInsets.only(top: 70, left: 30, bottom: 30),
                color: kBackgroundColor,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 🚀 عرض الصورة الديناميكية أو الصورة الافتراضية
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: kTransparentColor,
                      backgroundImage:
                          (profileImageUrl != null &&
                                  profileImageUrl.isNotEmpty)
                              ? NetworkImage(profileImageUrl) as ImageProvider
                              : const AssetImage(Assets.imagesDoctor),
                      onBackgroundImageError:
                          (profileImageUrl != null &&
                                  profileImageUrl.isNotEmpty)
                              ? (exception, stackTrace) {
                                debugPrint(
                                  'Error loading profile image: $exception',
                                );
                              }
                              : null,
                    ),
                    const SizedBox(height: 15),
                    Text(
                      "Dr $fullName",
                      style: Styles.textStyle22Bold.copyWith(
                        color: kShadePrimaryColor,
                      ),
                    ),
                  ],
                ),
              ),

              const Divider(
                color: kGreyColor,
                thickness: 0.2,
                indent: 30,
                endIndent: 30,
              ),
              const SizedBox(height: 10),

              // 2. Navigation Items
              _DrawerNavItem(
                icon: Icons.person_outline,
                title: 'Profile',
                onTap: () {
                  Navigator.pop(context); // Close drawer
                  GoRouter.of(context).push(AppRouter.kDoctorProfileView);
                },
              ),

              _DrawerNavItem(
                icon: Icons.menu_book_outlined,
                title: 'Guidelines',
                onTap: () {
                  Navigator.pop(context); // Close drawer
                  GoRouter.of(context).push(AppRouter.kGuidelinesDetailsView);
                },
              ),
              _DrawerNavItem(
                icon: Icons.analytics_outlined,
                title: 'Managment Insights',
                onTap: () {
                  Navigator.pop(context); // قفل الدراور الأول
                  GoRouter.of(
                    context,
                  ).push(AppRouter.kDoctorSharedInsightsView);
                },
              ),

              const Spacer(),

              // 3. Footer
              drawerFooter(context),
              const SizedBox(height: 80),
            ],
          );
        },
      ),
    );
  }
}

/// Reusable drawer navigation item
class _DrawerNavItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _DrawerNavItem({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 30),
      leading: Icon(icon, color: kDarkTextColor, size: 24),
      title: Text(
        title,
        style: Styles.textStyle16Medium.copyWith(color: kDarkTextColor),
      ),
      trailing: const Icon(Icons.chevron_right, color: kGreyColor, size: 22),
      onTap: onTap,
    );
  }
}
