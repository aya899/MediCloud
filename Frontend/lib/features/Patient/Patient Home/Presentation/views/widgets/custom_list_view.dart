import 'package:flutter/material.dart';

class CustomHorizontalListView extends StatelessWidget {
  final double height;
  final int itemCount;
  // التعديل هنا: بدل Widget خليناها IndexedWidgetBuilder عشان نبعت بيانات مختلفة لكل index
  final IndexedWidgetBuilder itemBuilder; 

  const CustomHorizontalListView({
    super.key,
    required this.height,
    required this.itemCount,
    required this.itemBuilder, // اتغيرت هنا
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: itemCount,
        separatorBuilder: (context, index) => const SizedBox(width: 15),
        itemBuilder: itemBuilder, // بنباصي الـ builder مباشرة
      ),
    );
  }
}