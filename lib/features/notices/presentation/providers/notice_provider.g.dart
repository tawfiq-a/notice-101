// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notice_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(unreadNoticeCount)
final unreadNoticeCountProvider = UnreadNoticeCountProvider._();

final class UnreadNoticeCountProvider extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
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

@ProviderFor(totalNoticeCount)
final totalNoticeCountProvider = TotalNoticeCountProvider._();

final class TotalNoticeCountProvider extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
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

@ProviderFor(categoryNoticeCounts)
final categoryNoticeCountsProvider = CategoryNoticeCountsProvider._();

final class CategoryNoticeCountsProvider
    extends
        $FunctionalProvider<
          Map<NoticeCategory, int>,
          Map<NoticeCategory, int>,
          Map<NoticeCategory, int>
        >
    with $Provider<Map<NoticeCategory, int>> {
  CategoryNoticeCountsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'categoryNoticeCountsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$categoryNoticeCountsHash();

  @$internal
  @override
  $ProviderElement<Map<NoticeCategory, int>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  Map<NoticeCategory, int> create(Ref ref) {
    return categoryNoticeCounts(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Map<NoticeCategory, int> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Map<NoticeCategory, int>>(value),
    );
  }
}

String _$categoryNoticeCountsHash() =>
    r'0fc75ca7a2f22b6cb920aa57eae56934aef3b669';

@ProviderFor(visibleNotices)
final visibleNoticesProvider = VisibleNoticesProvider._();

final class VisibleNoticesProvider
    extends $FunctionalProvider<List<Notice>, List<Notice>, List<Notice>>
    with $Provider<List<Notice>> {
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

String _$visibleNoticesHash() => r'c74f400f5161b1098f2b2200194c1632c43b44ab';

@ProviderFor(ExpandedNoticeController)
final expandedNoticeControllerProvider = ExpandedNoticeControllerProvider._();

final class ExpandedNoticeControllerProvider
    extends $NotifierProvider<ExpandedNoticeController, String?> {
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
