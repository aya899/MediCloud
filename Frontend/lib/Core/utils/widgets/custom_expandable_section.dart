import 'package:flutter/material.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/constant.dart';

class CustomExpandableSection extends StatefulWidget {
  final String title;
  final String fullText; // شلنا الـ shortText لأننا هنقص النص برمجياً أضمن

  const CustomExpandableSection({
    super.key,
    required this.title,
    required this.fullText,
  });

  @override
  State<CustomExpandableSection> createState() => _CustomExpandableSectionState();
}

class _CustomExpandableSectionState extends State<CustomExpandableSection> {
  bool isExpanded = false;

  @override
  Widget build(BuildContext context) {
    // لو النص طويل زيادة عن اللزوم، هنقصه في حالة القفل
    final String displayText = isExpanded 
        ? widget.fullText 
        : (widget.fullText.length > 100 
            ? '${widget.fullText.substring(0, 100)}...' 
            : widget.fullText);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: AppDecorations.borderRadius25,
        boxShadow: [AppDecorations.defaultShadow],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.title,
            style: Styles.textStyle16Bold.copyWith(color: Colors.black87),
          ),
          const SizedBox(height: 12),
          
          // استخدام AnimatedSize بيعمل أنيميشن ناعم لما الطول يتغير
          AnimatedSize(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  displayText,
                  style: Styles.textStyle14.copyWith(color: kGreyColor, height: 1.5),
                ),
                
                // زرار الـ Read More لوحده تحت النص عشان نضمن استجابة اللمس
                GestureDetector(
                  onTap: () {
                    setState(() {
                      isExpanded = !isExpanded;
                    });
                  },
                  child: Padding(
                    padding: const EdgeInsets.only(top: 4.0),
                    child: Text(
                      isExpanded ? ' Read Less' : ' Read More...',
                      style: Styles.textStyle14.copyWith(
                        color: kPrimaryColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}