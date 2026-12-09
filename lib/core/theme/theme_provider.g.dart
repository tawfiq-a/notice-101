// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'theme_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Owns the app's [ThemeMode] and persists the user's choice.
///
/// The default is [ThemeMode.system]; the header toggle switches between
/// explicit light and dark so the result is always visible on the assessment
/// device.

@ProviderFor(ThemeModeController)
final themeModeControllerProvider = ThemeModeControllerProvider._();

/// Owns the app's [ThemeMode] and persists the user's choice.
///
/// The default is [ThemeMode.system]; the header toggle switches between
/// explicit light and dark so the result is always visible on the assessment
/// device.
final class ThemeModeControllerProvider
    extends $NotifierProvider<ThemeModeController, ThemeMode> {
  /// Owns the app's [ThemeMode] and persists the user's choice.
  ///
  /// The default is [ThemeMode.system]; the header toggle switches between
  /// explicit light and dark so the result is always visible on the assessment
  /// device.
  ThemeModeControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'themeModeControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$themeModeControllerHash();

  @$internal
  @override
  ThemeModeController create() => ThemeModeController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ThemeMode value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ThemeMode>(value),
    );
  }
}

String _$themeModeControllerHash() =>
    r'b707c101e6fcb3e062265744203d881a543af61b';

/// Owns the app's [ThemeMode] and persists the user's choice.
///
/// The default is [ThemeMode.system]; the header toggle switches between
/// explicit light and dark so the result is always visible on the assessment
/// device.

abstract class _$ThemeModeController extends $Notifier<ThemeMode> {
  ThemeMode build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ThemeMode, ThemeMode>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ThemeMode, ThemeMode>,
              ThemeMode,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
