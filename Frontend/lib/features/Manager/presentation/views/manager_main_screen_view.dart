import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/Core/utils/app_router.dart';
import 'package:medi_cloud_app/features/Manager/cubit/manger_cubit.dart';
import 'package:medi_cloud_app/features/Manager/presentation/views/widgets/manager_logo_header.dart';
import 'package:medi_cloud_app/features/Manager/presentation/views/widgets/query_result_table.dart';
import 'widgets/query_selection_section.dart';
import 'package:supabase_flutter/supabase_flutter.dart'; // 👈 ضروري عشان الـ signOut
import 'package:go_router/go_router.dart';

class ManagerMainScreen extends StatefulWidget {
  const ManagerMainScreen({super.key});

  @override
  State<ManagerMainScreen> createState() => _ManagerMainScreenState();
}

class _ManagerMainScreenState extends State<ManagerMainScreen> {
  String? _selectedQuery;

  // lib/features/Manager/presentation/views/manager_main_screen_view.dart

  @override
  Widget build(BuildContext context) {
    const Color kHeaderBlue = Color(0xff1A4B61);
    const Color kRowBlue = Color(0xffF4F9FF);

    return Scaffold(
      backgroundColor: Colors.white,
      body: BlocProvider(
        create: (context) => MangerCubit(),
        child: BlocBuilder<MangerCubit, MangerState>(
          builder: (context, state) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 10,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. اللوجوهات في الأعلى
                    const ManagerLogosHeader(),
                    const SizedBox(height: 20),

                    // 2. سطر العنوان + زر تسجيل الخروج (دمج احترافي)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Manager Hub",
                          style: TextStyle(
                            color: kHeaderBlue,
                            fontSize: 24, // كبّرنا الخط قليلاً
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        // زر الـ Logout بتصميم "Exit" هادئ
                        IconButton(
                          onPressed: () async {
                            await Supabase.instance.client.auth.signOut();
                            if (context.mounted) {
                              context.go(AppRouter.kPatientLoginView);
                            }
                          },
                          icon: const Icon(
                            Icons
                                .logout_rounded, // أيقونة "بور" تعطي إيحاء إغلاق الجلسة
                            color: Colors.redAccent, // لون أحمر هادئ للتحذير
                            size: 28,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 15),

                    // 3. قسم الاختيار
                    QuerySelectionSection(
                      selectedQuery: _selectedQuery,
                      isLoading: state is MangerLoading,
                      onChanged: (val) => setState(() => _selectedQuery = val),
                      onDone: () {
                        if (_selectedQuery != null) {
                          context.read<MangerCubit>().executeQuery(
                            _selectedQuery!,
                          );
                        }
                      },
                    ),

                    const SizedBox(height: 25),

                    // 4. الجدول (بدون جملة Query Result)
                    Expanded(
                      child: QueryResultTable(
                        state: state,
                        headerColor: kHeaderBlue,
                        rowColor: kRowBlue,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
