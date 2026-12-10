import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notice_filter_provider.g.dart';

enum NoticeFilter {
  all,
  unread,
  exams,
  classes,
  general;

  String get labelKey => switch (this) {
    NoticeFilter.all || NoticeFilter.unread => 'filters.$name',
    _ => 'categories.$name',
  };

  String get semanticsHintKey => switch (this) {
    NoticeFilter.all => 'filters.showAll',
    NoticeFilter.unread => 'filters.showUnread',
    _ => labelKey,
  };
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
