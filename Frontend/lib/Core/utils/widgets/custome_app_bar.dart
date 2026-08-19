import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:medi_cloud_app/Core/utils/app_images.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/constant.dart';
// 🚀 استدعاء الفايل اللي فيه الـ GlobalKey عشان نربط الـ Drawer
import 'package:medi_cloud_app/features/Doctor/Doctor%20Home/Presentation/view/widgets/doctor_main_screen.dart';

class CustomAuthAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final Color? iconColor;
  final Color? titleColor;
  final VoidCallback? onBack;
  final bool showBackButton;

  const CustomAuthAppBar({
    super.key,
    required this.title,
    this.iconColor,
    this.titleColor,
    this.onBack,
    this.showBackButton = true,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      centerTitle: true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      leading:
          showBackButton
              ? IconButton(
                icon: Icon(
                  Icons.arrow_back,
                  color: iconColor ?? const Color(0xff363853),
                  size: 32,
                ),
                onPressed: onBack ?? () => Navigator.pop(context),
              )
              : null,
      title: Text(
        title,
        style: Styles.textStyle24Bold.copyWith(
          color: titleColor ?? kPrimaryColor,
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

// 🚀 تم إعادة بناء CustomAppBar بالكامل ليتطابق مع CustomInnerAppBar
class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final Color? iconColor;
  final Color? textColor;
  final bool showEditIcon;
  final bool showBackButton;
  final VoidCallback? onEditTap;
  final IconData? editIcon;

  const CustomAppBar({
    super.key,
    required this.title,
    this.iconColor,
    this.textColor,
    this.showEditIcon = false,
    this.showBackButton = true,
    this.onEditTap,
    this.editIcon,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      elevation: 0,
      scrolledUnderElevation:
          0, // 🚀 السطر ده هو اللي بيحل مشكلة تغيير اللون مع السكرول
      backgroundColor: kBackgroundColor,
      centerTitle: true,
      iconTheme: IconThemeData(color: iconColor ?? kDarkTextColor),
      leading:
          showBackButton
              ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () {
                  if (Navigator.of(context).canPop()) {
                    Navigator.of(context).pop();
                  } else {
                    GoRouter.of(context).pop();
                  }
                },
              )
              : null,
      title: Text(
        title,
        style: Styles.textStyle20Bold.copyWith(
          color: textColor ?? kDarkTextColor,
        ),
      ),
      actions: [
        if (showEditIcon)
          IconButton(
            onPressed: onEditTap ?? () {},
            padding: const EdgeInsets.only(right: 16.0),
            icon:
                editIcon != null
                    ? Icon(
                      editIcon,
                      color: iconColor ?? kDoctorPrimaryColor,
                      size: 28,
                    )
                    : Image.asset(
                      Assets.imagesEditButton,
                      height: 28,
                      width: 28,
                      fit: BoxFit.contain,
                    ),
          ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class CustomHomeAppbar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String subtitle;
  final Widget? trailingIcon;
  final VoidCallback? onLeadingTap;

  const CustomHomeAppbar({
    super.key,
    required this.title,
    required this.subtitle,
    this.trailingIcon,
    this.onLeadingTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor:
          kBackgroundColor, // 🚀 التعديل هنا لتوحيد لون الخلفية بدلاً من kWhiteColor
      elevation: 0,
      toolbarHeight: 90.0,
      centerTitle: false,
      titleSpacing: 0,
      iconTheme: const IconThemeData(
        color: kDarkTextColor,
      ), // 🚀 توحيد الأيقونات للون الغامق
      leading: IconButton(
        padding: const EdgeInsets.only(left: 16.0),
        icon: const Icon(Icons.menu, size: 30),
        onPressed:
            onLeadingTap ??
            () {
              if (doctorMainScaffoldKey.currentState != null) {
                doctorMainScaffoldKey.currentState!.openDrawer();
              } else {
                Scaffold.of(context).openDrawer();
              }
            },
      ),
      title: Padding(
        padding: const EdgeInsets.only(left: 8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              subtitle,
              style: Styles.textStyle12.copyWith(color: kGreyColor),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: Styles.textStyle20Bold.copyWith(color: kDarkTextColor),
            ),
          ],
        ),
      ),
      actions: [
        if (trailingIcon != null)
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: trailingIcon!,
          ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(90.0);
}
