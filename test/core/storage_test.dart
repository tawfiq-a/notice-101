import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice101/core/constants/storage_keys.dart';
import 'package:notice101/core/storage/local_storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('starts empty when nothing has been persisted', () async {
    final storage = await LocalStorageService.create();

    expect(storage.readStates, isEmpty);
    expect(storage.themeMode, isNull);
    expect(storage.localeCode, isNull);
  });

  test('persists and reloads read states across restarts', () async {
    final storage = await LocalStorageService.create();
    await storage.setNoticeRead('notice-1', isRead: true);
    await storage.setNoticeRead('notice-2', isRead: false);

    final restarted = await LocalStorageService.create();

    expect(restarted.readStates, {'notice-1': true, 'notice-2': false});
  });

  test('markAllRead flips every known notice', () async {
    final storage = await LocalStorageService.create();
    await storage.saveReadStates({'a': false, 'b': true, 'c': false});

    await storage.markAllRead();

    expect(storage.readStates.values, everyElement(isTrue));
    final restarted = await LocalStorageService.create();
    expect(restarted.readStates, {'a': true, 'b': true, 'c': true});
  });

  test('persists theme mode and locale', () async {
    final storage = await LocalStorageService.create();
    await storage.saveThemeMode(ThemeMode.dark);
    await storage.saveLocaleCode('bn');

    final restarted = await LocalStorageService.create();

    expect(restarted.themeMode, ThemeMode.dark);
    expect(restarted.localeCode, 'bn');
  });

  test('recovers from corrupted read-state JSON', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      StorageKeys.noticeReadStates: '{not valid json',
    });

    final storage = await LocalStorageService.create();

    expect(storage.readStates, isEmpty);
  });

  test('ignores a malformed theme mode value', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      StorageKeys.themeMode: 'neon',
    });

    final storage = await LocalStorageService.create();

    expect(storage.themeMode, isNull);
  });

  test('ignores an unsupported locale code', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      StorageKeys.localeCode: 'fr',
    });

    final storage = await LocalStorageService.create();

    expect(storage.localeCode, isNull);
  });
}
