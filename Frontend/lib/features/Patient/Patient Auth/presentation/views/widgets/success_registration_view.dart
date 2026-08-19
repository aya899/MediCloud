import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:medi_cloud_app/Core/utils/app_router.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custom_button.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Auth/presentation/views/widgets/success_registration_card.dart';

class SuccessRegistrationView extends StatelessWidget {
  final Color? buttonColor;
  final VoidCallback? onLoginTap;
  final String? titleText;

  const SuccessRegistrationView({
    super.key,
    this.buttonColor,
    this.onLoginTap,
    this.titleText,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF8F9FA), // لون هادي للخلفية
      body: SizedBox(
        width: double.infinity, // عشان يضمن التوسيط الأفقي
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center, // توسيط رأسي
          crossAxisAlignment: CrossAxisAlignment.center, // توسيط أفقي
          children: [
            // الكارت الأبيض اللي فيه علامة الصح
            SucessRegistrationCard(
              title: titleText,
            ),
            const SizedBox(height: 60), // مسافة بين الكارت والزرار
            // زرار الـ Log in
            CustomButton(
              text: "Log in",
              width: 191,
              backgroundColor: buttonColor,
              onPressed: onLoginTap ?? () {
                // استخدام go بيمسح أي صفحات قديمة ويروح للي إنت عايزه
                GoRouter.of(context).go(AppRouter.kPatientLoginView);
              },
            ),
          ],
        ),
      ),
    );
  }
}
