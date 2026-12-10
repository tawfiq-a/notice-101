import 'dart:async';
import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice101/app/app_dependencies.dart';
import 'package:notice101/app/app_providers.dart';
import 'package:notice101/app/app_theme.dart';
import 'package:notice101/core/errors/app_failure.dart';
import 'package:notice101/core/localization/localization_service.dart';
import 'package:notice101/core/network/debug_failure_flags.dart';
import 'package:notice101/core/storage/local_storage_service.dart';
import 'package:notice101/core/storage/storage_provider.dart';
import 'package:notice101/core/widgets/app_error_view.dart';
import 'package:notice101/core/utils/result.dart';
import 'package:notice101/features/notices/domain/entities/notice.dart';
import 'package:notice101/features/notices/presentation/screens/notices_screen.dart';
import 'package:notice101/features/notices/presentation/widgets/notice_card.dart';
import 'package:notice101/features/notices/presentation/widgets/notice_empty_state.dart';
import 'package:notice101/features/notices/presentation/widgets/notice_error_state.dart';
import 'package:notice101/features/notices/presentation/widgets/notice_filter_chips.dart';
import 'package:notice101/features/notices/presentation/widgets/notice_header.dart';
import 'package:notice101/features/notices/presentation/widgets/notice_skeleton.dart';
import 'package:notice101/shared/widgets/debug_tools_sheet.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/test_fakes.dart';

class _PreloadedAssetLoader extends AssetLoader {
  _PreloadedAssetLoader(this._translations);

  final Map<String, Map<String, dynamic>> _translations;

  @override
  Future<Map<String, dynamic>?> load(String path, Locale locale) async =>
      _translations[locale.languageCode];
}

