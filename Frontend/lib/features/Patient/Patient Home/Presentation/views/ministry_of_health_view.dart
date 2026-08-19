import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custom_standard_tab_bar.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custome_app_bar.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Presentation/views/widgets/article_tab_view.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Presentation/views/widgets/guide_line_view.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/cubit/who_content_cubit.dart';

// 🚀 ضيف مسار الـ import بتاع الـ CustomStandardTabBar هنا
// import 'مسار_الملف/custom_standard_tab_bar.dart';

class MinistryOfHealthView extends StatefulWidget {
  const MinistryOfHealthView({super.key});

  @override
  State<MinistryOfHealthView> createState() => _MinistryOfHealthViewState();
}

class _MinistryOfHealthViewState extends State<MinistryOfHealthView>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      // 👈 بننادي على داتا وزارة الصحة بالظبط زي ما موجودة في الـ SQL
      create:
          (context) => WhoContentCubit()..fetchOrgData('ministry_of_health'),
      child: Scaffold(
        backgroundColor: const Color(0xffF8F9FB),
        body: Column(
          children: [
            const CustomAppBar(title: "Ministry of Health"),
            // 🚀 تم التعديل للـ CustomStandardTabBar هنا
            CustomStandardTabBar(
              controller: _tabController,
              isScrollable: true,
              tabs: const ["Articles", "Clinical heart guidelines"],
            ),
            const SizedBox(height: 10),
            Expanded(
              child: BlocBuilder<WhoContentCubit, WhoContentState>(
                builder: (context, state) {
                  if (state is WhoContentLoading) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (state is WhoContentSuccess) {
                    return TabBarView(
                      controller: _tabController,
                      children: [
                        // 👈 لازم تبعت الـ List اللي جاية من الـ State
                        ArticlesTabView(articles: state.articles),
                        GuideLineView(guidelines: state.guidelines),
                      ],
                    );
                  } else if (state is WhoContentFailure) {
                    return Center(child: Text(state.errMessage));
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
