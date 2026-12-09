// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'locale_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The app locale is owned by Riverpod and persisted locally.
///
/// `MaterialApp` listens to this provider (via the `EasyLocalization` bridge)
/// so both the translation delegate and the chosen language stay in sync.

@ProviderFor(LocaleController)
final localeControllerProvider = LocaleControllerProvider._();

/// The app locale is owned by Riverpod and persisted locally.
///
/// `MaterialApp` listens to this provider (via the `EasyLocalization` bridge)
/// so both the translation delegate and the chosen language stay in sync.
final class LocaleControllerProvider
    extends $NotifierProvider<LocaleController, Locale> {
  /// The app locale is owned by Riverpod and persisted locally.
  ///
  /// `MaterialApp` listens to this provider (via the `EasyLocalization` bridge)
  /// so both the translation delegate and the chosen language stay in sync.
  LocaleControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'localeControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$localeControllerHash();

  @$internal
  @override
  LocaleController create() => LocaleController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Locale value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Locale>(value),
    );
  }
}

String _$localeControllerHash() => r'45754fd20bd6975060fcb1b986b7f235226dd2b4';

/// The app locale is owned by Riverpod and persisted locally.
///
/// `MaterialApp` listens to this provider (via the `EasyLocalization` bridge)
/// so both the translation delegate and the chosen language stay in sync.

abstract class _$LocaleController extends $Notifier<Locale> {
  Locale build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Locale, Locale>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Locale, Locale>,
              Locale,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Convenience view of the current locale as a typed [AppLocale].

@ProviderFor(appLocale)
final appLocaleProvider = AppLocaleProvider._();

/// Convenience view of the current locale as a typed [AppLocale].

final class AppLocaleProvider
    extends $FunctionalProvider<AppLocale, AppLocale, AppLocale>
    with $Provider<AppLocale> {
  /// Convenience view of the current locale as a typed [AppLocale].
  AppLocaleProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appLocaleProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appLocaleHash();

  @$internal
  @override
  $ProviderElement<AppLocale> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AppLocale create(Ref ref) {
    return appLocale(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppLocale value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppLocale>(value),
    );
  }
}

String _$appLocaleHash() => r'4177f99b7cd87f73f7e698dffc54beba5caf4ed3';
