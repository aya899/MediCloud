import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custome_inner_app_bar.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custom_standard_tab_bar.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Doctor/Doctor%20Home/Presentation/view/widgets/Custome_expansion_card.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/cubit/who_content_cubit.dart';
import 'package:url_launcher/url_launcher.dart';

class GuideLinesDetailsView extends StatefulWidget {
  const GuideLinesDetailsView({super.key});

  @override
  State<GuideLinesDetailsView> createState() => _GuideLinesDetailsViewState();
}

class _GuideLinesDetailsViewState extends State<GuideLinesDetailsView>
    with SingleTickerProviderStateMixin {
  late TabController tabController;

  // 👈 تأكد أن هذه المسميات تطابق عمود organization في الداتابيز تماماً
  final List<String> organizations = [
    "who",
    "ministry_of_health",
    "doctors_syndicate",
  ];

  @override
  void initState() {
    super.initState();
    tabController = TabController(length: 3, vsync: this);

    // نداء أول تابة عند الفتح
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<WhoContentCubit>().fetchOrgData(organizations[0]);
      }
    });

    // استماع لتغيير التابات
    tabController.addListener(() {
      if (!tabController.indexIsChanging) {
        context.read<WhoContentCubit>().fetchOrgData(
          organizations[tabController.index],
        );
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    tabController.dispose();
    super.dispose();
  }

  // 👈 دالة لفتح الروابط الخارجية (مثل ملفات الـ PDF أو المواقع الطبية)
  Future<void> _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Could not open the source link")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            const CustomInnerAppBar(
              title: "Medical Guidelines",
              showBackButton: true,
            ),
            const SizedBox(height: 10),
            CustomStandardTabBar(
              controller: tabController,
              isScrollable: true,
              tabs: const [
                "Ministry of Health",
                "WHO",
                "Doctor Syndicate",
              ],
              margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            ),
            const SizedBox(height: 8),

            // 2. عرض المحتوى (المقالات والإرشادات)
            Expanded(
              child: BlocBuilder<WhoContentCubit, WhoContentState>(
                builder: (context, state) {
                  if (state is WhoContentLoading) {
                    return const Center(
                      child: CircularProgressIndicator(color: kSecondaryColor),
                    );
                  }

                  if (state is WhoContentSuccess) {
                    // دمج الإرشادات والمقالات في قائمة واحدة لعرضها
                    final allItems = [...state.guidelines, ...state.articles];

                    if (allItems.isEmpty) {
                      return const Center(
                        child: Text("No guidelines found for this section."),
                      );
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                      itemCount: allItems.length,
                      itemBuilder: (context, index) {
                        final item = allItems[index];

                        // 👈 معرفة نوع العنصر (لو عنده protocolSummary يبقى إرشاد طبي)
                        final bool isGuideline = item.protocolSummary != null;

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: CustomExpansionCard(
                            // تمييز العنوان بناءً على النوع
                            title:
                                isGuideline
                                    ? "[Protocol] ${item.title}"
                                    : "[Article] ${item.title}",

                            // محتوى الكارد الممتد
                            content: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.protocolSummary ??
                                      "Summary not available for this article.",
                                  style: Styles.textStyle14.copyWith(
                                    height: 1.6,
                                    color: kDarkTextColor.withOpacity(0.8),
                                  ),
                                ),

                                // إظهار زرار "قراءة المزيد" لو الرابط موجود
                                if (item.contentUrl != null &&
                                    item.contentUrl!.isNotEmpty) ...[
                                  const SizedBox(height: 12),
                                  const Divider(),
                                  TextButton.icon(
                                    onPressed:
                                        () => _launchURL(item.contentUrl!),
                                    icon: const Icon(
                                      Icons.open_in_new,
                                      size: 18,
                                      color: kSecondaryColor,
                                    ),
                                    label: Text(
                                      "View Official Source",
                                      style: Styles.textStyle14Bold.copyWith(
                                        color: kSecondaryColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  }

                  if (state is WhoContentFailure) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            color: Colors.red,
                            size: 40,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            "Error: ${state.errMessage}",
                            style: Styles.textStyle14.copyWith(color: kErrorColor),
                          ),
                        ],
                      ),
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
