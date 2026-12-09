// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notice_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Unread count derived from the controller's single source of truth.

@ProviderFor(unreadNoticeCount)
final unreadNoticeCountProvider = UnreadNoticeCountProvider._();

/// Unread count derived from the controller's single source of truth.

final class UnreadNoticeCountProvider extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
  /// Unread count derived from the controller's single source of truth.
  UnreadNoticeCountProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'unreadNoticeCountProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$unreadNoticeCountHash();

  @$internal
  @override
  $ProviderElement<int> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int create(Ref ref) {
    return unreadNoticeCount(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$unreadNoticeCountHash() => r'50b231f045048946cb7c819df79efb5b23d31ce0';

/// Total number of notices currently loaded.

@ProviderFor(totalNoticeCount)
final totalNoticeCountProvider = TotalNoticeCountProvider._();

/// Total number of notices currently loaded.

final class TotalNoticeCountProvider extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
  /// Total number of notices currently loaded.
  TotalNoticeCountProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'totalNoticeCountProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$totalNoticeCountHash();

  @$internal
  @override
  $ProviderElement<int> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int create(Ref ref) {
    return totalNoticeCount(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$totalNoticeCountHash() => r'c8173b1adf2b9ce8e3be4e98c6f3a3c5e488b68b';

/// The notices visible for the selected filter.

@ProviderFor(visibleNotices)
final visibleNoticesProvider = VisibleNoticesProvider._();

/// The notices visible for the selected filter.

final class VisibleNoticesProvider
    extends $FunctionalProvider<List<Notice>, List<Notice>, List<Notice>>
    with $Provider<List<Notice>> {
  /// The notices visible for the selected filter.
  VisibleNoticesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'visibleNoticesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$visibleNoticesHash();

  @$internal
  @override
  $ProviderElement<List<Notice>> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  List<Notice> create(Ref ref) {
    return visibleNotices(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<Notice> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<Notice>>(value),
    );
  }
}

String _$visibleNoticesHash() => r'8763cb65328960d2a92b0404e0e5f651aef0cdb6';

/// At most one notice is expanded at a time; tapping the same card collapses it.

@ProviderFor(ExpandedNoticeController)
final expandedNoticeControllerProvider = ExpandedNoticeControllerProvider._();

/// At most one notice is expanded at a time; tapping the same card collapses it.
final class ExpandedNoticeControllerProvider
    extends $NotifierProvider<ExpandedNoticeController, String?> {
  /// At most one notice is expanded at a time; tapping the same card collapses it.
  ExpandedNoticeControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'expandedNoticeControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$expandedNoticeControllerHash();

  @$internal
  @override
  ExpandedNoticeController create() => ExpandedNoticeController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }
}

String _$expandedNoticeControllerHash() =>
    r'49cee192b280db5ff8cc48d702786e07ca4115ad';

/// At most one notice is expanded at a time; tapping the same card collapses it.

abstract class _$ExpandedNoticeController extends $Notifier<String?> {
  String? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<String?, String?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String?, String?>,
              String?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
