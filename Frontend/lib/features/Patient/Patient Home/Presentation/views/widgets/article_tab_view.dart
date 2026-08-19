import 'package:flutter/material.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Data/models/WHO_content_model.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Presentation/views/widgets/article_details_view.dart';
import 'article_list_item.dart';

class ArticlesTabView extends StatelessWidget {
  final List<WhoContentModel> articles;
  const ArticlesTabView({super.key, required this.articles});

  @override
  Widget build(BuildContext context) {
    if (articles.isEmpty) return const Center(child: Text("No Articles Found"));

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: articles.length,
      itemBuilder: (context, index) {
        final article = articles[index];
        return Column(
          children: [
            GestureDetector(
              onTap: () {
                // 👈 بنفتح الصفحة مباشرة ونباصي الموديل في الـ Constructor
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ArticleDetailView(article: article),
                  ),
                );
              },
              child: ArticleListItem(
                title: article.title,
                subTitle: article.category,
                imageUrl: article.imageUrl,
              ),
            ),
            const Divider(height: 30),
          ],
        );
      },
    );
  }
}
