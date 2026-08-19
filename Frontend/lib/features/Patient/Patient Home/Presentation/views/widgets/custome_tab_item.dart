import 'package:flutter/material.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';

class CustomTabItem extends StatelessWidget {
  final String text;
  final IconData icon;
  final bool isSelected;
  final Color selectedBackgroundColor;
  final Color contentColor;
  final MainAxisSize? mainAxisSize; // نولابل زي ما طلبت

  const CustomTabItem({
    super.key,
    required this.text,
    required this.icon,
    required this.isSelected,
    this.selectedBackgroundColor = const Color(0xffC3CADE),
    this.contentColor = const Color(0xff4A4459),
    this.mainAxisSize,
  });

  @override
  Widget build(BuildContext context) {
    return Tab(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        // المنطق اللي كنت ماشي بيه للـ width
        width: mainAxisSize == MainAxisSize.max ? double.infinity : null,
        decoration: BoxDecoration(
          color: isSelected ? selectedBackgroundColor : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? Colors.transparent : Colors.grey.shade300,
          ),
        ),
        child: Row(
          mainAxisSize: mainAxisSize ?? MainAxisSize.min,
          children: [
            if (isSelected) ...[
              Icon(icon, size: 16, color: contentColor),
              const SizedBox(width: 4),
            ],
            Flexible(
              child: Text(
                text,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Styles.textStyle16Medium.copyWith(
                  color: contentColor,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}