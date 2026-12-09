import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:notice101/core/network/mock_api_server.dart';

class MockApiAdapter implements HttpClientAdapter {
  MockApiAdapter(this._server);

  final MockApiServer _server;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final response = await _server.handle(
      method: options.method,
      path: options.path,
      queryParameters: options.queryParameters,
    );

    return ResponseBody.fromString(
      jsonEncode(response.body),
      response.statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
