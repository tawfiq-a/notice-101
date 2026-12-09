import 'package:notice101/app/app_dependencies.dart';
import 'package:notice101/features/notices/domain/usecases/get_notices.dart';
import 'package:notice101/features/notices/domain/usecases/mark_all_notices_as_read.dart';
import 'package:notice101/features/notices/domain/usecases/mark_notice_as_read.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_providers.g.dart';

@Riverpod(keepAlive: true)
AppDependencies appDependencies(Ref ref) {
  throw StateError('appDependenciesProvider must be overridden at startup.');
}

@Riverpod(keepAlive: true)
GetNotices getNotices(Ref ref) =>
    GetNotices(ref.watch(appDependenciesProvider).noticeRepository);

@Riverpod(keepAlive: true)
MarkNoticeAsRead markNoticeAsRead(Ref ref) =>
    MarkNoticeAsRead(ref.watch(appDependenciesProvider).noticeRepository);

@Riverpod(keepAlive: true)
MarkAllNoticesAsRead markAllNoticesAsRead(Ref ref) =>
    MarkAllNoticesAsRead(ref.watch(appDependenciesProvider).noticeRepository);
