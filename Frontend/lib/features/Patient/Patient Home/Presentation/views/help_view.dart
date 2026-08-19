import 'package:flutter/material.dart';
import 'package:medi_cloud_app/Core/utils/widgets/custome_app_bar.dart';
import 'package:medi_cloud_app/constant.dart'; // تأكد من مسار الـ kPrimaryColor

class HelpView extends StatelessWidget {
  const HelpView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          kBackgroundColor, // 👈 تم تعديل لون الخلفية ليتناسب مع التصميم العام
      appBar: const CustomAppBar(title: "Help & Support"),

      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // 1. Header Section
          const Center(
            child: Icon(
              Icons.support_agent_rounded,
              size: 80,
              color: kPrimaryColor,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            "How can we help you today?",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xff1A4B61),
            ),
          ),
          const SizedBox(height: 30),

          // 2. Contact Options Row (تم التعديل هنا لإضافة الرقم والإيميل) 🚀
          Row(
            children: [
              Expanded(
                child: _buildContactCard(
                  icon: Icons.headset_mic_rounded,
                  title: "Hotline",
                  subTitle: "16050", // 👈 الخط الساخن
                  onTap: () {
                    // لو حابب قدام تضيف باكدج url_launcher عشان يتصل بجد:
                    // launchUrl(Uri.parse('tel:16050'));
                  },
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildContactCard(
                  icon: Icons.alternate_email_rounded,
                  title: "Email Us",
                  subTitle: "support@medicloud.app", // 👈 الإيميل
                  onTap: () {
                    // launchUrl(Uri.parse('mailto:support@medicloud.app'));
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 30),

          // 3. FAQ Section
          const Text(
            "Frequently Asked Questions:",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xff1A4B61),
            ),
          ),
          const SizedBox(height: 16),

          _buildFAQItem(
            question: "How do I generate a secure QR code for my reports?",
            answer:
                "Go to the 'Management Insights' page, select the report you want to view, and click 'Generate & View'. The QR code will be active for 30 minutes.",
          ),
          _buildFAQItem(
            question: "How can I update my insurance information?",
            answer:
                "Navigate to the 'Insurance' tab from the side menu. There you can view your current coverage and submit new claims.",
          ),
          _buildFAQItem(
            question: "What should I do if my wearable device disconnects?",
            answer:
                "Ensure bluetooth is enabled on your phone. Go to 'My Wearable Device' in the menu and click 'Reconnect' to sync your vitals.",
          ),
          _buildFAQItem(
            question: "Is my medical data secure?",
            answer:
                "Yes, MediCloud uses end-to-end encryption. Your insights and records are protected and can only be accessed by authorized healthcare providers.",
          ),
        ],
      ),
    );
  }

  // 🚀 Widget لكروت التواصل السريعة (تم تعديله عشان يستقبل الـ subTitle ويعرضه بخط أصغر)
  Widget _buildContactCard({
    required IconData icon,
    required String title,
    required String subTitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
        decoration: BoxDecoration(
          color: const Color(0xffF4F9FF),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.blue.shade100, width: 1),
        ),
        child: Column(
          children: [
            Icon(icon, size: 32, color: kPrimaryColor),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: kPrimaryColor,
              ),
            ),
            const SizedBox(height: 4),
            FittedBox(
              // عشان لو الإيميل طويل ميضربش الشاشة
              fit: BoxFit.scaleDown,
              child: Text(
                subTitle,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget للأسئلة الشائعة
  Widget _buildFAQItem({required String question, required String answer}) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade400),
      ),
      child: ExpansionTile(
        iconColor: kPrimaryColor,
        collapsedIconColor: Colors.grey,
        title: Text(
          question,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
            color: Color(0xff0d1b33),
          ),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
            child: Text(
              answer,
              style: const TextStyle(color: Color.fromARGB(255, 118, 118, 118), height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}
