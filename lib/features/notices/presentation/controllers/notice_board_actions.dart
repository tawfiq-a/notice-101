import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notice101/core/widgets/app_snackbar.dart';
import 'package:notice101/features/notices/domain/entities/notice.dart';
import 'package:notice101/features/notices/presentation/controllers/notice_controller.dart';
import 'package:notice101/features/notices/presentation/providers/notice_provider.dart';

class NoticeBoardActions {
  const NoticeBoardActions(this._ref);

  final WidgetRef _ref;

  Future<void> handleNoticeTap(BuildContext context, Notice notice) async {
    _ref.read(expandedNoticeControllerProvider.notifier).toggle(notice.id);

    if (notice.isRead) return;
    await _persistRead(context, notice.id);
  }

  Future<void> _persistRead(BuildContext context, String noticeId) async {
    final failure = await _ref
        .read(noticesControllerProvider.notifier)
        .markAsRead(noticeId);

    if (failure == null) return;
    if (!context.mounted) return;

    AppSnackbar.showError(
      context,
      message: context.tr('errors.saveFailed'),
      actionLabel: context.tr('actions.retry'),
      onAction: () => unawaited(_persistRead(context, noticeId)),
    );
  }

  Future<void> markAllAsRead(BuildContext context) async {
    final failure = await _ref
        .read(noticesControllerProvider.notifier)
        .markAllAsRead();

    if (!context.mounted) return;

    if (failure != null) {
      AppSnackbar.showError(
        context,
        message: context.tr('errors.saveFailed'),
        actionLabel: context.tr('actions.retry'),
        onAction: () => unawaited(markAllAsRead(context)),
      );
      return;
    }

    final state = _ref.read(noticesControllerProvider).value;
    if (state != null && state.unreadCount == 0) {
      AppSnackbar.showInfo(
        context,
        message: context.tr('feedback.markAllReadSuccess'),
      );
    }
  }

  Future<void> refresh(BuildContext context) async {
    final failure = await _ref
        .read(noticesControllerProvider.notifier)
        .refresh();

    if (failure == null) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
      }
      return;
    }
    if (!context.mounted) return;

    AppSnackbar.showError(
      context,
      message: context.tr('errors.refreshFailed'),
      actionLabel: context.tr('actions.retry'),
      onAction: () {
        if (context.mounted) {
          AppSnackbar.showInfo(
            context,
            message: context.tr('actions.refreshing'),
          );
        }
        unawaited(refresh(context));
      },
    );
  }

  void retry() {
    unawaited(_ref.read(noticesControllerProvider.notifier).retry());
  }
}
