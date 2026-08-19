import 'package:flutter/material.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/constant.dart';

class CustomExpansionCard extends StatelessWidget {
  final String title;
  final Widget
  content; // 👈 تم التغيير من String لـ Widget عشان نقدر نبعت الـ Column
  final String? category;

  const CustomExpansionCard({
    super.key,
    required this.title,
    required this.content, // الـ content دلوقتي يقدر يشيل أي حاجة
    this.category,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: kWhiteColor,
        borderRadius: AppDecorations.borderRadius16,
        boxShadow: const [AppDecorations.defaultShadow],
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: kTransparentColor),
        child: ExpansionTile(
          collapsedBackgroundColor: kBackgroundColor,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (category != null)
                Text(
                  category!.toUpperCase(),
                  style: Styles.textStyle10Bold.copyWith(
                    color: kDoctorPrimaryColor,
                  ),
                ),
              Text(
                title,
                style: Styles.textStyle16Bold.copyWith(
                  color: kDarkTextColor,
                ),
              ),
            ],
          ),
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16.0),
              decoration: const BoxDecoration(
                color: kWhiteColor,
                border: Border(top: BorderSide(color: kBackgroundColor)),
              ),
              child:
                  content, // 👈 هيعرض الـ Column اللي باعتينه من الـ ListView
            ),
          ],
        ),
      ),
    );
  }
}
