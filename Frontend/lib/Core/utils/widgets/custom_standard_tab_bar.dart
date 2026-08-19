import 'package:flutter/material.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/constant.dart';

class CustomStandardTabBar extends StatelessWidget
    implements PreferredSizeWidget {
  final TabController? controller;
  final List<String> tabs;
  final bool isCompact;
  final EdgeInsetsGeometry? margin;
  final Color backgroundColor;
  final ValueChanged<int>? onTap;
  final bool isScrollable;

  const CustomStandardTabBar({
    super.key,
    this.controller,
    required this.tabs,
    this.isCompact = false,
    this.margin,
    this.backgroundColor = const Color(0xffF0F3FA),
    this.onTap,
    this.isScrollable = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin:
          margin ??
          (isCompact
              ? EdgeInsets.zero
              : const EdgeInsets.symmetric(horizontal: 20)),
      height: isCompact ? 36 : 46,
      decoration: const BoxDecoration(color: Colors.transparent),
      child: TabBar(
        controller: controller,
        onTap: onTap,
        isScrollable: isScrollable,
        // 🚀 التعديل هنا: خلينا المحاذاة في النص بدل الشمال
        tabAlignment: isScrollable ? TabAlignment.center : null,
        dividerColor: Colors.transparent,
        indicatorColor: kSecondaryColor,
        indicatorWeight: 3.0,
        indicatorSize: TabBarIndicatorSize.label,
        labelColor: kSecondaryColor,
        unselectedLabelColor: kGreyColor,
        labelPadding:
            isScrollable ? const EdgeInsets.symmetric(horizontal: 16) : null,
        labelStyle: (isCompact ? Styles.textStyle12 : Styles.textStyle16Medium)
            .copyWith(fontWeight: FontWeight.w600),
        unselectedLabelStyle: (isCompact
                ? Styles.textStyle12
                : Styles.textStyle16Medium)
            .copyWith(fontWeight: FontWeight.w400),
        tabs: tabs.map((t) => Tab(text: t)).toList(),
      ),
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(isCompact ? 36 : 46);
}
