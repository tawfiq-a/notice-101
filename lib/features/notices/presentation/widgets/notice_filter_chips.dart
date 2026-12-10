import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notice101/core/constants/app_constants.dart';
import 'package:notice101/core/extensions/context_extensions.dart';
import 'package:notice101/core/theme/app_radius.dart';
import 'package:notice101/core/theme/app_spacing.dart';
import 'package:notice101/features/notices/domain/entities/notice.dart';
import 'package:notice101/features/notices/presentation/providers/notice_filter_provider.dart';
import 'package:notice101/features/notices/presentation/widgets/unread_badge.dart';

class NoticeFilterChips extends ConsumerWidget {
  const NoticeFilterChips({
    super.key,
    required this.totalCount,
    required this.unreadCount,
    required this.categoryCounts,
  });

  static const Key allKey = ValueKey('filter-all');
  static const Key unreadKey = ValueKey('filter-unread');

  static Key keyFor(NoticeFilter filter) => ValueKey('filter-${filter.name}');

  final int totalCount;
  final int unreadCount;
  final Map<NoticeCategory, int> categoryCounts;

  int _countFor(NoticeFilter filter) => switch (filter) {
    NoticeFilter.all => totalCount,
    NoticeFilter.unread => unreadCount,
    NoticeFilter.exams => categoryCounts[NoticeCategory.exams] ?? 0,
    NoticeFilter.classes => categoryCounts[NoticeCategory.classes] ?? 0,
    NoticeFilter.general => categoryCounts[NoticeCategory.general] ?? 0,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(noticeFilterControllerProvider);

    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final filter in NoticeFilter.values)
          _FilterChip(
            key: keyFor(filter),
            label: context.tr(filter.labelKey),
            semanticsHint: context.tr(filter.semanticsHintKey),
            count: _countFor(filter),
            selected: selected == filter,
            onTap: () => ref
                .read(noticeFilterControllerProvider.notifier)
                .select(filter),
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
