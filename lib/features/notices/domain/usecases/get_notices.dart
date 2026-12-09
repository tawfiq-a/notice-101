import 'package:notice101/core/errors/app_failure.dart';
import 'package:notice101/core/utils/result.dart';
import 'package:notice101/features/notices/domain/entities/notice.dart';
import 'package:notice101/features/notices/domain/repositories/notice_repository.dart';

class GetNotices {
  const GetNotices(this._repository);

  final NoticeRepository _repository;

  Future<Result<List<Notice>>> call({bool unreadOnly = false}) async {
    try {
      final notices = await _repository.getNotices(unreadOnly: unreadOnly);
      return Success(notices);
    } on AppFailure catch (failure) {
      return Failure(failure);
    } on Object catch (error, stackTrace) {
      return Failure(
        AppFailure.unexpected(debugMessage: '$error\n$stackTrace'),
      );
    }
  }
}