void main() {
  late LocalStorageService storage;
  final translations = <String, Map<String, dynamic>>{};

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await EasyLocalization.ensureInitialized();
    for (final code in ['en', 'bn']) {
      final raw = await rootBundle.loadString('assets/translations/$code.json');
      translations[code] = jsonDecode(raw) as Map<String, dynamic>;
    }
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    storage = await LocalStorageService.create();
  });

  Future<void> pumpScreen(
    WidgetTester tester, {
    required FakeGetNotices getNotices,
    FakeMarkNoticeAsRead? markNoticeAsRead,
    FakeMarkAllNoticesAsRead? markAllNoticesAsRead,
    bool settle = true,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        retry: (_, _) => null,
        overrides: [
          localStorageServiceProvider.overrideWithValue(storage),
          getNoticesProvider.overrideWithValue(getNotices),
          markNoticeAsReadProvider.overrideWithValue(
            markNoticeAsRead ??
                FakeMarkNoticeAsRead((_) async => const Success<void>(null)),
          ),
          markAllNoticesAsReadProvider.overrideWithValue(
            markAllNoticesAsRead ??
                FakeMarkAllNoticesAsRead(() async => const Success(1)),
          ),
        ],
        child: EasyLocalization(
          path: LocalizationService.translationsPath,
          supportedLocales: LocalizationService.supportedLocales,
          fallbackLocale: LocalizationService.fallbackLocale,
          startLocale: const Locale('en'),
          saveLocale: false,
          assetLoader: _PreloadedAssetLoader(translations),
          child: Builder(
            builder: (context) => MaterialApp(
              theme: AppTheme.light,
              locale: context.locale,
              supportedLocales: context.supportedLocales,
              localizationsDelegates: context.localizationDelegates,
              home: const NoticesScreen(),
            ),
          ),
        ),
      ),
    );
    if (settle) {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();
    }
  }

  testWidgets('shows skeleton placeholders before data arrives', (
    tester,
  ) async {
    final completer = Completer<Result<List<Notice>>>();
    await pumpScreen(
      tester,
      getNotices: FakeGetNotices(() => completer.future),
      settle: false,
    );
    await tester.pump();

    expect(find.byType(NoticeSkeletonList), findsOneWidget);
    expect(find.byType(NoticeCard), findsNothing);

    completer.complete(Success([buildNotice(id: '1')]));
    await tester.pumpAndSettle();

    expect(find.byType(NoticeSkeletonList), findsNothing);
    expect(find.byType(NoticeCard), findsOneWidget);
  });

  testWidgets('renders unread notices and the derived unread count', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      getNotices: FakeGetNotices(
        () async => Success([
          buildNotice(id: '1'),
          buildNotice(id: '2'),
          buildNotice(id: '3', isRead: true),
        ]),
      ),
    );

    expect(find.byType(NoticeCard), findsNWidgets(3));
    expect(
      find.descendant(
        of: find.byKey(NoticeFilterChips.unreadKey),
        matching: find.text('2'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('does not overflow the header on a narrow screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpScreen(
      tester,
      getNotices: FakeGetNotices(
        () async => Success([
          buildNotice(id: '1'),
          buildNotice(id: '2'),
          buildNotice(id: '3'),
          buildNotice(id: '4'),
        ]),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(
      find.descendant(
        of: find.byKey(NoticeFilterChips.unreadKey),
        matching: find.text('4'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('developer tools switches toggle mock flags at 360px', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final flags = DebugFailureFlags();
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        retry: (_, _) => null,
        overrides: [
          localStorageServiceProvider.overrideWithValue(storage),
          appDependenciesProvider.overrideWithValue(
            AppDependencies(
              debugFailureFlags: flags,
              noticeRepository: FakeNoticeRepository(),
            ),
          ),
        ],
        child: EasyLocalization(
          path: LocalizationService.translationsPath,
          supportedLocales: LocalizationService.supportedLocales,
          fallbackLocale: LocalizationService.fallbackLocale,
          startLocale: const Locale('en'),
          saveLocale: false,
          assetLoader: _PreloadedAssetLoader(translations),
          child: Builder(
            builder: (context) => MaterialApp(
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              locale: context.locale,
              supportedLocales: context.supportedLocales,
              localizationsDelegates: context.localizationDelegates,
              home: const Scaffold(body: DebugToolsSheet()),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Developer tools'), findsOneWidget);
    expect(find.text('5-second GET delay'), findsOneWidget);

    final failGetSwitch = find.descendant(
      of: find.byKey(DebugToolsSheet.failNextGetKey),
      matching: find.byWidgetPredicate(
        (widget) => widget is Switch || widget is CupertinoSwitch,
      ),
    );
    expect(failGetSwitch, findsOneWidget);

    await tester.tap(failGetSwitch);
    await tester.pump(const Duration(milliseconds: 300));
    expect(flags.failNextGet, isTrue);

    await tester.tap(failGetSwitch);
    await tester.pump(const Duration(milliseconds: 300));
    expect(flags.failNextGet, isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tapping a notice expands it and clears the unread signal', (
    tester,
  ) async {
    final notice = buildNotice(id: '1');
    await pumpScreen(
      tester,
      getNotices: FakeGetNotices(() async => Success([notice])),
    );

    expect(
      find.descendant(
        of: find.byKey(NoticeFilterChips.unreadKey),
        matching: find.text('2'),
      ),
      findsNothing,
    );
    expect(
      find.descendant(
        of: find.byKey(NoticeFilterChips.unreadKey),
        matching: find.text('1'),
      ),
      findsOneWidget,
    );

    await tester.tap(find.byKey(NoticeCard.keyFor('1')));
    await tester.pumpAndSettle();

    expect(find.text('Body of 1'), findsOneWidget);
    expect(
      storage.readStates,
      isEmpty,
      reason: 'The fake use case does not persist locally',
    );
    expect(
      find.descendant(
        of: find.byKey(NoticeFilterChips.unreadKey),
        matching: find.text('0'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('switching to Unread filters the list', (tester) async {
    await pumpScreen(
      tester,
      getNotices: FakeGetNotices(
        () async =>
            Success([buildNotice(id: '1'), buildNotice(id: '2', isRead: true)]),
      ),
    );

    await tester.tap(find.byKey(NoticeFilterChips.unreadKey));
    await tester.pumpAndSettle();

    expect(find.byType(NoticeCard), findsOneWidget);
    expect(find.byKey(NoticeCard.keyFor('1')), findsOneWidget);
    expect(find.byKey(NoticeCard.keyFor('2')), findsNothing);
  });

  testWidgets('switching to a category chip filters by category', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      getNotices: FakeGetNotices(
        () async => Success([
          buildNotice(id: '1', category: NoticeCategory.exams),
          buildNotice(id: '2', category: NoticeCategory.classes),
          buildNotice(id: '3', category: NoticeCategory.general),
        ]),
      ),
    );

    await tester.tap(find.byKey(const ValueKey('filter-exams')));
    await tester.pumpAndSettle();

    expect(find.byKey(NoticeCard.keyFor('1')), findsOneWidget);
    expect(find.byKey(NoticeCard.keyFor('2')), findsNothing);
    expect(find.byKey(NoticeCard.keyFor('3')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('filter-classes')));
    await tester.pumpAndSettle();

    expect(find.byKey(NoticeCard.keyFor('1')), findsNothing);
    expect(find.byKey(NoticeCard.keyFor('2')), findsOneWidget);
    expect(find.byKey(NoticeCard.keyFor('3')), findsNothing);
  });

  testWidgets('shows the unread empty state when there is nothing unread', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      getNotices: FakeGetNotices(
        () async => Success([buildNotice(id: '1', isRead: true)]),
      ),
    );

    await tester.tap(find.byKey(NoticeFilterChips.unreadKey));
    await tester.pumpAndSettle();

    expect(find.byKey(NoticeEmptyState.unreadKey), findsOneWidget);
  });

  testWidgets('shows the empty state when the server returns no notices', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      getNotices: FakeGetNotices(() async => const Success(<Notice>[])),
    );

    expect(find.byKey(NoticeEmptyState.allKey), findsOneWidget);
  });

  testWidgets('mark all read clears every badge and shows feedback', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      getNotices: FakeGetNotices(
        () async => Success([buildNotice(id: '1'), buildNotice(id: '2')]),
      ),
      markAllNoticesAsRead: FakeMarkAllNoticesAsRead(
        () async => const Success(2),
      ),
    );

    await tester.tap(find.byKey(NoticeHeader.markAllReadKey));
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byKey(NoticeFilterChips.unreadKey),
        matching: find.text('0'),
      ),
      findsOneWidget,
    );
    expect(find.text('All notices marked as read.'), findsOneWidget);

    await tester.tap(find.byKey(NoticeFilterChips.unreadKey));
    await tester.pumpAndSettle();
    expect(find.byKey(NoticeEmptyState.unreadKey), findsOneWidget);
  });

  testWidgets('shows a friendly error state and retries', (tester) async {
    var attempts = 0;
    final getNotices = FakeGetNotices(() async {
      attempts++;
      return attempts == 1
          ? const Failure(AppFailure.network())
          : Success([buildNotice(id: '1')]);
    });

    await pumpScreen(tester, getNotices: getNotices);

    expect(find.byType(NoticeErrorState), findsOneWidget);
    expect(find.textContaining('You appear to be offline'), findsOneWidget);

    await tester.tap(find.byKey(AppErrorView.retryButtonKey));
    await tester.pumpAndSettle();

    expect(find.byType(NoticeCard), findsOneWidget);
    expect(attempts, 2);
  });

  testWidgets('failed save rolls the card back and offers a retry', (
    tester,
  ) async {
    var saves = 0;
    await pumpScreen(
      tester,
      getNotices: FakeGetNotices(() async => Success([buildNotice(id: '1')])),
      markNoticeAsRead: FakeMarkNoticeAsRead((_) async {
        saves++;
        return saves == 1
            ? const Failure<void>(AppFailure.server(statusCode: 500))
            : const Success<void>(null);
      }),
    );

    await tester.tap(find.byKey(NoticeCard.keyFor('1')));
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byKey(NoticeFilterChips.unreadKey),
        matching: find.text('1'),
      ),
      findsOneWidget,
    );
    expect(find.text("Couldn't save. Try again."), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byKey(NoticeFilterChips.unreadKey),
        matching: find.text('0'),
      ),
      findsOneWidget,
    );
    expect(saves, 2);
  });

  testWidgets('failed mark all rolls back and snackbar retry succeeds', (
    tester,
  ) async {
    var attempts = 0;
    await pumpScreen(
      tester,
      getNotices: FakeGetNotices(
        () async => Success([buildNotice(id: '1'), buildNotice(id: '2')]),
      ),
      markAllNoticesAsRead: FakeMarkAllNoticesAsRead(() async {
        attempts++;
        return attempts == 1
            ? const Failure(AppFailure.server(statusCode: 500))
            : const Success(2);
      }),
    );

    await tester.tap(find.byKey(NoticeHeader.markAllReadKey));
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byKey(NoticeFilterChips.unreadKey),
        matching: find.text('2'),
      ),
      findsOneWidget,
    );
    expect(find.text("Couldn't save. Try again."), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byKey(NoticeFilterChips.unreadKey),
        matching: find.text('0'),
      ),
      findsOneWidget,
    );
    expect(find.text('All notices marked as read.'), findsOneWidget);
    expect(attempts, 2);
  });

  testWidgets('failed pull refresh offers a retry that reloads the list', (
    tester,
  ) async {
    var calls = 0;
    final getNotices = FakeGetNotices(() async {
      calls++;
      if (calls == 2) return const Failure(AppFailure.timeout());
      return Success(
        calls == 1
            ? [buildNotice(id: '1')]
            : [buildNotice(id: '1'), buildNotice(id: '2')],
      );
    });
    await pumpScreen(tester, getNotices: getNotices);
    expect(find.byType(NoticeCard), findsOneWidget);

    final indicator = tester.state<RefreshIndicatorState>(
      find.byType(RefreshIndicator),
    );
    final refreshFuture = indicator.show();
    await tester.pumpAndSettle();
    await refreshFuture;

    expect(find.text("Couldn't refresh notices."), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(getNotices.callCount, 3);
    expect(find.byType(NoticeCard), findsNWidgets(2));
  });
}
