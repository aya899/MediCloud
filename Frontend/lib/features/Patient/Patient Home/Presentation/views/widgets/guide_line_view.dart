import 'package:flutter/material.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Data/models/WHO_content_model.dart';

class GuideLineView extends StatelessWidget {
  final List<WhoContentModel> guidelines;
  const GuideLineView({super.key, required this.guidelines});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(20),
      itemCount: guidelines.length,
      separatorBuilder: (context, index) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        final guide = guidelines[index];
        return Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(16)),
          child: Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              collapsedBackgroundColor: Colors.white,
              backgroundColor: const Color(0xffe1edeb),
              title: Text(guide.title, style: Styles.textStyle18Medium),
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    border: Border(top: BorderSide(color: Color(0xffE0E0E0))),
                  ),
                  child: Text(
                    guide.protocolSummary ?? "No details available.",
                    style: const TextStyle(
                      color: Color(0xff49454F),
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
