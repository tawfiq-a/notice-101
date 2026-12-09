import 'dart:async';

import 'package:notice101/app/app_dependencies.dart';
import 'package:notice101/core/constants/app_constants.dart';
import 'package:notice101/core/constants/storage_keys.dart';
import 'package:notice101/core/network/debug_failure_flags.dart';
import 'package:notice101/core/network/dio_client.dart';
import 'package:notice101/core/network/mock_api_adapter.dart';
import 'package:notice101/core/network/mock_api_server.dart';
import 'package:notice101/core/storage/local_storage_service.dart';
import 'package:notice101/features/notices/data/datasources/notice_local_datasource.dart';
import 'package:notice101/features/notices/data/datasources/notice_remote_datasource.dart';
import 'package:notice101/features/notices/data/mock/mock_notice_data.dart';
import 'package:notice101/features/notices/data/repositories/notice_repository_impl.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppBootstrap {
  const AppBootstrap({required this.storage, required this.dependencies});

  final LocalStorageService storage;
  final AppDependencies dependencies;
}

class AppInitializer {
  const AppInitializer();

  Future<AppBootstrap> initialize() async {
    final storage = await LocalStorageService.create();
    final seedNotices = await MockNoticeData.load();
    final preferences = await SharedPreferences.getInstance();
    final debugFailureFlags = DebugFailureFlags(
      initialFailNextGet:
          preferences.getBool(StorageKeys.debugFailNextGet) ?? false,
      initialFailNextSave:
          preferences.getBool(StorageKeys.debugFailNextSave) ?? false,
      initialReturnEmptyNotices:
          preferences.getBool(StorageKeys.debugReturnEmptyNotices) ?? false,
    );
    debugFailureFlags.addListener(() {
      unawaited(
        preferences.setBool(
          StorageKeys.debugFailNextGet,
          debugFailureFlags.failNextGet,
        ),
      );
      unawaited(
        preferences.setBool(
          StorageKeys.debugFailNextSave,
          debugFailureFlags.failNextSave,
        ),
      );
      unawaited(
        preferences.setBool(
          StorageKeys.debugReturnEmptyNotices,
          debugFailureFlags.returnEmptyNotices,
        ),
      );
    });

    final mockServer = MockApiServer(
      seedNotices: seedNotices,
      failureFlags: debugFailureFlags,
      config: const MockApiConfig(
        getDelay: Duration(milliseconds: AppConstants.mockGetDelayMs),
        saveDelay: Duration(milliseconds: AppConstants.mockSaveDelayMs),
      ),
    );

    final dio = DioClient.create(adapter: MockApiAdapter(mockServer));

    final repository = NoticeRepositoryImpl(
      remoteDataSource: DioNoticeRemoteDataSource(dio),
      localDataSource: SharedPreferencesNoticeLocalDataSource(storage),
    );

    return AppBootstrap(
      storage: storage,
      dependencies: AppDependencies(
        debugFailureFlags: debugFailureFlags,
        noticeRepository: repository,
      ),
    );
  }
}
