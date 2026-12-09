import 'package:dio/dio.dart';
import 'package:notice101/core/constants/api_constants.dart';
import 'package:notice101/core/network/api_interceptors.dart';

abstract final class DioClient {
  static Dio create({required HttpClientAdapter adapter}) {
    final dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: ApiConstants.connectTimeout,
        receiveTimeout: ApiConstants.receiveTimeout,
        responseType: ResponseType.json,
        headers: const {'Accept': 'application/json'},
      ),
    );

    dio.httpClientAdapter = adapter;
    dio.interceptors.add(AppLoggingInterceptor());

    return dio;
  }
}
