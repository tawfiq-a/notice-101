import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notice101/app/app_router.dart';
import 'package:notice101/app/app_theme.dart';
import 'package:notice101/core/localization/locale_provider.dart';
import 'package:notice101/core/localization/localization_service.dart';
import 'package:notice101/core/storage/storage_provider.dart';
import 'package:notice101/core/theme/theme_provider.dart';
import 'package:notice101/shared/models/app_locale.dart';

class Notice101App extends ConsumerWidget {
  const Notice101App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final storedLocaleCode = ref.watch(localStorageServiceProvider).localeCode;

    return EasyLocalization(
      path: LocalizationService.translationsPath,
      supportedLocales: LocalizationService.supportedLocales,
      fallbackLocale: LocalizationService.fallbackLocale,
      startLocale: AppLocale.fromCode(storedLocaleCode).locale,
      saveLocale: false,
      child: const _AppView(),
    );
  }
}

class _AppView extends ConsumerWidget {
  const _AppView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeModeControllerProvider);

    ref.listen<Locale>(localeControllerProvider, (previous, next) {
      if (context.locale.languageCode != next.languageCode) {
        context.setLocale(next);
      }
    });

    return MaterialApp.router(
      onGenerateTitle: (context) => context.tr('app.name'),
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      themeAnimationDuration: const Duration(milliseconds: 240),
      themeAnimationCurve: Curves.easeOutCubic,
      routerConfig: router,
      locale: context.locale,
      supportedLocales: context.supportedLocales,
      localizationsDelegates: context.localizationDelegates,
    );
  }
}
