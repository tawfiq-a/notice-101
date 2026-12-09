import 'package:flutter/material.dart';
import 'package:notice101/core/extensions/context_extensions.dart';
import 'package:notice101/core/theme/app_radius.dart';
import 'package:notice101/core/theme/app_spacing.dart';

class UnreadBadge extends StatelessWidget {
  const UnreadBadge({
    super.key,
    required this.label,
    this.showDot = true,
    this.backgroundColor,
    this.foregroundColor,
    this.dotColor,
    this.padding = const EdgeInsets.symmetric(
      horizontal: AppSpacing.sm + 2,
      vertical: AppSpacing.sm + 2,
    ),
  });

  final String label;
  final bool showDot;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final Color? dotColor;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final foreground = foregroundColor ?? palette.primary;

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor ?? palette.primarySoft,
        borderRadius: AppRadius.allPill,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDot) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: dotColor ?? foreground,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            softWrap: false,
            style: context.textStyles.labelMedium?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
