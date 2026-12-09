// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Composition root. Overridden in `bootstrap.dart` with initialized
/// dependencies; never constructed by the widget tree.

@ProviderFor(appDependencies)
final appDependenciesProvider = AppDependenciesProvider._();

/// Composition root. Overridden in `bootstrap.dart` with initialized
/// dependencies; never constructed by the widget tree.

final class AppDependenciesProvider
    extends
        $FunctionalProvider<AppDependencies, AppDependencies, AppDependencies>
    with $Provider<AppDependencies> {
  /// Composition root. Overridden in `bootstrap.dart` with initialized
  /// dependencies; never constructed by the widget tree.
  AppDependenciesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appDependenciesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appDependenciesHash();

  @$internal
  @override
  $ProviderElement<AppDependencies> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AppDependencies create(Ref ref) {
    return appDependencies(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppDependencies value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppDependencies>(value),
    );
  }
}

String _$appDependenciesHash() => r'7800ad0285d63aba9c909046bb2a411f9c726279';

/// Domain use cases exposed to presentation code.

@ProviderFor(getNotices)
final getNoticesProvider = GetNoticesProvider._();

/// Domain use cases exposed to presentation code.

final class GetNoticesProvider
    extends $FunctionalProvider<GetNotices, GetNotices, GetNotices>
    with $Provider<GetNotices> {
  /// Domain use cases exposed to presentation code.
  GetNoticesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'getNoticesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$getNoticesHash();

  @$internal
  @override
  $ProviderElement<GetNotices> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GetNotices create(Ref ref) {
    return getNotices(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GetNotices value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GetNotices>(value),
    );
  }
}

String _$getNoticesHash() => r'656353f2a67aab2f4245faf61d2abe25eee023e4';

@ProviderFor(markNoticeAsRead)
final markNoticeAsReadProvider = MarkNoticeAsReadProvider._();

final class MarkNoticeAsReadProvider
    extends
        $FunctionalProvider<
          MarkNoticeAsRead,
          MarkNoticeAsRead,
          MarkNoticeAsRead
        >
    with $Provider<MarkNoticeAsRead> {
  MarkNoticeAsReadProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'markNoticeAsReadProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$markNoticeAsReadHash();

  @$internal
  @override
  $ProviderElement<MarkNoticeAsRead> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  MarkNoticeAsRead create(Ref ref) {
    return markNoticeAsRead(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MarkNoticeAsRead value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MarkNoticeAsRead>(value),
    );
  }
}

String _$markNoticeAsReadHash() => r'07f6f38c7acd29f28e6e15599dbf3152cfc7b5fe';

@ProviderFor(markAllNoticesAsRead)
final markAllNoticesAsReadProvider = MarkAllNoticesAsReadProvider._();

final class MarkAllNoticesAsReadProvider
    extends
        $FunctionalProvider<
          MarkAllNoticesAsRead,
          MarkAllNoticesAsRead,
          MarkAllNoticesAsRead
        >
    with $Provider<MarkAllNoticesAsRead> {
  MarkAllNoticesAsReadProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'markAllNoticesAsReadProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$markAllNoticesAsReadHash();

  @$internal
  @override
  $ProviderElement<MarkAllNoticesAsRead> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  MarkAllNoticesAsRead create(Ref ref) {
    return markAllNoticesAsRead(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MarkAllNoticesAsRead value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MarkAllNoticesAsRead>(value),
    );
  }
}

String _$markAllNoticesAsReadHash() =>
    r'1b48d56fed40af8e4fb762c5054086d103654e56';
