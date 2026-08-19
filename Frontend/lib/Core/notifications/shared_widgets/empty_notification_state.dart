import 'package:flutter/material.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';

class EmptyNotificationState extends StatelessWidget {
  final bool isLoading;
  final String message;

  const EmptyNotificationState({
    super.key,
    this.isLoading = false,
    this.message = 'No notifications',
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: kPrimaryColor),
      );
    }

    return Center(
      child: Text(
        message,
        style: Styles.textStyle16Bold.copyWith(
          color: kGreyColor,
        ),
      ),
    );
  }
}
