import 'package:flutter/material.dart';
import 'package:notice101/core/storage/storage_provider.dart';
import 'package:notice101/core/utils/logger.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'theme_provider.g.dart';

@Riverpod(keepAlive: true)
class ThemeModeController extends _$ThemeModeController {
  static const AppLogger _logger = AppLogger('ThemeMode');

  @override
  ThemeMode build() {
    return ref.watch(localStorageServiceProvider).themeMode ?? ThemeMode.system;
  }

  Future<void> toggle({required Brightness currentBrightness}) async {
    final next = currentBrightness == Brightness.dark
        ? ThemeMode.light
        : ThemeMode.dark;
    await setMode(next);
  }

  Future<void> setMode(ThemeMode mode) async {
    if (state == mode) return;
    state = mode;
    try {
      await ref.read(localStorageServiceProvider).saveThemeMode(mode);
    } on Object catch (error, stackTrace) {
      _logger.warning('Theme mode not persisted: $error\n$stackTrace');
    }
  }
}
