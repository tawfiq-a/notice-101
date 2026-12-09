import 'package:dio/dio.dart';
import 'package:notice101/core/constants/api_constants.dart';
import 'package:notice101/core/errors/app_exception.dart';
import 'package:notice101/core/errors/error_mapper.dart';
import 'package:notice101/features/notices/data/models/notice_model.dart';

abstract interface class NoticeRemoteDataSource {
  Future<List<NoticeModel>> fetchNotices({bool unreadOnly = false});

  Future<void> markNoticeAsRead(String noticeId);

  Future<int> markAllAsRead();
}

class DioNoticeRemoteDataSource implements NoticeRemoteDataSource {
  DioNoticeRemoteDataSource(this._dio);

  final Dio _dio;

  @override
  Future<List<NoticeModel>> fetchNotices({bool unreadOnly = false}) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        ApiConstants.notices,
        queryParameters: unreadOnly
            ? <String, dynamic>{
                ApiConstants.filterQueryParameter: ApiConstants.unreadFilter,
              }
            : null,
      );

      final data = response.data;
      if (data == null) {
        throw const AppException.parsing(message: 'Empty notices response');
      }

      final rawNotices = data['notices'];
      if (rawNotices is! List<dynamic>) {
        throw const AppException.parsing(
          message: 'Response is missing the notices array',
        );
      }

      return rawNotices
          .map((item) {
            if (item is! Map<String, dynamic>) {
              throw const AppException.parsing(
                message: 'Unexpected notice payload',
              );
            }
            return NoticeModel.fromJson(item);
          })
          .toList(growable: false);
    } on AppException {
      rethrow;
    } on DioException catch (error) {
      throw ErrorMapper.mapDioException(error);
    } on Object catch (error, stackTrace) {
      throw ErrorMapper.mapParsingException(error, stackTrace);
    }
  }

  @override
  Future<void> markNoticeAsRead(String noticeId) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        ApiConstants.noticeRead(noticeId),
      );

      final data = response.data;
      if (data == null || data['is_read'] != true) {
        throw const AppException.parsing(
          message: 'Read confirmation was not returned',
        );
      }
    } on AppException {
      rethrow;
    } on DioException catch (error) {
      throw ErrorMapper.mapDioException(error);
    } on Object catch (error, stackTrace) {
      throw ErrorMapper.mapParsingException(error, stackTrace);
    }
  }

  @override
  Future<int> markAllAsRead() async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        ApiConstants.noticesReadAll,
      );

      final updated = response.data?['updated'];
      return updated is int ? updated : 0;
    } on AppException {
      rethrow;
    } on DioException catch (error) {
      throw ErrorMapper.mapDioException(error);
    } on Object catch (error, stackTrace) {
      throw ErrorMapper.mapParsingException(error, stackTrace);
    }
  }
}
