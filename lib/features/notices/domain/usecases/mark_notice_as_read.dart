import 'package:notice101/core/errors/app_failure.dart';
import 'package:notice101/core/utils/result.dart';
import 'package:notice101/features/notices/domain/repositories/notice_repository.dart';

class MarkNoticeAsRead {
  const MarkNoticeAsRead(this._repository);

  final NoticeRepository _repository;

  Future<Result<void>> call(String noticeId) async {
    try {
      await _repository.markAsRead(noticeId);
      return const Success<void>(null);
    } on AppFailure catch (failure) {
      return Failure(failure);
    } on Object catch (error, stackTrace) {
      return Failure(
        AppFailure.unexpected(debugMessage: '$error\n$stackTrace'),
      );
    }
  }
}
