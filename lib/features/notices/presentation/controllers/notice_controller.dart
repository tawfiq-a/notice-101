import 'dart:async';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:notice101/app/app_providers.dart';
import 'package:notice101/core/errors/app_failure.dart';
import 'package:notice101/core/utils/result.dart';
import 'package:notice101/features/notices/domain/entities/notice.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notice_controller.freezed.dart';
part 'notice_controller.g.dart';

@freezed
abstract class NoticesState with _$NoticesState {
  const NoticesState._();

  const factory NoticesState({
    required List<Notice> notices,

    @Default(<String>{}) Set<String> pendingNoticeIds,
    @Default(false) bool isMarkingAll,
  }) = _NoticesState;

  int get unreadCount => notices.where((notice) => notice.isUnread).length;
}

@Riverpod(keepAlive: true)
class NoticesController extends _$NoticesController {
  bool _isRefreshing = false;

  @override
  Future<NoticesState> build() => _load();

  Future<NoticesState> _load() async {
    final result = await ref.read(getNoticesProvider).call();
    return switch (result) {
      Success(:final value) => NoticesState(notices: value),
      Failure(:final failure) => throw failure,
    };
  }

  Future<void> retry() async {
    state = const AsyncLoading<NoticesState>();
    state = await AsyncValue.guard(_load);
  }

  Future<AppFailure?> refresh() async {
    if (_isRefreshing) return null;

    final current = state.value;
    if (current != null &&
        (current.isMarkingAll || current.pendingNoticeIds.isNotEmpty)) {
      return null;
    }

    _isRefreshing = true;
    try {
      final result = await ref.read(getNoticesProvider).call();

      switch (result) {
        case Success(:final value):
          final pendingIds = current?.pendingNoticeIds ?? const <String>{};
          state = AsyncData(
            NoticesState(
              notices: [
                for (final notice in value)
                  pendingIds.contains(notice.id)
                      ? notice.copyWith(isRead: true)
                      : notice,
              ],
              pendingNoticeIds: pendingIds,
            ),
          );
          return null;

        case Failure(:final failure):
          if (current == null) {
            state = AsyncError(failure, StackTrace.current);
          }
          return failure;
      }
    } finally {
      _isRefreshing = false;
    }
  }

  Future<AppFailure?> markAsRead(String noticeId) async {
    final current = state.value;
    if (current == null ||
        current.isMarkingAll ||
        current.pendingNoticeIds.contains(noticeId)) {
      return null;
    }

    final index = current.notices.indexWhere((notice) => notice.id == noticeId);
    if (index == -1) return null;

    final previousNotice = current.notices[index];
    if (previousNotice.isRead) return null;

    final optimisticNotices = List<Notice>.of(current.notices)
      ..[index] = previousNotice.copyWith(isRead: true);

    state = AsyncData(
      current.copyWith(
        notices: optimisticNotices,
        pendingNoticeIds: {...current.pendingNoticeIds, noticeId},
      ),
    );

    final result = await ref.read(markNoticeAsReadProvider).call(noticeId);
    final failure = result.failureOrNull;
    final latest = state.value;
    if (latest == null) return failure;

    if (failure != null) {
      state = AsyncData(
        latest.copyWith(
          notices: [
            for (final notice in latest.notices)
              notice.id == noticeId ? previousNotice : notice,
          ],
          pendingNoticeIds: {...latest.pendingNoticeIds}..remove(noticeId),
        ),
      );
      return failure;
    }

    state = AsyncData(
      latest.copyWith(
        pendingNoticeIds: {...latest.pendingNoticeIds}..remove(noticeId),
      ),
    );
    return null;
  }

  Future<AppFailure?> markAllAsRead() async {
    final current = state.value;
    if (current == null ||
        current.isMarkingAll ||
        current.pendingNoticeIds.isNotEmpty ||
        current.unreadCount == 0) {
      return null;
    }

    final previousNotices = current.notices;

    state = AsyncData(
      current.copyWith(
        notices: [
          for (final notice in previousNotices)
            notice.isRead ? notice : notice.copyWith(isRead: true),
        ],
        isMarkingAll: true,
      ),
    );

    final result = await ref.read(markAllNoticesAsReadProvider).call();
    final failure = result.failureOrNull;

    if (failure != null) {
      state = AsyncData(
        current.copyWith(notices: previousNotices, isMarkingAll: false),
      );
      return failure;
    }

    final latest = state.value ?? current;
    state = AsyncData(latest.copyWith(isMarkingAll: false));
    return null;
  }
}
