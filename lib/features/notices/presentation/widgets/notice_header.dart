import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notice101/core/extensions/context_extensions.dart';
import 'package:notice101/core/theme/app_radius.dart';
import 'package:notice101/core/theme/app_spacing.dart';
import 'package:notice101/core/theme/theme_provider.dart';
import 'package:notice101/core/widgets/app_loading_indicator.dart';
import 'package:notice101/features/notices/presentation/widgets/unread_badge.dart';
import 'package:notice101/shared/widgets/debug_tools_sheet.dart';
import 'package:notice101/shared/widgets/language_switcher.dart';

class NoticeHeader extends ConsumerWidget {
  const NoticeHeader({
    super.key,
    required this.unreadCount,
    required this.isMarkingAll,
    required this.onMarkAllRead,
  });

  static const Key markAllReadKey = ValueKey('mark-all-read');
  static const Key themeToggleKey = ValueKey('theme-toggle');
  static const Key debugToolsKey = ValueKey('debug-tools');

  final int? unreadCount;
  final bool isMarkingAll;
  final VoidCallback onMarkAllRead;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final isDark = context.isDarkMode;
    final count = unreadCount;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screen,
        AppSpacing.sm,
        AppSpacing.screen,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: palette.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm - 2),
                        Text(
                          context.tr('app.name').toUpperCase(),
                          style: context.textStyles.labelSmall?.copyWith(
                            color: palette.textTertiary,
                            letterSpacing: 1.4,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm - 2),
                    Text(
                      context.tr('app.title'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textStyles.headlineMedium?.copyWith(
                        color: palette.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      context.tr('app.subtitle'),
                      style: context.textStyles.bodyMedium?.copyWith(
                        color: palette.textSecondary,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              const Padding(
                padding: EdgeInsets.only(top: AppSpacing.lg),
                child: LanguageSwitcher(),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Flexible(
                child: count == null
                    ? Container(
                        width: 88,
                        height: 26,
                        decoration: BoxDecoration(
                          color: palette.surfaceMuted,
                          borderRadius: AppRadius.allPill,
                        ),
                      )
                    : UnreadBadge(
                        label: context.tr(
                          'header.unreadCount',
                          namedArgs: {'count': '$count'},
                        ),
                        showDot: count > 0,
                        backgroundColor: count > 0
                            ? palette.primarySoft
                            : palette.successSoft,
                        foregroundColor: count > 0
                            ? palette.primary
                            : palette.success,
                        dotColor: palette.success,
                      ),
              ),
              const Spacer(),
              Flexible(
                flex: 3,
                child: TextButton.icon(
                  key: markAllReadKey,
                  onPressed: count != null && count > 0 && !isMarkingAll
                      ? onMarkAllRead
                      : null,
                  icon: isMarkingAll
                      ? const AppLoadingIndicator(size: 14, strokeWidth: 2)
                      : const Icon(Icons.done_all_rounded, size: 17),
                  label: Text(
                    context.tr(
                      isMarkingAll
                          ? 'header.markingAllRead'
                          : 'header.markAllRead',
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  style: TextButton.styleFrom(
                    foregroundColor: palette.primary,
                    textStyle: context.textStyles.labelLarge?.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                    ),
                    minimumSize: const Size(0, 40),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.xxs),
              _HeaderIconButton(
                key: themeToggleKey,
                icon: isDark
                    ? Icons.light_mode_rounded
                    : Icons.dark_mode_rounded,
                tooltip: context.tr(
                  isDark ? 'header.switchToLight' : 'header.switchToDark',
                ),
                onPressed: () => ref
                    .read(themeModeControllerProvider.notifier)
                    .toggle(currentBrightness: Theme.of(context).brightness),
              ),
              if (kDebugMode) ...[
                const SizedBox(width: AppSpacing.xs),
                _HeaderIconButton(
                  key: debugToolsKey,
                  icon: Icons.bug_report_outlined,
                  tooltip: context.tr('header.developerTools'),
                  muted: true,
                  onPressed: () => DebugToolsSheet.show(context),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  const _HeaderIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.muted = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return IconButton(
      onPressed: onPressed,
      icon: Icon(icon, size: 19),
      tooltip: tooltip,
      style: IconButton.styleFrom(
        foregroundColor: muted ? palette.textTertiary : palette.textSecondary,
        backgroundColor: palette.surface,
        side: BorderSide(color: palette.border),
        minimumSize: const Size(40, 40),
        maximumSize: const Size(40, 40),
        padding: EdgeInsets.zero,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.allMd),
      ),
    );
  }
}
