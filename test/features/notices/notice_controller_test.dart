import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:notice101/app/app_providers.dart';
import 'package:notice101/core/errors/app_failure.dart';
import 'package:notice101/core/utils/result.dart';
import 'package:notice101/features/notices/domain/entities/notice.dart';
import 'package:notice101/features/notices/presentation/controllers/notice_controller.dart';
import 'package:notice101/features/notices/presentation/providers/notice_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../support/test_fakes.dart';

void main() {
  final first = buildNotice(id: '1');
  final second = buildNotice(id: '2', isRead: true);
  final third = buildNotice(id: '3');

  ProviderContainer createContainer({
    required FakeGetNotices getNotices,
    FakeMarkNoticeAsRead? markNoticeAsRead,
    FakeMarkAllNoticesAsRead? markAllNoticesAsRead,
  }) {
    return ProviderContainer.test(
      retry: (_, _) => null,
      overrides: [
        getNoticesProvider.overrideWithValue(getNotices),
        markNoticeAsReadProvider.overrideWithValue(
          markNoticeAsRead ??
              FakeMarkNoticeAsRead((_) async => const Success<void>(null)),
        ),
        markAllNoticesAsReadProvider.overrideWithValue(
          markAllNoticesAsRead ??
              FakeMarkAllNoticesAsRead(() async => const Success(3)),
        ),
      ],
    );
  }

  group('loading states', () {
    test('starts in the loading state', () {
      final completer = Completer<Result<List<Notice>>>();
      final container = createContainer(
        getNotices: FakeGetNotices(() => completer.future),
      );
      final subscription = container.listen(
        noticesControllerProvider,
        (_, _) {},
      );

      expect(
        container.read(noticesControllerProvider),
        isA<AsyncLoading<NoticesState>>(),
      );

      subscription.close();
    });

    test('loads notices and derives the unread count', () async {
      final container = createContainer(
        getNotices: FakeGetNotices(() async => Success([first, second, third])),
      );

      final state = await container.read(noticesControllerProvider.future);

      expect(state.notices, hasLength(3));
      expect(state.unreadCount, 2);
      expect(state.pendingNoticeIds, isEmpty);
      expect(container.read(unreadNoticeCountProvider), 2);
      expect(container.read(totalNoticeCountProvider), 3);
    });

    test('supports an empty notice board', () async {
      final container = createContainer(
        getNotices: FakeGetNotices(() async => const Success(<Notice>[])),
      );

      final state = await container.read(noticesControllerProvider.future);

      expect(state.notices, isEmpty);
      expect(state.unreadCount, 0);
    });

    test('exposes a typed failure when loading fails', () async {
      final container = createContainer(
        getNotices: FakeGetNotices(
          () async => const Failure(AppFailure.network()),
        ),
      );
      final subscription = container.listen(
        noticesControllerProvider,
        (_, _) {},
      );

      await expectLater(
        container.read(noticesControllerProvider.future),
        throwsA(isA<AppFailure>()),
      );

      final state = container.read(noticesControllerProvider);
      expect(state, isA<AsyncError<NoticesState>>());
      expect((state as AsyncError<NoticesState>).error, isA<AppFailure>());

      subscription.close();
    });

    test('retry re-runs the request and restores the list', () async {
      var attempts = 0;
      final getNotices = FakeGetNotices(() async {
        attempts++;
        return attempts == 1
            ? const Failure(AppFailure.server())
            : Success([first]);
      });
      final container = createContainer(getNotices: getNotices);
      final subscription = container.listen(
        noticesControllerProvider,
        (_, _) {},
      );

      await expectLater(
        container.read(noticesControllerProvider.future),
        throwsA(isA<AppFailure>()),
      );

      await container.read(noticesControllerProvider.notifier).retry();

      expect(container.read(noticesControllerProvider).value?.notices, [first]);
      expect(getNotices.callCount, 2);

      subscription.close();
    });
  });

  group('mark one notice as read', () {
    test('applies optimistically and clears the pending flag', () async {
      final completer = Completer<Result<void>>();
      final markNoticeAsRead = FakeMarkNoticeAsRead((_) => completer.future);
      final container = createContainer(
        getNotices: FakeGetNotices(() async => Success([first, second, third])),
        markNoticeAsRead: markNoticeAsRead,
      );
      await container.read(noticesControllerProvider.future);

      final future = container
          .read(noticesControllerProvider.notifier)
          .markAsRead('1');

      final optimistic = container.read(noticesControllerProvider).requireValue;
      expect(optimistic.notices.first.isRead, isTrue);
      expect(optimistic.pendingNoticeIds, {'1'});
      expect(optimistic.unreadCount, 1);
      expect(container.read(unreadNoticeCountProvider), 1);

      completer.complete(const Success<void>(null));
      expect(await future, isNull);

      final settled = container.read(noticesControllerProvider).requireValue;
      expect(settled.notices.first.isRead, isTrue);
      expect(settled.pendingNoticeIds, isEmpty);
      expect(markNoticeAsRead.callCount, 1);
    });

    test('rolls back the notice and the count when saving fails', () async {
      final completer = Completer<Result<void>>();
      final container = createContainer(
        getNotices: FakeGetNotices(() async => Success([first, second, third])),
        markNoticeAsRead: FakeMarkNoticeAsRead((_) => completer.future),
      );
      await container.read(noticesControllerProvider.future);

      final future = container
          .read(noticesControllerProvider.notifier)
          .markAsRead('1');
      completer.complete(
        const Failure<void>(AppFailure.server(statusCode: 500)),
      );

      final failure = await future;
      expect(failure, isA<AppFailure>());

      final state = container.read(noticesControllerProvider).requireValue;
      expect(state.notices.first.isRead, isFalse);
      expect(state.pendingNoticeIds, isEmpty);
      expect(state.unreadCount, 2);
      expect(container.read(unreadNoticeCountProvider), 2);
    });

    test('ignores a second tap while the first save is pending', () async {
      final completer = Completer<Result<void>>();
      final markNoticeAsRead = FakeMarkNoticeAsRead((_) => completer.future);
      final container = createContainer(
        getNotices: FakeGetNotices(() async => Success([first, second])),
        markNoticeAsRead: markNoticeAsRead,
      );
      await container.read(noticesControllerProvider.future);

      final notifier = container.read(noticesControllerProvider.notifier);
      final firstCall = notifier.markAsRead('1');
      final secondCall = notifier.markAsRead('1');

      expect(markNoticeAsRead.callCount, 1);
      expect(await secondCall, isNull);

      completer.complete(const Success<void>(null));
      await firstCall;

      final state = container.read(noticesControllerProvider).requireValue;
      expect(state.unreadCount, 0);
    });

    test('does nothing when the notice is already read', () async {
      final markNoticeAsRead = FakeMarkNoticeAsRead(
        (_) async => const Success<void>(null),
      );
      final container = createContainer(
        getNotices: FakeGetNotices(() async => Success([first, second])),
        markNoticeAsRead: markNoticeAsRead,
      );
      await container.read(noticesControllerProvider.future);

      await container.read(noticesControllerProvider.notifier).markAsRead('2');

      expect(markNoticeAsRead.callCount, 0);
    });
  });

  group('mark all as read', () {
    test('updates every notice optimistically', () async {
      final completer = Completer<Result<int>>();
      final container = createContainer(
        getNotices: FakeGetNotices(() async => Success([first, second, third])),
        markAllNoticesAsRead: FakeMarkAllNoticesAsRead(() => completer.future),
      );
      await container.read(noticesControllerProvider.future);

      final future = container
          .read(noticesControllerProvider.notifier)
          .markAllAsRead();

      final optimistic = container.read(noticesControllerProvider).requireValue;
      expect(optimistic.isMarkingAll, isTrue);
      expect(optimistic.notices.every((notice) => notice.isRead), isTrue);
      expect(optimistic.unreadCount, 0);
      expect(container.read(unreadNoticeCountProvider), 0);

      completer.complete(const Success(3));
      expect(await future, isNull);

      final settled = container.read(noticesControllerProvider).requireValue;
      expect(settled.isMarkingAll, isFalse);
      expect(settled.notices.every((notice) => notice.isRead), isTrue);
    });

    test('restores the exact previous snapshot when it fails', () async {
      final container = createContainer(
        getNotices: FakeGetNotices(() async => Success([first, second, third])),
        markAllNoticesAsRead: FakeMarkAllNoticesAsRead(
          () async => const Failure(AppFailure.server()),
        ),
      );
      await container.read(noticesControllerProvider.future);

      final failure = await container
          .read(noticesControllerProvider.notifier)
          .markAllAsRead();

      expect(failure, isA<AppFailure>());
      final state = container.read(noticesControllerProvider).requireValue;
      expect(state.isMarkingAll, isFalse);
      expect(state.notices, [first, second, third]);
      expect(state.unreadCount, 2);
    });

    test('is blocked while a single notice save is pending', () async {
      final completer = Completer<Result<void>>();
      final markAll = FakeMarkAllNoticesAsRead(() async => const Success(2));
      final container = createContainer(
        getNotices: FakeGetNotices(() async => Success([first, second])),
        markNoticeAsRead: FakeMarkNoticeAsRead((_) => completer.future),
        markAllNoticesAsRead: markAll,
      );
      await container.read(noticesControllerProvider.future);

      final notifier = container.read(noticesControllerProvider.notifier);
      final singleSave = notifier.markAsRead('1');
      final markAllFuture = notifier.markAllAsRead();

      expect(await markAllFuture, isNull);
      expect(markAll.callCount, 0);

      completer.complete(const Success<void>(null));
      await singleSave;
    });
  });

  group('refresh', () {
    test('reloads notices without dropping the current data', () async {
      var calls = 0;
      final container = createContainer(
        getNotices: FakeGetNotices(() async {
          calls++;
          return calls == 1 ? Success([first]) : Success([first, third]);
        }),
      );
      await container.read(noticesControllerProvider.future);

      final failure = await container
          .read(noticesControllerProvider.notifier)
          .refresh();

      expect(failure, isNull);
      expect(container.read(noticesControllerProvider).requireValue.notices, [
        first,
        third,
      ]);
    });

    test('keeps data and returns the failure when refresh fails', () async {
      var calls = 0;
      final container = createContainer(
        getNotices: FakeGetNotices(() async {
          calls++;
          return calls == 1
              ? Success([first])
              : const Failure(AppFailure.timeout());
        }),
      );
      await container.read(noticesControllerProvider.future);

      final failure = await container
          .read(noticesControllerProvider.notifier)
          .refresh();

      expect(failure?.type, AppErrorType.timeout);
      expect(container.read(noticesControllerProvider).requireValue.notices, [
        first,
      ]);
    });

    test('ignores a refresh while a save is pending', () async {
      final completer = Completer<Result<void>>();
      final getNotices = FakeGetNotices(() async => Success([first]));
      final container = createContainer(
        getNotices: getNotices,
        markNoticeAsRead: FakeMarkNoticeAsRead((_) => completer.future),
      );
      await container.read(noticesControllerProvider.future);

      final notifier = container.read(noticesControllerProvider.notifier);
      final save = notifier.markAsRead('1');
      final failure = await notifier.refresh();

      expect(failure, isNull);
      expect(getNotices.callCount, 1);

      completer.complete(const Success<void>(null));
      await save;
    });
  });
}
