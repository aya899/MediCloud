import 'package:flutter/material.dart';

class ArticleListItem extends StatelessWidget {
  final String title;
  final String subTitle;
  final String? imageUrl;

  const ArticleListItem({
    super.key,
    required this.title,
    required this.subTitle,
    this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // 🚀 1. المربع الخاص بالصورة أو الأيقونة البديلة
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: const Color(
              0xffF4F4F4,
            ), // نفس اللون الرمادي الفاتح اللي في تصميمك
            borderRadius: BorderRadius.circular(12),
          ),
          clipBehavior: Clip.antiAlias, // عشان الصورة تاخد نفس انحناء الحواف
          child:
              (imageUrl != null && imageUrl!.isNotEmpty)
                  ? Image.network(
                    imageUrl!,
                    fit: BoxFit.cover,
                    // 🚀 2. لو اللينك بايظ أو الصورة مش راضية تحمل، هيرجع للأيقونة الرمادية
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(
                        Icons.article_outlined,
                        color: Colors.grey,
                        size: 32,
                      );
                    },
                  )
                  // لو مفيش لينك أصلاً، هيعرض الأيقونة
                  : const Icon(
                    Icons.article_outlined,
                    color: Colors.grey,
                    size: 32,
                  ),
        ),

        const SizedBox(width: 16),

        // 3. النصوص (العنوان والتصنيف)
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xff1A4B61), // لون النص الغامق
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 6),
              Text(
                subTitle,
                style: const TextStyle(fontSize: 14, color: Colors.grey),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
