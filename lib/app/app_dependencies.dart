import 'package:notice101/core/network/debug_failure_flags.dart';
import 'package:notice101/features/notices/domain/repositories/notice_repository.dart';

class AppDependencies {
  const AppDependencies({
    required this.debugFailureFlags,
    required this.noticeRepository,
  });

  final DebugFailureFlags debugFailureFlags;
  final NoticeRepository noticeRepository;
}
