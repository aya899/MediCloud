import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custom_standard_tab_bar.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custome_app_bar.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Presentation/views/widgets/article_tab_view.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Presentation/views/widgets/guide_line_view.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/cubit/who_content_cubit.dart';

// 🚀 ضيف مسار الـ import بتاع الـ CustomStandardTabBar هنا
// import 'مسار_الملف/custom_standard_tab_bar.dart';

class WorldHealthOrganizationView extends StatefulWidget {
  const WorldHealthOrganizationView({super.key});

  @override
  State<WorldHealthOrganizationView> createState() =>
      _WorldHealthOrganizationViewState();
}

class _WorldHealthOrganizationViewState
    extends State<WorldHealthOrganizationView>
    with SingleTickerProviderStateMixin {
  late TabController tabController;

  @override
  void initState() {
    super.initState();
    tabController = TabController(length: 2, vsync: this);
    tabController.addListener(() {
      if (!tabController.indexIsChanging) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // 1. غلفنا الشاشة بـ BlocProvider عشان تبدأ تحمل الداتا فوراً
    return BlocProvider(
      create:
          (context) =>
              WhoContentCubit()..fetchWhoData(),
      child: Scaffold(
        body: Column(
          children: [
            const CustomAppBar(title: "World Health Organization"),

            // 🚀 تم التعديل للـ CustomStandardTabBar هنا
            CustomStandardTabBar(
              controller: tabController,
              isScrollable: true,
              tabs: const ["Articles", "Clinical heart guidelines"],
            ),

            const SizedBox(height: 10),

            // 3. عرض المحتوى بناءً على حالة الـ Cubit
            Expanded(
              child: BlocBuilder<WhoContentCubit, WhoContentState>(
                builder: (context, state) {
                  if (state is WhoContentLoading) {
                    return const Center(
                      child: CircularProgressIndicator(color: Colors.teal),
                    );
                  } else if (state is WhoContentFailure) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            size: 50,
                            color: Colors.red,
                          ),
                          const SizedBox(height: 10),
                          Text("Error: ${state.errMessage}"),
                          ElevatedButton(
                            onPressed:
                                () => context
                                    .read<WhoContentCubit>()
                                    .fetchWhoData(),
                            child: const Text("Retry"),
                          ),
                        ],
                      ),
                    );
                  } else if (state is WhoContentSuccess) {
                    // نمرر البيانات الحقيقية للـ TabBarView
                    return TabBarView(
                      controller: tabController,
                      children: [
                        ArticlesTabView(articles: state.articles),
                        GuideLineView(guidelines: state.guidelines),
                      ],
                    );
                  }
                  return const SizedBox();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}