enum AppErrorType {
  network,
  timeout,
  server,
  notFound,
  parsing,
  storage,
  unknown,
}

class AppFailure implements Exception {
  const AppFailure(this.type, {this.statusCode, this.debugMessage});

  const AppFailure.network({String? debugMessage})
    : this(AppErrorType.network, debugMessage: debugMessage);

  const AppFailure.timeout({String? debugMessage})
    : this(AppErrorType.timeout, debugMessage: debugMessage);

  const AppFailure.server({int? statusCode, String? debugMessage})
    : this(
        AppErrorType.server,
        statusCode: statusCode,
        debugMessage: debugMessage,
      );

  const AppFailure.parsing({String? debugMessage})
    : this(AppErrorType.parsing, debugMessage: debugMessage);

  const AppFailure.storage({String? debugMessage})
    : this(AppErrorType.storage, debugMessage: debugMessage);

  const AppFailure.unexpected({String? debugMessage})
    : this(AppErrorType.unknown, debugMessage: debugMessage);

  final AppErrorType type;
  final int? statusCode;

  final String? debugMessage;

  bool get isRetryable => type != AppErrorType.parsing;

  String get messageKey => switch (type) {
    AppErrorType.network => 'errors.network',
    AppErrorType.timeout => 'errors.timeout',
    AppErrorType.server => 'errors.server',
    AppErrorType.notFound => 'errors.notFound',
    AppErrorType.parsing => 'errors.parsing',
    AppErrorType.storage => 'errors.storage',
    AppErrorType.unknown => 'errors.unknown',
  };

  @override
  String toString() {
    final status = statusCode == null ? '' : ', status: $statusCode';
    final debug = debugMessage == null ? '' : ', $debugMessage';
    return 'AppFailure(type: $type$status$debug)';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppFailure &&
          other.type == type &&
          other.statusCode == statusCode &&
          other.debugMessage == debugMessage;

  @override
  int get hashCode => Object.hash(type, statusCode, debugMessage);
}
