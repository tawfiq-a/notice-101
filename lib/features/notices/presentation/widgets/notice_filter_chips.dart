import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notice101/core/constants/app_constants.dart';
import 'package:notice101/core/extensions/context_extensions.dart';
import 'package:notice101/core/theme/app_radius.dart';
import 'package:notice101/core/theme/app_spacing.dart';
import 'package:notice101/features/notices/presentation/providers/notice_filter_provider.dart';
import 'package:notice101/features/notices/presentation/widgets/unread_badge.dart';

class NoticeFilterChips extends ConsumerWidget {
  const NoticeFilterChips({
    super.key,
    required this.totalCount,
    required this.unreadCount,
  });

  static const Key allKey = ValueKey('filter-all');
  static const Key unreadKey = ValueKey('filter-unread');

  final int totalCount;
  final int unreadCount;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(noticeFilterControllerProvider);

    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        _FilterChip(
          key: allKey,
          label: context.tr(NoticeFilter.all.labelKey),
          semanticsHint: context.tr(NoticeFilter.all.semanticsHintKey),
          count: totalCount,
          selected: selected == NoticeFilter.all,
          onTap: () => ref
              .read(noticeFilterControllerProvider.notifier)
              .select(NoticeFilter.all),
        ),
        _FilterChip(
          key: unreadKey,
          label: context.tr(NoticeFilter.unread.labelKey),
          semanticsHint: context.tr(NoticeFilter.unread.semanticsHintKey),
          count: unreadCount,
          selected: selected == NoticeFilter.unread,
          onTap: () => ref
              .read(noticeFilterControllerProvider.notifier)
              .select(NoticeFilter.unread),
        ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    super.key,
    required this.label,
    required this.semanticsHint,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String semanticsHint;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      hint: semanticsHint,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.allPill,
          child: AnimatedContainer(
            duration: AppConstants.chipSelectionDuration,
            curve: Curves.easeOutCubic,
            constraints: const BoxConstraints(minHeight: 40),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md + 2,
              vertical: AppSpacing.sm + 1,
            ),
            decoration: BoxDecoration(
              color: selected ? palette.primary : palette.surface,
              borderRadius: AppRadius.allPill,
              border: Border.all(
                color: selected ? palette.primary : palette.border,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: context.textStyles.labelLarge?.copyWith(
                    color: selected ? palette.onPrimary : palette.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm - 2),
                UnreadBadge(
                  label: '$count',
                  showDot: false,
                  backgroundColor: selected
                      ? palette.onPrimary.withValues(alpha: 0.22)
                      : palette.surfaceMuted,
                  foregroundColor: selected
                      ? palette.onPrimary
                      : palette.textTertiary,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
