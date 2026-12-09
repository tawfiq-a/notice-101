import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:notice101/core/constants/app_constants.dart';
import 'package:notice101/core/extensions/context_extensions.dart';
import 'package:notice101/core/extensions/date_time_extensions.dart';
import 'package:notice101/core/theme/app_radius.dart';
import 'package:notice101/core/theme/app_spacing.dart';
import 'package:notice101/features/notices/domain/entities/notice.dart';
import 'package:notice101/features/notices/presentation/widgets/notice_category_badge.dart';

class NoticeCard extends StatelessWidget {
  const NoticeCard({
    super.key,
    required this.notice,
    required this.isExpanded,
    required this.onTap,
  });

  static Key keyFor(String noticeId) => ValueKey('notice-card-$noticeId');

  final Notice notice;
  final bool isExpanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isUnread = notice.isUnread;
    final languageCode = Localizations.localeOf(context).languageCode;
    final attachmentFileName = notice.attachmentFileName;

    return Semantics(
      container: true,
      button: true,
      hint: context.tr(isExpanded ? 'notice.collapse' : 'notice.expand'),
      child: AnimatedContainer(
        duration: AppConstants.cardExpansionDuration,
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: isUnread ? palette.unreadSurface : palette.surface,
          borderRadius: AppRadius.allLg,
          border: Border.all(
            color: isUnread ? palette.unreadBorder : palette.border,
          ),
          boxShadow: [
            BoxShadow(
              color: palette.shadow,
              blurRadius: 16,
              offset: const Offset(0, 6),
              spreadRadius: -4,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: AppRadius.allLg,
          child: Stack(
            children: [
              if (isUnread)
                Positioned(
                  left: 0,
                  top: AppSpacing.md,
                  bottom: AppSpacing.md,
                  width: 3,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: palette.primary,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onTap,
                  borderRadius: AppRadius.allLg,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg + 2,
                      AppSpacing.lg,
                      AppSpacing.lg,
                      AppSpacing.md,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _CardHeader(notice: notice, isExpanded: isExpanded),
                        const SizedBox(height: AppSpacing.md - 2),
                        Text(
                          notice.titleFor(languageCode),
                          style: context.textStyles.titleMedium?.copyWith(
                            color: isUnread
                                ? palette.textPrimary
                                : palette.textSecondary,
                            fontWeight: isUnread
                                ? FontWeight.w700
                                : FontWeight.w500,
                            height: 1.35,
                          ),
                        ),
                        AnimatedSize(
                          duration: AppConstants.cardExpansionDuration,
                          curve: Curves.easeOutCubic,
                          alignment: Alignment.topCenter,
                          child: isExpanded
                              ? Padding(
                                  padding: const EdgeInsets.only(
                                    top: AppSpacing.md,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        notice.bodyFor(languageCode),
                                        style: context.textStyles.bodyMedium
                                            ?.copyWith(
                                              color: palette.textSecondary,
                                              height: 1.68,
                                            ),
                                      ),
                                      if (attachmentFileName != null)
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            top: AppSpacing.md,
                                          ),
                                          child: _AttachmentIndicator(
                                            fileName: attachmentFileName,
                                          ),
                                        ),
                                    ],
                                  ),
                                )
                              : const SizedBox(width: double.infinity),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CardHeader extends StatelessWidget {
  const _CardHeader({required this.notice, required this.isExpanded});

  final Notice notice;
  final bool isExpanded;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isUnread = notice.isUnread;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (isUnread) ...[
          Semantics(
            label: context.tr('a11y.unreadNotice'),
            child: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: palette.primary,
                shape: BoxShape.circle,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
        NoticeCategoryBadge(category: notice.category),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            notice.publishedAt.toRelativeLabel(context),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.textStyles.bodySmall?.copyWith(
              color: palette.textTertiary,
            ),
          ),
        ),
        if (isUnread) ...[
          const SizedBox(width: AppSpacing.xs),
          const _NewBadge(),
        ],
        const SizedBox(width: AppSpacing.xs),
        AnimatedRotation(
          turns: isExpanded ? 0.5 : 0,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          child: Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 20,
            color: isUnread ? palette.primary : palette.textTertiary,
          ),
        ),
      ],
    );
  }
}

class _NewBadge extends StatelessWidget {
  const _NewBadge();

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs + 2,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: palette.primary,
        borderRadius: AppRadius.allSm,
      ),
      child: Text(
        context.tr('notice.new'),
        style: context.textStyles.labelSmall?.copyWith(
          color: palette.onPrimary,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

class _AttachmentIndicator extends StatelessWidget {
  const _AttachmentIndicator({required this.fileName});

  final String fileName;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm + 2,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: palette.surfaceMuted,
        borderRadius: AppRadius.allSm,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.attach_file_rounded, size: 14, color: palette.primary),
          const SizedBox(width: AppSpacing.xs + 2),
          Flexible(
            child: Text(
              '${context.tr('notice.attachment')} · $fileName',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.textStyles.labelMedium?.copyWith(
                color: palette.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
