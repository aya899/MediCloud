// 🚀 1. ضفنا الـ Import ده عشان يتعرف على Supabase
import 'package:supabase_flutter/supabase_flutter.dart';

class WhoContentModel {
  final String id;
  final String title;
  final String category;
  final String organization;
  final String? contentUrl;
  final String? protocolSummary;
  final String? imageUrl;

  WhoContentModel({
    required this.id,
    required this.title,
    required this.category,
    required this.organization,
    this.contentUrl,
    this.protocolSummary,
    this.imageUrl,
  });

  // الفاكتوري الخاص بالمقالات (Articles)
  factory WhoContentModel.fromArticleJson(Map<String, dynamic> json) {
    String? rawPath = json['image_url'];
    String? finalImageUrl;
    print("📸 RAW IMAGE URL FROM DB: $rawPath");

    if (rawPath != null && rawPath.isNotEmpty) {
      // لو الباك إيند بيرجع لينك كامل جاهز، خده زي ما هو
      if (rawPath.startsWith('http')) {
        finalImageUrl = rawPath.replaceAll(' ', '%20');
      } else {
        // 🚀 2. استخدمنا rawPath! عشان نأكد للدارت إنه مش null
        finalImageUrl = Supabase.instance.client.storage
            .from('assets') // اسم الباكيت بتاعك
            .getPublicUrl(rawPath);
      }
    }

    return WhoContentModel(
      id: json['article_id']?.toString() ?? '',
      title: json['title'] ?? '',
      category: json['category'] ?? 'General',
      organization: json['organization']?.toString() ?? 'Health Org',
      contentUrl: json['content_url'],
      imageUrl: finalImageUrl,
    );
  }

  // الفاكتوري الخاص بالإرشادات (Guidelines)
  factory WhoContentModel.fromGuidelineJson(Map<String, dynamic> json) {
    return WhoContentModel(
      id: json['id']?.toString() ?? '',
      title: json['title'] ?? json['condition_name'] ?? '',
      category: json['category'] ?? 'Clinical',
      organization: json['organization']?.toString() ?? 'Health Org',
      protocolSummary: json['protocol_summary'],
      contentUrl: json['content_url'],
      imageUrl: null, // الإرشادات الطبية غالباً تعتمد على النصوص والبروتوكولات
    );
  }
}
