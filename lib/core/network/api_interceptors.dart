import 'package:dio/dio.dart';
import 'package:notice101/core/utils/logger.dart';

class AppLoggingInterceptor extends Interceptor {
  AppLoggingInterceptor([this._logger = appLogger]);

  final AppLogger _logger;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    _logger.debug('→ ${options.method} ${options.uri}');
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    _logger.debug(
      '← ${response.statusCode} ${response.requestOptions.method} '
      '${response.requestOptions.uri}',
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    _logger.warning(
      '✕ ${err.type.name} ${err.requestOptions.method} '
      '${err.requestOptions.uri}',
    );
    handler.next(err);
  }
}
