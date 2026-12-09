import 'package:notice101/core/utils/result.dart';
import 'package:notice101/features/notices/domain/entities/notice.dart';
import 'package:notice101/features/notices/domain/repositories/notice_repository.dart';
import 'package:notice101/features/notices/domain/usecases/get_notices.dart';
import 'package:notice101/features/notices/domain/usecases/mark_all_notices_as_read.dart';
import 'package:notice101/features/notices/domain/usecases/mark_notice_as_read.dart';

Notice buildNotice({
  required String id,
  bool isRead = false,
  NoticeCategory category = NoticeCategory.academic,
  String? titleEn,
  String? attachmentUrl,
  DateTime? publishedAt,
}) {
  return Notice(
    id: id,
    category: category,
    titleEn: titleEn ?? 'Notice $id',
    titleBn: 'নোটিশ $id',
    bodyEn: 'Body of $id',
    bodyBn: 'বিস্তারিত $id',
    publishedAt: publishedAt ?? DateTime(2026, 12, 8, 9, 15),
    isRead: isRead,
    attachmentUrl: attachmentUrl,
  );
}

class FakeGetNotices implements GetNotices {
  FakeGetNotices(this.handler);

  final Future<Result<List<Notice>>> Function() handler;
  int callCount = 0;

  @override
  Future<Result<List<Notice>>> call({bool unreadOnly = false}) {
    callCount++;
    return handler();
  }
}

class FakeMarkNoticeAsRead implements MarkNoticeAsRead {
  FakeMarkNoticeAsRead(this.handler);

  final Future<Result<void>> Function(String noticeId) handler;
  int callCount = 0;
  final List<String> markedIds = <String>[];

  @override
  Future<Result<void>> call(String noticeId) {
    callCount++;
    markedIds.add(noticeId);
    return handler(noticeId);
  }
}

class FakeMarkAllNoticesAsRead implements MarkAllNoticesAsRead {
  FakeMarkAllNoticesAsRead(this.handler);

  final Future<Result<int>> Function() handler;
  int callCount = 0;

  @override
  Future<Result<int>> call() {
    callCount++;
    return handler();
  }
}

class FakeNoticeRepository implements NoticeRepository {
  @override
  Future<List<Notice>> getNotices({bool unreadOnly = false}) async =>
      const <Notice>[];

  @override
  Future<void> markAsRead(String noticeId) async {}

  @override
  Future<int> markAllAsRead() async => 0;
}
