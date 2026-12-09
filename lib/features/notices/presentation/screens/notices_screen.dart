import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notice101/core/theme/app_spacing.dart';
import 'package:notice101/core/widgets/app_snackbar.dart';
import 'package:notice101/features/notices/domain/entities/notice.dart';
import 'package:notice101/features/notices/presentation/controllers/notice_controller.dart';
import 'package:notice101/features/notices/presentation/providers/notice_filter_provider.dart';
import 'package:notice101/features/notices/presentation/providers/notice_provider.dart';
import 'package:notice101/features/notices/presentation/widgets/notice_board_content.dart';
import 'package:notice101/features/notices/presentation/widgets/notice_filter_chips.dart';
import 'package:notice101/features/notices/presentation/widgets/notice_header.dart';
import 'package:notice101/shared/widgets/app_scaffold.dart';

class NoticesScreen extends ConsumerStatefulWidget {
  const NoticesScreen({super.key});

  @override
  ConsumerState<NoticesScreen> createState() => _NoticesScreenState();
}

class _NoticesScreenState extends ConsumerState<NoticesScreen> {
  Future<void> _handleNoticeTap(Notice notice) async {
    ref.read(expandedNoticeControllerProvider.notifier).toggle(notice.id);

    if (notice.isRead) return;
    await _persistRead(notice.id);
  }

  Future<void> _persistRead(String noticeId) async {
    final failure = await ref
        .read(noticesControllerProvider.notifier)
        .markAsRead(noticeId);

    if (failure == null) return;
    if (!mounted) return;

    AppSnackbar.showError(
      context,
      message: context.tr('errors.saveFailed'),
      actionLabel: context.tr('actions.retry'),
      onAction: () => unawaited(_persistRead(noticeId)),
    );
  }

  Future<void> _handleMarkAllRead() async {
    final failure = await ref
        .read(noticesControllerProvider.notifier)
        .markAllAsRead();

    if (!mounted) return;

    if (failure != null) {
      AppSnackbar.showError(
        context,
        message: context.tr('errors.saveFailed'),
        actionLabel: context.tr('actions.retry'),
        onAction: () => unawaited(_handleMarkAllRead()),
      );
      return;
    }

    final state = ref.read(noticesControllerProvider).value;
    if (state != null && state.unreadCount == 0) {
      AppSnackbar.showInfo(
        context,
        message: context.tr('feedback.markAllReadSuccess'),
      );
    }
  }

  Future<void> _handleRefresh() async {
    final failure = await ref
        .read(noticesControllerProvider.notifier)
        .refresh();

    if (failure == null) return;
    if (!mounted) return;

    AppSnackbar.showError(
      context,
      message: context.tr('errors.refreshFailed'),
      actionLabel: context.tr('actions.retry'),
      onAction: () => unawaited(_handleRefresh()),
    );
  }

  void _handleRetry() {
    unawaited(ref.read(noticesControllerProvider.notifier).retry());
  }

  @override
  Widget build(BuildContext context) {
    final noticesAsync = ref.watch(noticesControllerProvider);
    final unreadCount = ref.watch(unreadNoticeCountProvider);
    final totalCount = ref.watch(totalNoticeCountProvider);
    final filter = ref.watch(noticeFilterControllerProvider);
    final visible = ref.watch(visibleNoticesProvider);
    final hasData = noticesAsync.hasValue;

    return AppScaffold(
      safeAreaBottom: false,
      body: Column(
        children: [
          NoticeHeader(
            unreadCount: hasData ? unreadCount : null,
            isMarkingAll: noticesAsync.value?.isMarkingAll ?? false,
            onMarkAllRead: () => unawaited(_handleMarkAllRead()),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screen,
              AppSpacing.headerGap,
              AppSpacing.screen,
              0,
            ),
            child: NoticeFilterChips(
              totalCount: totalCount,
              unreadCount: unreadCount,
            ),
          ),
          const SizedBox(height: AppSpacing.sm + 2),
          Expanded(
            child: NoticeBoardContent(
              noticesAsync: noticesAsync,
              visibleNotices: visible,
              filter: filter,
              onNoticeTap: (notice) => unawaited(_handleNoticeTap(notice)),
              onRefresh: _handleRefresh,
              onRetry: _handleRetry,
            ),
          ),
        ],
      ),
    );
  }
}
