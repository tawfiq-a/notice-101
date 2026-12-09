import 'package:notice101/core/errors/app_failure.dart';
import 'package:notice101/core/utils/result.dart';
import 'package:notice101/features/notices/domain/repositories/notice_repository.dart';

class MarkAllNoticesAsRead {
  const MarkAllNoticesAsRead(this._repository);

  final NoticeRepository _repository;

  Future<Result<int>> call() async {
    try {
      final updated = await _repository.markAllAsRead();
      return Success(updated);
    } on AppFailure catch (failure) {
      return Failure(failure);
    } on Object catch (error, stackTrace) {
      return Failure(
        AppFailure.unexpected(debugMessage: '$error\n$stackTrace'),
      );
    }
  }
}
