import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notice101/core/theme/app_spacing.dart';
import 'package:notice101/features/notices/presentation/controllers/notice_board_actions.dart';
import 'package:notice101/features/notices/presentation/controllers/notice_controller.dart';
import 'package:notice101/features/notices/presentation/providers/notice_filter_provider.dart';
import 'package:notice101/features/notices/presentation/providers/notice_provider.dart';
import 'package:notice101/features/notices/presentation/widgets/notice_board_content.dart';
import 'package:notice101/features/notices/presentation/widgets/notice_filter_chips.dart';
import 'package:notice101/features/notices/presentation/widgets/notice_header.dart';
import 'package:notice101/shared/widgets/app_scaffold.dart';

class NoticesScreen extends ConsumerWidget {
  const NoticesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final noticesAsync = ref.watch(noticesControllerProvider);
    final unreadCount = ref.watch(unreadNoticeCountProvider);
    final categoryCounts = ref.watch(categoryNoticeCountsProvider);
    final totalCount = ref.watch(totalNoticeCountProvider);
    final filter = ref.watch(noticeFilterControllerProvider);
    final visible = ref.watch(visibleNoticesProvider);
    final hasData = noticesAsync.hasValue;
    final actions = NoticeBoardActions(ref);

    return AppScaffold(
      safeAreaBottom: false,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NoticeHeader(
            unreadCount: hasData ? unreadCount : null,
            isMarkingAll: noticesAsync.value?.isMarkingAll ?? false,
            onMarkAllRead: () => unawaited(actions.markAllAsRead(context)),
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
              categoryCounts: categoryCounts,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Expanded(
            child: NoticeBoardContent(
              noticesAsync: noticesAsync,
              visibleNotices: visible,
              filter: filter,
              onNoticeTap: (notice) =>
                  unawaited(actions.handleNoticeTap(context, notice)),
              onRefresh: () => actions.refresh(context),
              onRetry: actions.retry,
            ),
          ),
        ],
      ),
    );
  }
}
