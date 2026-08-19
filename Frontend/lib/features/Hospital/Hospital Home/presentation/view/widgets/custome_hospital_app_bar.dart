import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:medi_cloud_app/Core/utils/app_router.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/Core/notifications/hospital/presentation/view_model/hospital_notification_cubit.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CustomeHospitalAppBar extends StatefulWidget {
  const CustomeHospitalAppBar({super.key});

  @override
  State<CustomeHospitalAppBar> createState() => _CustomeHospitalAppBarState();
}

class _CustomeHospitalAppBarState extends State<CustomeHospitalAppBar> {
  String hospitalName = "Loading..."; // 🚀 قيمة مبدئية لحد ما الداتا تيجي

  @override
  void initState() {
    super.initState();
    _fetchHospitalName(); // 🚀 جلب الاسم أول ما الشاشة تفتح
  }

  Future<void> _fetchHospitalName() async {
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user != null) {
        // 🚀 بنكلم جدول الـ hospitals ونجيب حقل الـ name بناءً على الـ auth_id
        final response =
            await Supabase.instance.client
                .from('hospitals')
                .select('name')
                .eq('auth_id', user.id)
                .single();

        if (mounted) {
          setState(() {
            hospitalName = response['name'] ?? "My Hospital";
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          hospitalName = "Hospital"; // Fallback لو حصل أي خطأ
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            // زر الـ Logout
            GestureDetector(
              onTap: () async {
                try {
                  await Supabase.instance.client.auth.signOut();
                  if (context.mounted) {
                    context.go(
                      AppRouter.kPatientLoginView,
                    ); // تأكد من الـ Route الصحيح
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Logout failed: ${e.toString()}")),
                    );
                  }
                }
              },
              child: const Icon(
                Icons.logout_rounded,
                size: 28,
                color: Colors.red,
              ),
            ),
            const SizedBox(width: 10),

            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hello,',
                  style: Styles.textStyle14.copyWith(color: kGreyColor),
                ),
                // 🚀 تم إصلاح التداخل هنا
                Text(
                  hospitalName, // 🚀 هنا بنعرض الاسم الديناميكي
                  style: Styles.textStyle16Bold.copyWith(
                    color: const Color(0xff0d1b33),
                  ),
                ),
              ],
            ),
            const Spacer(),

            BlocBuilder<HospitalNotificationCubit, HospitalNotificationState>(
              builder: (context, state) {
                int unreadCount = 0;
                if (state is HospitalNotificationSuccess) {
                  unreadCount = state.unreadCount;
                }

                return GestureDetector(
                  onTap: () {
                    GoRouter.of(
                      context,
                    ).push(AppRouter.kHospitalNotificationView);
                  },
                  child: Stack(
                    children: [
                      const Icon(
                        Icons.notifications_none_rounded,
                        size: 32,
                        color: Color(0xff0d1b33),
                      ),
                      if (unreadCount > 0)
                        Positioned(
                          right: 0,
                          top: 0,
                          child: Container(
                            padding: const EdgeInsets.all(2),
                            decoration: const BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                            ),
                            constraints: const BoxConstraints(
                              minWidth: 16,
                              minHeight: 16,
                            ),
                            child: Center(
                              child: Text(
                                unreadCount > 99 ? '99+' : '$unreadCount',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ],
    );
  }
}
