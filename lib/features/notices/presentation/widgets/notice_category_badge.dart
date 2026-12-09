import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:notice101/core/extensions/context_extensions.dart';
import 'package:notice101/core/theme/app_colors.dart';
import 'package:notice101/core/theme/app_radius.dart';
import 'package:notice101/features/notices/domain/entities/notice.dart';

class NoticeCategoryBadge extends StatelessWidget {
  const NoticeCategoryBadge({super.key, required this.category});

  final NoticeCategory category;

  @override
  Widget build(BuildContext context) {
    final colors = CategoryColors.of(
      category.tone,
      Theme.of(context).brightness,
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: AppRadius.allSm,
      ),
      child: Text(
        context.tr(category.translationKey),
        style: context.textStyles.labelMedium?.copyWith(
          color: colors.foreground,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.1,
        ),
      ),
    );
  }
}

extension NoticeCategoryToneX on NoticeCategory {
  AppCategoryTone get tone => switch (this) {
    NoticeCategory.academic => AppCategoryTone.academic,
    NoticeCategory.exam => AppCategoryTone.exam,
    NoticeCategory.event => AppCategoryTone.event,
    NoticeCategory.general => AppCategoryTone.general,
    NoticeCategory.urgent => AppCategoryTone.urgent,
  };
}
