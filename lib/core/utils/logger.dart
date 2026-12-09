import 'package:flutter/foundation.dart';

class AppLogger {
  const AppLogger([this.tag = 'Notice101']);

  final String tag;

  void debug(String message) {
    if (kDebugMode) {
      debugPrint('[$tag] $message');
    }
  }

  void warning(String message) {
    if (kDebugMode) {
      debugPrint('[$tag] WARN $message');
    }
  }

  void error(String message, [Object? error, StackTrace? stackTrace]) {
    if (kDebugMode) {
      debugPrint('[$tag] ERROR $message${error == null ? '' : ': $error'}');
      if (stackTrace != null) {
        debugPrint(stackTrace.toString());
      }
    }
  }
}

const AppLogger appLogger = AppLogger();
