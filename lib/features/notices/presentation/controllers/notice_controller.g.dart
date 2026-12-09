// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notice_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Presentation controller for the notice board.
///
/// It is the only place that coordinates optimistic updates and rollback. The
/// UI simply calls these methods and renders [NoticesState].

@ProviderFor(NoticesController)
final noticesControllerProvider = NoticesControllerProvider._();

/// Presentation controller for the notice board.
///
/// It is the only place that coordinates optimistic updates and rollback. The
/// UI simply calls these methods and renders [NoticesState].
final class NoticesControllerProvider
    extends $AsyncNotifierProvider<NoticesController, NoticesState> {
  /// Presentation controller for the notice board.
  ///
  /// It is the only place that coordinates optimistic updates and rollback. The
  /// UI simply calls these methods and renders [NoticesState].
  NoticesControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticesControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticesControllerHash();

  @$internal
  @override
  NoticesController create() => NoticesController();
}

String _$noticesControllerHash() => r'746ded534704856ea1e25cec4ec0b58063d99ad5';

/// Presentation controller for the notice board.
///
/// It is the only place that coordinates optimistic updates and rollback. The
/// UI simply calls these methods and renders [NoticesState].

abstract class _$NoticesController extends $AsyncNotifier<NoticesState> {
  FutureOr<NoticesState> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<NoticesState>, NoticesState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<NoticesState>, NoticesState>,
              AsyncValue<NoticesState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
