import 'package:flutter/material.dart';
import 'package:medi_cloud_app/Core/utils/app_images.dart';
import 'package:medi_cloud_app/constant.dart';

class CustomeHospitalNavBar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  const CustomeHospitalNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 80, 
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(30),
          topRight: Radius.circular(30),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // --- Tab 0: Home (لسه أيقونة زي ما هي) ---
          _buildNavItem(
            index: 0,
            icon: Icons.home_filled,
            unselectedIcon: Icons.home_outlined,
          ),

          // --- Tab 1: Dashboard (استخدام صورة) ---
          _buildNavItem(
            index: 1,
            imagePath: Assets.imagesHeadSideMask, // حط مسار صورتك هنا
          ),

          // --- Tab 2: Profile (استخدام صورة) ---
          _buildNavItem(
            index: 2,
            imagePath: Assets.imagesStethoscope, // حط مسار صورتك هنا
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    IconData? icon, // خليناها اختيارية
    IconData? unselectedIcon, // خليناها اختيارية
    String? imagePath, // ضفنا مسار الصورة
  }) {
    final isSelected = currentIndex == index;

    return GestureDetector(
      onTap: () => onTap(index),
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
        child: imagePath != null 
          // لو باعت صورة، هيعرضها
          ? Image.asset(
              imagePath,
              width: 28,
              height: 28,
              // التلوين بناءً على حالة الاختيار
              color: isSelected ? kDoctorPrimaryColor : Colors.grey,
            )
          // لو مش باعت صورة، هيعرض الأيقونة العادية
          : Icon(
              isSelected ? icon : unselectedIcon,
              size: 28,
              color: isSelected ? kDoctorPrimaryColor : Colors.grey, 
            ),
      ),
    );
  }
}