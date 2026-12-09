import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notice101/core/theme/app_spacing.dart';
import 'package:notice101/features/notices/domain/entities/notice.dart';
import 'package:notice101/features/notices/presentation/providers/notice_provider.dart';
import 'package:notice101/features/notices/presentation/widgets/notice_card.dart';

class NoticeList extends ConsumerWidget {
  const NoticeList({
    super.key,
    required this.notices,
    required this.onNoticeTap,
  });

  static const Key listKey = ValueKey('notice-list');

  final List<Notice> notices;
  final ValueChanged<Notice> onNoticeTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final expandedNoticeId = ref.watch(expandedNoticeControllerProvider);

    return ListView.separated(
      key: listKey,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screen,
        AppSpacing.sm,
        AppSpacing.screen,
        AppSpacing.xxxl,
      ),
      itemCount: notices.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
      itemBuilder: (context, index) {
        final notice = notices[index];
        return NoticeCard(
          key: NoticeCard.keyFor(notice.id),
          notice: notice,
          isExpanded: expandedNoticeId == notice.id,
          onTap: () => onNoticeTap(notice),
        );
      },
    );
  }
}
