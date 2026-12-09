import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notice101/core/errors/app_failure.dart';
import 'package:notice101/core/extensions/context_extensions.dart';
import 'package:notice101/features/notices/domain/entities/notice.dart';
import 'package:notice101/features/notices/presentation/controllers/notice_controller.dart';
import 'package:notice101/features/notices/presentation/providers/notice_filter_provider.dart';
import 'package:notice101/features/notices/presentation/widgets/notice_empty_state.dart';
import 'package:notice101/features/notices/presentation/widgets/notice_error_state.dart';
import 'package:notice101/features/notices/presentation/widgets/notice_list.dart';
import 'package:notice101/features/notices/presentation/widgets/notice_skeleton.dart';

class NoticeBoardContent extends StatelessWidget {
  const NoticeBoardContent({
    super.key,
    required this.noticesAsync,
    required this.visibleNotices,
    required this.filter,
    required this.onNoticeTap,
    required this.onRefresh,
    required this.onRetry,
  });

  final AsyncValue<NoticesState> noticesAsync;
  final List<Notice> visibleNotices;
  final NoticeFilter filter;
  final ValueChanged<Notice> onNoticeTap;
  final Future<void> Function() onRefresh;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final isInitialLoad = noticesAsync.isLoading && !noticesAsync.hasValue;
    if (isInitialLoad) {
      return const NoticeSkeletonList();
    }

    return noticesAsync.when(
      loading: () => const NoticeSkeletonList(),
      error: (error, _) => RefreshableContent(
        onRefresh: onRefresh,
        child: NoticeErrorState(
          failure: error is AppFailure
              ? error
              : AppFailure.unexpected(debugMessage: '$error'),
          onRetry: onRetry,
        ),
      ),
      data: (state) {
        if (state.notices.isEmpty) {
          return RefreshableContent(
            onRefresh: onRefresh,
            child: const NoticeEmptyState(filter: NoticeFilter.all),
          );
        }

        if (visibleNotices.isEmpty) {
          return RefreshableContent(
            onRefresh: onRefresh,
            child: const NoticeEmptyState(filter: NoticeFilter.unread),
          );
        }

        return RefreshIndicator(
          onRefresh: onRefresh,
          color: context.palette.primary,
          backgroundColor: context.palette.surface,
          child: NoticeList(notices: visibleNotices, onNoticeTap: onNoticeTap),
        );
      },
    );
  }
}

class RefreshableContent extends StatelessWidget {
  const RefreshableContent({
    super.key,
    required this.onRefresh,
    required this.child,
  });

  final Future<void> Function() onRefresh;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      color: context.palette.primary,
      backgroundColor: context.palette.surface,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: child,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
