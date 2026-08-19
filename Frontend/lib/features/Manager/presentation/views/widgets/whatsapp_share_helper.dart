import 'dart:developer';
import 'package:url_launcher/url_launcher.dart';

class WhatsAppShareHelper {
  static Future<void> shareReportDirectly({
    required String targetPhoneNumber,
    required String shareId, // 🚀 لازم نبعت الـ shareId هنا زي الـ QR
    required String rawToken,
  }) async {
    // تنظيف رقم التليفون
    String formattedNumber = targetPhoneNumber
        .replaceAll('+', '')
        .replaceAll(' ', '');

    // التأكد من وجود كود الدولة (مثال لمصر)
    if (formattedNumber.startsWith('01')) {
      formattedNumber = '20$formattedNumber';
    }

    // 🚀 تجهيز اللينك بالدومين الجديد وإضافة الـ share_id والـ token
    final String deepLink =
        "https://medicloud-live.vercel.app/report?share_id=$shareId&token=$rawToken"; // 👈 التعديل تم هنا

    // تجهيز الرسالة
    final String message =
        "مرحباً،\n\nإليك رابط التقرير الطبي من نظام MediCloud. يرجى الضغط على الرابط التالي للاطلاع عليه:\n$deepLink";

    // تشفير الرسالة
    final String encodedMessage = Uri.encodeComponent(message);

    // 🚀 استخدام البروتوكول المباشر للتطبيق أولاً، ثم المتصفح كبديل
    final Uri nativeAppUri = Uri.parse(
      "whatsapp://send?phone=$formattedNumber&text=$encodedMessage",
    );
    final Uri webUri = Uri.parse(
      "https://wa.me/$formattedNumber?text=$encodedMessage",
    );

    try {
      if (await canLaunchUrl(nativeAppUri)) {
        // هيفتح تطبيق الواتساب مباشرة
        await launchUrl(nativeAppUri, mode: LaunchMode.externalApplication);
      } else if (await canLaunchUrl(webUri)) {
        // لو التطبيق مش موجود، هيفتح المتصفح
        await launchUrl(webUri, mode: LaunchMode.externalApplication);
      } else {
        log("❌ Could not launch WhatsApp");
      }
    } catch (e) {
      log("🔥 Error launching WhatsApp: $e");
    }
  }
}