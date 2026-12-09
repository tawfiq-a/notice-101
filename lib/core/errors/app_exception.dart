import 'package:notice101/core/errors/app_failure.dart';

class AppException implements Exception {
  const AppException(
    this.type, {
    this.statusCode,
    this.message,
    this.cause,
    this.stackTrace,
  });

  const AppException.network({
    String? message,
    Object? cause,
    StackTrace? stackTrace,
  }) : this(
         AppErrorType.network,
         message: message,
         cause: cause,
         stackTrace: stackTrace,
       );

  const AppException.timeout({
    String? message,
    Object? cause,
    StackTrace? stackTrace,
  }) : this(
         AppErrorType.timeout,
         message: message,
         cause: cause,
         stackTrace: stackTrace,
       );

  const AppException.storage({
    String? message,
    Object? cause,
    StackTrace? stackTrace,
  }) : this(
         AppErrorType.storage,
         message: message,
         cause: cause,
         stackTrace: stackTrace,
       );

  const AppException.parsing({
    String? message,
    Object? cause,
    StackTrace? stackTrace,
  }) : this(
         AppErrorType.parsing,
         message: message,
         cause: cause,
         stackTrace: stackTrace,
       );

  final AppErrorType type;
  final int? statusCode;
  final String? message;
  final Object? cause;
  final StackTrace? stackTrace;

  @override
  String toString() {
    final status = statusCode == null ? '' : ', status: $statusCode';
    final details = message == null ? '' : ', $message';
    return 'AppException(type: $type$status$details)';
  }
}
