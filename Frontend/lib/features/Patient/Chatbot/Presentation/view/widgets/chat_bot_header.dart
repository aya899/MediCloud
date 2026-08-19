import 'package:flutter/material.dart';
import 'package:medi_cloud_app/Core/utils/app_images.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'package:medi_cloud_app/constant.dart';

class ChatbotHeader extends StatelessWidget {
  final VoidCallback onReset;

  const ChatbotHeader({super.key, required this.onReset});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 20,
            backgroundColor: kPrimaryColor,
            child: Image(image: AssetImage(Assets.imagesMedicloudChatBotLogo)),
          ),
          const SizedBox(width: 12),
          Text(
            "MediCloud AI",
            style: Styles.textStyle18Bold.copyWith(color: kPrimaryColor),
          ),
          const Spacer(),
          IconButton(
            onPressed: onReset,
            icon: const Icon(Icons.refresh, color: kPrimaryColor),
          ),
        ],
      ),
    );
  }
}