import 'package:notice101/features/notices/domain/entities/notice.dart';
import 'package:notice101/features/notices/presentation/controllers/notice_controller.dart';
import 'package:notice101/features/notices/presentation/providers/notice_filter_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notice_provider.g.dart';

@Riverpod(keepAlive: true)
int unreadNoticeCount(Ref ref) =>
    ref.watch(noticesControllerProvider).value?.unreadCount ?? 0;

@Riverpod(keepAlive: true)
int totalNoticeCount(Ref ref) =>
    ref.watch(noticesControllerProvider).value?.notices.length ?? 0;

@Riverpod(keepAlive: true)
Map<NoticeCategory, int> categoryNoticeCounts(Ref ref) {
  final notices =
      ref.watch(noticesControllerProvider).value?.notices ?? const <Notice>[];

  return {
    for (final category in NoticeCategory.values)
      category: notices.where((notice) => notice.category == category).length,
  };
}

@Riverpod(keepAlive: true)
List<Notice> visibleNotices(Ref ref) {
  final state = ref.watch(noticesControllerProvider).value;
  if (state == null) return const <Notice>[];

  final filter = ref.watch(noticeFilterControllerProvider);
  final expandedId = ref.watch(expandedNoticeControllerProvider);

  return switch (filter) {
    NoticeFilter.all => state.notices,
    NoticeFilter.unread =>
      state.notices
          .where((notice) => notice.isUnread || notice.id == expandedId)
          .toList(growable: false),
    NoticeFilter.exams =>
      state.notices
          .where((notice) => notice.category == NoticeCategory.exams)
          .toList(growable: false),
    NoticeFilter.classes =>
      state.notices
          .where((notice) => notice.category == NoticeCategory.classes)
          .toList(growable: false),
    NoticeFilter.general =>
      state.notices
          .where((notice) => notice.category == NoticeCategory.general)
          .toList(growable: false),
  };
}

@Riverpod(keepAlive: true)
class ExpandedNoticeController extends _$ExpandedNoticeController {
  @override
  String? build() => null;

  void toggle(String noticeId) {
    state = state == noticeId ? null : noticeId;
  }

  void collapse() => state = null;
}
