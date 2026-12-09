import 'package:notice101/features/notices/domain/entities/notice.dart';

abstract interface class NoticeRepository {
  Future<List<Notice>> getNotices({bool unreadOnly = false});

  Future<void> markAsRead(String noticeId);

  Future<int> markAllAsRead();
}
