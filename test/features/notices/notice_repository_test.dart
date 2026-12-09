import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:notice101/core/errors/app_exception.dart';
import 'package:notice101/core/errors/app_failure.dart';
import 'package:notice101/features/notices/data/datasources/notice_local_datasource.dart';
import 'package:notice101/features/notices/data/datasources/notice_remote_datasource.dart';
import 'package:notice101/features/notices/data/models/notice_model.dart';
import 'package:notice101/features/notices/data/repositories/notice_repository_impl.dart';
import 'package:notice101/features/notices/domain/entities/notice.dart';

class _MockNoticeRemoteDataSource extends Mock
    implements NoticeRemoteDataSource {}

class _MockNoticeLocalDataSource extends Mock
    implements NoticeLocalDataSource {}

void main() {
  late _MockNoticeRemoteDataSource remote;
  late _MockNoticeLocalDataSource local;
  late NoticeRepositoryImpl repository;

  NoticeModel model(String id, {bool isRead = false}) => NoticeModel(
    id: id,
    category: 'academic',
    titleEn: 'Title $id',
    titleBn: 'শিরোনাম $id',
    bodyEn: 'Body $id',
    bodyBn: 'বিস্তারিত $id',
    publishedAt: DateTime.utc(2026, 12, 8, 9, 15),
    isRead: isRead,
  );

  setUpAll(() {
    registerFallbackValue(<String, bool>{});
  });

  setUp(() {
    remote = _MockNoticeRemoteDataSource();
    local = _MockNoticeLocalDataSource();
    repository = NoticeRepositoryImpl(
      remoteDataSource: remote,
      localDataSource: local,
    );

    when(() => local.readStates()).thenReturn(<String, bool>{});
    when(() => local.persistSnapshot(any())).thenAnswer((_) async {});
    when(
      () => local.persistReadState(any(), isRead: any(named: 'isRead')),
    ).thenAnswer((_) async {});
    when(local.markAllRead).thenAnswer((_) async {});
  });

  group('getNotices', () {
    test('fetches all notices', () async {
      when(
        () => remote.fetchNotices(unreadOnly: any(named: 'unreadOnly')),
      ).thenAnswer((_) async => [model('1'), model('2', isRead: true)]);

      final notices = await repository.getNotices();

      expect(notices, hasLength(2));
      expect(notices.first.id, '1');
      expect(notices.last.isRead, isTrue);
      verify(() => remote.fetchNotices(unreadOnly: false)).called(1);
    });

    test('merges locally persisted read flags over server data', () async {
      when(
        () => remote.fetchNotices(unreadOnly: any(named: 'unreadOnly')),
      ).thenAnswer((_) async => [model('1'), model('2'), model('3')]);
      when(
        () => local.readStates(),
      ).thenReturn({'1': true, '3': true, '2': false});

      final notices = await repository.getNotices();

      expect(
        notices.where((notice) => notice.isRead).map((notice) => notice.id),
        ['1', '3'],
      );
      verify(
        () => local.persistSnapshot({'1': true, '2': false, '3': true}),
      ).called(1);
    });

    test('fetches unread notices only, after merging local flags', () async {
      when(
        () => remote.fetchNotices(unreadOnly: any(named: 'unreadOnly')),
      ).thenAnswer((_) async => [model('1'), model('2'), model('3')]);
      when(() => local.readStates()).thenReturn({'2': true});

      final notices = await repository.getNotices(unreadOnly: true);

      expect(notices.map((notice) => notice.id), ['1', '3']);
      verify(() => remote.fetchNotices(unreadOnly: true)).called(1);
    });

    test('does not wipe persisted read states on an empty response', () async {
      when(
        () => remote.fetchNotices(unreadOnly: any(named: 'unreadOnly')),
      ).thenAnswer((_) async => <NoticeModel>[]);

      final notices = await repository.getNotices();

      expect(notices, isEmpty);
      verifyNever(() => local.persistSnapshot(any()));
    });

    test('throws a typed failure when the GET request fails', () async {
      when(
        () => remote.fetchNotices(unreadOnly: any(named: 'unreadOnly')),
      ).thenThrow(const AppException.network(message: 'offline'));

      await expectLater(
        repository.getNotices(),
        throwsA(
          isA<AppFailure>().having(
            (failure) => failure.type,
            'type',
            AppErrorType.network,
          ),
        ),
      );
      verifyNever(() => local.persistSnapshot(any()));
    });

    test('keeps notice data when the local snapshot write fails', () async {
      when(
        () => remote.fetchNotices(unreadOnly: any(named: 'unreadOnly')),
      ).thenAnswer((_) async => [model('1')]);
      when(
        () => local.persistSnapshot(any()),
      ).thenThrow(const AppException.storage(message: 'disk full'));

      final notices = await repository.getNotices();

      expect(notices, hasLength(1));
    });
  });

  group('markAsRead', () {
    test('saves on the server and persists the read flag', () async {
      when(() => remote.markNoticeAsRead(any())).thenAnswer((_) async {});

      await repository.markAsRead('1');

      verify(() => remote.markNoticeAsRead('1')).called(1);
      verify(() => local.persistReadState('1', isRead: true)).called(1);
    });

    test('does not persist locally when the SAVE request fails', () async {
      when(
        () => remote.markNoticeAsRead(any()),
      ).thenThrow(const AppException(AppErrorType.server, statusCode: 500));

      await expectLater(
        repository.markAsRead('1'),
        throwsA(
          isA<AppFailure>().having(
            (failure) => failure.statusCode,
            'statusCode',
            500,
          ),
        ),
      );
      verifyNever(
        () => local.persistReadState(any(), isRead: any(named: 'isRead')),
      );
    });

    test('keeps the server result when local persistence fails', () async {
      when(() => remote.markNoticeAsRead(any())).thenAnswer((_) async {});
      when(
        () => local.persistReadState(any(), isRead: any(named: 'isRead')),
      ).thenThrow(const AppException.storage(message: 'disk full'));

      await expectLater(repository.markAsRead('1'), completes);
    });
  });

  group('markAllAsRead', () {
    test('marks every notice as read and persists the change', () async {
      when(() => remote.markAllAsRead()).thenAnswer((_) async => 4);

      final updated = await repository.markAllAsRead();

      expect(updated, 4);
      verify(() => local.markAllRead()).called(1);
    });

    test('does not persist locally when mark-all fails', () async {
      when(
        () => remote.markAllAsRead(),
      ).thenThrow(const AppException(AppErrorType.server, statusCode: 500));

      await expectLater(repository.markAllAsRead(), throwsA(isA<AppFailure>()));
      verifyNever(local.markAllRead);
    });
  });

  group('NoticeModel', () {
    test('maps JSON fields and unknown categories', () {
      final parsed = NoticeModel.fromJson({
        'id': 'n1',
        'category': 'brand-new-category',
        'title_en': 'Title',
        'title_bn': 'শিরোনাম',
        'body_en': 'Body',
        'body_bn': 'বিস্তারিত',
        'published_at': '2026-12-08T09:15:00+06:00',
        'is_read': true,
        'attachment_url': 'https://example.edu/files/notice.pdf',
      });

      expect(parsed.toEntity().category, NoticeCategory.general);
      expect(parsed.toEntity().isRead, isTrue);
      expect(parsed.toEntity().attachmentFileName, 'notice.pdf');
    });
  });
}
