import 'package:notice101/core/errors/error_mapper.dart';
import 'package:notice101/core/utils/logger.dart';
import 'package:notice101/features/notices/data/datasources/notice_local_datasource.dart';
import 'package:notice101/features/notices/data/datasources/notice_remote_datasource.dart';
import 'package:notice101/features/notices/domain/entities/notice.dart';
import 'package:notice101/features/notices/domain/repositories/notice_repository.dart';

class NoticeRepositoryImpl implements NoticeRepository {
  NoticeRepositoryImpl({
    required NoticeRemoteDataSource remoteDataSource,
    required NoticeLocalDataSource localDataSource,
  }) : _remote = remoteDataSource,
       _local = localDataSource;

  static const AppLogger _logger = AppLogger('NoticeRepository');

  final NoticeRemoteDataSource _remote;
  final NoticeLocalDataSource _local;

  @override
  Future<List<Notice>> getNotices({bool unreadOnly = false}) async {
    try {
      final models = await _remote.fetchNotices(unreadOnly: unreadOnly);
      final localStates = _local.readStates();

      final merged = models
          .map((model) {
            final notice = model.toEntity();
            final localRead = localStates[notice.id];
            return localRead == null
                ? notice
                : notice.copyWith(isRead: localRead);
          })
          .toList(growable: false);

      await _persistSnapshot(merged);

      if (!unreadOnly) return merged;
      return merged.where((notice) => notice.isUnread).toList(growable: false);
    } on Object catch (error, stackTrace) {
      throw ErrorMapper.mapToFailure(error, stackTrace);
    }
  }

  @override
  Future<void> markAsRead(String noticeId) async {
    try {
      await _remote.markNoticeAsRead(noticeId);
    } on Object catch (error, stackTrace) {
      throw ErrorMapper.mapToFailure(error, stackTrace);
    }

    await _persistLocally(
      () => _local.persistReadState(noticeId, isRead: true),
      operation: 'persist read state for $noticeId',
    );
  }

  @override
  Future<int> markAllAsRead() async {
    final int updated;
    try {
      updated = await _remote.markAllAsRead();
    } on Object catch (error, stackTrace) {
      throw ErrorMapper.mapToFailure(error, stackTrace);
    }

    await _persistLocally(
      _local.markAllRead,
      operation: 'persist all read states',
    );

    return updated;
  }

  Future<void> _persistSnapshot(List<Notice> notices) {
    if (notices.isEmpty) return Future<void>.value();

    return _persistLocally(
      () => _local.persistSnapshot({
        for (final notice in notices) notice.id: notice.isRead,
      }),
      operation: 'persist read-state snapshot',
    );
  }

  Future<void> _persistLocally(
    Future<void> Function() write, {
    required String operation,
  }) async {
    try {
      await write();
    } on Object catch (error) {
      _logger.warning('Could not $operation: $error');
    }
  }
}
