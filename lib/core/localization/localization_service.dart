import 'dart:ui';

import 'package:easy_localization/easy_localization.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:notice101/shared/models/app_locale.dart';

abstract final class LocalizationService {
  static const String translationsPath = 'assets/translations';
  static const Locale fallbackLocale = Locale('en');

  static List<Locale> get supportedLocales =>
      AppLocale.values.map((locale) => locale.locale).toList(growable: false);

  static Future<void> initialize() async {
    await EasyLocalization.ensureInitialized();
    await initializeDateFormatting(AppLocale.bangla.code);
  }
}
