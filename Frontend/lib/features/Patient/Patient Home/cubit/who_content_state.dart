part of 'who_content_cubit.dart';

@immutable
sealed class WhoContentState {}

final class WhoContentInitial extends WhoContentState {}

final class WhoContentLoading extends WhoContentState {}

final class WhoContentSuccess extends WhoContentState {
  final List<WhoContentModel> articles;
  final List<WhoContentModel> guidelines;
  WhoContentSuccess({required this.articles, required this.guidelines});
}

final class WhoContentFailure extends WhoContentState {
  final String errMessage;
  WhoContentFailure(this.errMessage);
}
