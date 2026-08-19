import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Home/Data/models/WHO_content_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'who_content_state.dart';

class WhoContentCubit extends Cubit<WhoContentState> {
  WhoContentCubit() : super(WhoContentInitial());

  final _supabase = Supabase.instance.client;

  Future<void> fetchOrgData(String orgName) async {
    if (isClosed) return;
    emit(WhoContentLoading());

    try {
      // 1. نداء الـ RPCs
      final List<dynamic> results = await Future.wait([
        _supabase.rpc(
          'get_health_articles',
          params: {'p_organization': orgName},
        ),
        _supabase.rpc(
          'get_clinical_guidelines',
          params: {'p_organization': orgName},
        ),
      ]);

      // 2. فك الـ "Wrapper" (الوصول لمفتاح articles و guidelines)
      // التعديل اللي سألت عليه مكانه هنا 👇
      final Map<String, dynamic> articlesRes =
          results[0] as Map<String, dynamic>;
      final Map<String, dynamic> guidelinesRes =
          results[1] as Map<String, dynamic>;

      final List<dynamic> articlesData = articlesRes['articles'] ?? [];
      final List<dynamic> guidelinesData = guidelinesRes['guidelines'] ?? [];

      // 3. طباعة الـ Log للتأكد من وجود image_url (دي اللي هتثبت حقك مع الباك إند)
      if (articlesData.isNotEmpty) {
        debugPrint(
          "📡 Raw Article Key Check: ${articlesData.first.keys.toList()}",
        );
        debugPrint("🖼️ Image URL Value: ${articlesData.first['image_url']}");
      }

      // 4. التحويل للموديل (Mapping)
      final articles =
          articlesData
              .map(
                (e) =>
                    WhoContentModel.fromArticleJson(e as Map<String, dynamic>),
              )
              .toList();

      final guidelines =
          guidelinesData
              .map(
                (e) => WhoContentModel.fromGuidelineJson(
                  e as Map<String, dynamic>,
                ),
              )
              .toList();

      emit(WhoContentSuccess(articles: articles, guidelines: guidelines));
    } catch (e) {
      debugPrint("🔥 [Cubit Error]: $e");
      if (!isClosed) {
        emit(WhoContentFailure("Failed to load content: ${e.toString()}"));
      }
    }
  }

  Future<void> fetchWhoData() async {
    await fetchOrgData('who');
  }
}
