import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notice_filter_provider.g.dart';

enum NoticeFilter {
  all,
  unread;

  String get labelKey => 'filters.$name';
  String get semanticsHintKey =>
      this == NoticeFilter.all ? 'filters.showAll' : 'filters.showUnread';
}

@Riverpod(keepAlive: true)
class NoticeFilterController extends _$NoticeFilterController {
  @override
  NoticeFilter build() => NoticeFilter.all;

  void select(NoticeFilter filter) {
    if (state == filter) return;
    state = filter;
  }
}
