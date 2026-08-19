import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart'; // ✅ لازم الـ import ده
import 'package:supabase_flutter/supabase_flutter.dart'; // ✅ لازم الـ import ده
import 'package:medi_cloud_app/Core/utils/app_router.dart';
import 'package:medi_cloud_app/Core/utils/textStyles.dart';

// ✅ أضفنا BuildContext context كـ parameter
Widget drawerFooter(BuildContext context) {
  return Padding(
    padding: const EdgeInsets.only(left: 40, bottom: 30),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextButton(
          style: TextButton.styleFrom(
            padding: EdgeInsets.zero,
            minimumSize: const Size(0, 30),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          onPressed: () {
            // كود الـ Help
            context.pop(); // عشان نقفل الـ Drawer الأول
            context.push(AppRouter.kHelpView); // نفتح صفحة المساعدة
          },
          child: Text(
            'Help?',
            style: Styles.textStyle18Medium.copyWith(color: Colors.black87),
          ),
        ),
        TextButton(
          style: TextButton.styleFrom(
            padding: EdgeInsets.zero,
            minimumSize: const Size(0, 30),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          onPressed: () async {
            // 🛑 تنفيذ الـ Logout
            try {
              // 1. تسجيل الخروج من Supabase لمسح الـ Session
              await Supabase.instance.client.auth.signOut();

              // 2. التوجه لصفحة الـ Login ومسح كل الصفحات اللي فاتت (أمان)
              if (context.mounted) {
                // استخدمت .go عشان يصفر الـ Navigation Stack
                context.go(AppRouter.kPatientLoginView);
              }
            } catch (e) {
              // لو حصل مشكلة اعرض رسالة خطأ بسيطة
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Logout failed: ${e.toString()}")),
                );
              }
            }
          },
          child: const Text(
            'Log out',
            style: TextStyle(
              color: Color(0xffA10606),
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    ),
  );
}
