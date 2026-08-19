import 'package:flutter/material.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Data/models/WHO_content_model.dart';
import 'package:url_launcher/url_launcher.dart'; // 👈 إضافة المكتبة
import 'package:medi_cloud_app/Core/utils/textStyles.dart';
import 'dart:ui';

class ArticleDetailView extends StatelessWidget {
  final WhoContentModel article; // 👈 استلام الداتا هنا

  const ArticleDetailView({super.key, required this.article});

  // 1. ميثود فتح اللينك الخارجي
  Future<void> _launchUrl(BuildContext context) async {
    if (article.contentUrl == null || article.contentUrl!.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Link not available")));
      return;
    }

    final Uri url = Uri.parse(article.contentUrl!);

    // محاولة فتح الرابط في المتصفح الخارجي
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Could not open the link")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 360.0,
            floating: false,
            pinned: true,
            backgroundColor: const Color(
              0xffE1D7E2,
            ), // لون الـ AppBar لما ينكمش
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Color(0xff363853)),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  // الخلفية
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xffE1D7E2), Color(0xff9E9E9E)],
                      ),
                    ),
                    child: ClipRect(
                      child: ImageFiltered(
                        imageFilter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                        child: Image.network(
                          article.imageUrl!,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: double.infinity,
                          errorBuilder: (context, error, stackTrace) {
                            return const Icon(
                              Icons.article_outlined,
                              color: Colors.grey,
                              size: 64,
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 40,
                    left: 20,
                    right: 20,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: double.infinity,
                          height: 50,
                          alignment: Alignment.centerLeft,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            color: const Color(
                              0xAA28504B,
                            ), // خلفية شفافة للقراءة
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            article.title, // 👈 عنوان المقال الحقيقي
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          width: 200,
                          height: 60,
                          alignment: Alignment.centerLeft,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            color: const Color(
                              0xAA28504B,
                            ), // خلفية شفافة للقراءة
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            "${article.category} | Official WHO Resource", // 👈 التصنيف
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 24.0,
                vertical: 30,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    article.title, // 👈 العنوان الرئيسي في المحتوى
                    style: Styles.textStyle24Bold,
                  ),
                  const SizedBox(height: 20),

                  // المحتوى
                  _buildParagraph(
                    "This resource is provided by ${article.organization}. "
                    "It covers essential information regarding ${article.category}.",
                  ),

                  const SizedBox(height: 20),

                  // لو فيه محتوى تفصيلي أو وصف (Protocol Summary للـ Guidelines)
                  if (article.protocolSummary != null) ...[
                    const Text(
                      "Protocol Details:",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _buildParagraph(article.protocolSummary!),
                    const SizedBox(height: 20),
                  ],

                  // 👈 تم ربط الزرار هنا بالميثود
                  if (article.contentUrl != null)
                    Center(
                      child: ElevatedButton.icon(
                        onPressed: () => _launchUrl(context), // 👈 تشغيل اللينك
                        icon: const Icon(Icons.language),
                        label: const Text("Read Full Article on Website"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xff28504B),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                      ),
                    ),

                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildParagraph(String text) {
    return Text(
      text,
      style: const TextStyle(fontSize: 16, color: Colors.black, height: 1.6),
    );
  }
}
