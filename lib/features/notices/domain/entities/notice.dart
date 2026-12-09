import 'package:freezed_annotation/freezed_annotation.dart';

part 'notice.freezed.dart';

enum NoticeCategory {
  academic,
  exam,
  event,
  general,
  urgent;

  static NoticeCategory fromValue(String? value) => switch (value) {
    'academic' => NoticeCategory.academic,
    'exam' => NoticeCategory.exam,
    'event' => NoticeCategory.event,
    'urgent' => NoticeCategory.urgent,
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
    String? attachmentUrl,
  }) = _Notice;

  bool get isUnread => !isRead;

  String titleFor(String languageCode) =>
      languageCode == 'bn' && titleBn.isNotEmpty ? titleBn : titleEn;

  String bodyFor(String languageCode) =>
      languageCode == 'bn' && bodyBn.isNotEmpty ? bodyBn : bodyEn;

  String? get attachmentFileName {
    final url = attachmentUrl;
    if (url == null || url.isEmpty) return null;

    final segments = Uri.tryParse(url)?.pathSegments ?? const <String>[];
    if (segments.isEmpty) return url;
    return Uri.decodeComponent(segments.last);
  }
}
