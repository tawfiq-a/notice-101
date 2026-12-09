import 'package:dio/dio.dart';
import 'package:notice101/core/errors/app_exception.dart';
import 'package:notice101/core/errors/app_failure.dart';
import 'package:notice101/core/utils/logger.dart';

abstract final class ErrorMapper {
  static AppException mapDioException(DioException error) {
    final statusCode = error.response?.statusCode;

    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.transformTimeout => AppException.timeout(
        message: error.message,
        cause: error.error,
        stackTrace: error.stackTrace,
      ),
      DioExceptionType.connectionError => AppException.network(
        message: error.message,
        cause: error.error,
        stackTrace: error.stackTrace,
      ),
      DioExceptionType.badResponse => AppException(
        statusCode == 404 ? AppErrorType.notFound : AppErrorType.server,
        statusCode: statusCode,
        message: error.message,
        cause: error.error,
        stackTrace: error.stackTrace,
      ),
      DioExceptionType.cancel => AppException.network(
        message: 'Request cancelled',
        cause: error.error,
        stackTrace: error.stackTrace,
      ),
      DioExceptionType.badCertificate => AppException.network(
        message: 'Untrusted certificate',
        cause: error.error,
        stackTrace: error.stackTrace,
      ),
      DioExceptionType.unknown => AppException.network(
        message: error.message,
        cause: error.error,
        stackTrace: error.stackTrace,
      ),
    };
  }

  static AppException mapParsingException(Object error, StackTrace stackTrace) {
    appLogger.error('Failed to parse response', error, stackTrace);
    return AppException.parsing(
      message: error.toString(),
      cause: error,
      stackTrace: stackTrace,
    );
  }

  static AppFailure mapToFailure(Object error, [StackTrace? stackTrace]) {
    if (error is AppFailure) {
      return error;
    }

    if (error is AppException) {
      appLogger.error(error.message ?? 'AppException', error, error.stackTrace);
      return AppFailure(
        error.type,
        statusCode: error.statusCode,
        debugMessage: error.message,
      );
    }

    if (error is DioException) {
      return mapToFailure(mapDioException(error), error.stackTrace);
    }

    if (error is FormatException || error is TypeError) {
      appLogger.error('Unexpected data shape', error, stackTrace);
      return AppFailure.parsing(debugMessage: error.toString());
    }

    appLogger.error('Unhandled error', error, stackTrace);
    return AppFailure.unexpected(debugMessage: error.toString());
  }
}
