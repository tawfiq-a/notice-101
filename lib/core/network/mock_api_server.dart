import 'package:notice101/core/constants/api_constants.dart';
import 'package:notice101/core/network/debug_failure_flags.dart';

class MockApiConfig {
  const MockApiConfig({
    this.getDelay = const Duration(seconds: 5),
    this.saveDelay = const Duration(milliseconds: 900),
  });

  final Duration getDelay;
  final Duration saveDelay;
}

class MockApiResponse {
  const MockApiResponse({required this.statusCode, required this.body});

  final int statusCode;
  final Map<String, dynamic> body;
}

class MockApiServer {
  MockApiServer({
    required List<Map<String, dynamic>> seedNotices,
    this.config = const MockApiConfig(),
    DebugFailureFlags? failureFlags,
  }) : _failureFlags = failureFlags ?? DebugFailureFlags(),
       _notices = seedNotices
           .map(Map<String, dynamic>.from)
           .toList(growable: false);

  static final RegExp _readRoute = RegExp(r'^/notices/([^/]+)/read$');

  final MockApiConfig config;
  final DebugFailureFlags _failureFlags;
  final List<Map<String, dynamic>> _notices;

  Future<MockApiResponse> handle({
    required String method,
    required String path,
    Map<String, dynamic>? queryParameters,
  }) async {
    final route = path.startsWith('/') ? path : '/$path';

    if (method == 'GET' && route == ApiConstants.notices) {
      return _getNotices(queryParameters);
    }

    if (method == 'POST' && route == ApiConstants.noticesReadAll) {
      return _markAllAsRead();
    }

    final readMatch = _readRoute.firstMatch(route);
    if (method == 'POST' && readMatch != null) {
      return _markAsRead(Uri.decodeComponent(readMatch.group(1)!));
    }

    await _wait(config.saveDelay);
    return _errorResponse(404, 'Not found');
  }

  Future<MockApiResponse> _getNotices(
    Map<String, dynamic>? queryParameters,
  ) async {
    await _wait(config.getDelay);

    if (_failureFlags.consumeGetFailure()) {
      return _errorResponse(500, 'Simulated GET failure');
    }

    if (_failureFlags.returnEmptyNotices) {
      return _okResponse({
        'server_time': DateTime.now().toUtc().toIso8601String(),
        'notices': const <Map<String, dynamic>>[],
      });
    }

    final unreadOnly =
        queryParameters?[ApiConstants.filterQueryParameter] ==
        ApiConstants.unreadFilter;

    final notices = _notices
        .where((notice) => !unreadOnly || notice['is_read'] != true)
        .map(Map<String, dynamic>.from)
        .toList(growable: false);

    return _okResponse({
      'server_time': DateTime.now().toUtc().toIso8601String(),
      'notices': notices,
    });
  }

  Future<MockApiResponse> _markAsRead(String noticeId) async {
    await _wait(config.saveDelay);

    if (_failureFlags.consumeSaveFailure()) {
      return _errorResponse(500, 'Simulated SAVE failure');
    }

    final index = _notices.indexWhere((notice) => notice['id'] == noticeId);
    if (index == -1) {
      return _errorResponse(404, 'Notice not found');
    }

    _notices[index] = {..._notices[index], 'is_read': true};
    return _okResponse({'id': noticeId, 'is_read': true});
  }

  Future<MockApiResponse> _markAllAsRead() async {
    await _wait(config.saveDelay);

    if (_failureFlags.consumeSaveFailure()) {
      return _errorResponse(500, 'Simulated SAVE failure');
    }

    var updated = 0;
    for (var index = 0; index < _notices.length; index++) {
      if (_notices[index]['is_read'] != true) {
        _notices[index] = {..._notices[index], 'is_read': true};
        updated++;
      }
    }

    return _okResponse({'updated': updated});
  }

  Future<void> _wait(Duration delay) => Future<void>.delayed(delay);

  MockApiResponse _okResponse(Map<String, dynamic> body) =>
      MockApiResponse(statusCode: 200, body: body);

  MockApiResponse _errorResponse(int statusCode, String message) =>
      MockApiResponse(
        statusCode: statusCode,
        body: {'error': message, 'status': statusCode},
      );
}
