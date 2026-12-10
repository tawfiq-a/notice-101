import 'package:freezed_annotation/freezed_annotation.dart';

part 'notice.freezed.dart';

enum NoticeCategory {
  classes,
  exams,
  general;

  static NoticeCategory fromValue(String? value) => switch (value) {
    'classes' || 'class' => NoticeCategory.classes,
    'exams' || 'exam' => NoticeCategory.exams,
    _ => NoticeCategory.general,
  };

  String get translationKey => 'categories.$name';
}

@freezed
abstract class Notice with _$Notice {
  const Notice._();

  const factory Notice({
    required String id,
    required NoticeCategory category,
    required String titleEn,
    required String titleBn,
    required String bodyEn,
    required String bodyBn,
    required DateTime publishedAt,
    @Default(false) bool isRead,
  }) = _Notice;

  bool get isUnread => !isRead;

  String titleFor(String languageCode) =>
      languageCode == 'bn' && titleBn.isNotEmpty ? titleBn : titleEn;

  String bodyFor(String languageCode) =>
      languageCode == 'bn' && bodyBn.isNotEmpty ? bodyBn : bodyEn;
}
