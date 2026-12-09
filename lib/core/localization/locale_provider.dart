import 'dart:ui';

import 'package:notice101/core/storage/storage_provider.dart';
import 'package:notice101/core/utils/logger.dart';
import 'package:notice101/shared/models/app_locale.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'locale_provider.g.dart';

@Riverpod(keepAlive: true)
class LocaleController extends _$LocaleController {
  static const AppLogger _logger = AppLogger('Locale');

  @override
  Locale build() {
    final storedCode = ref.watch(localStorageServiceProvider).localeCode;
    return AppLocale.fromCode(storedCode).locale;
  }

  Future<void> select(AppLocale locale) async {
    if (state == locale.locale) return;
    state = locale.locale;
    try {
      await ref.read(localStorageServiceProvider).saveLocaleCode(locale.code);
    } on Object catch (error, stackTrace) {
      _logger.warning('Locale not persisted: $error\n$stackTrace');
    }
  }
}

@Riverpod(keepAlive: true)
AppLocale appLocale(Ref ref) {
  final locale = ref.watch(localeControllerProvider);
  return AppLocale.fromCode(locale.languageCode);
}
