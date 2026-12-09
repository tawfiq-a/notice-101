import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:notice101/core/extensions/context_extensions.dart';
import 'package:notice101/core/widgets/app_empty_view.dart';
import 'package:notice101/features/notices/presentation/providers/notice_filter_provider.dart';

class NoticeEmptyState extends StatelessWidget {
  const NoticeEmptyState({super.key, required this.filter});

  static const Key allKey = ValueKey('notice-empty-all');
  static const Key unreadKey = ValueKey('notice-empty-unread');

  final NoticeFilter filter;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isUnreadFilter = filter == NoticeFilter.unread;

    return AppEmptyView(
      key: isUnreadFilter ? unreadKey : allKey,
      icon: isUnreadFilter ? Icons.done_all_rounded : Icons.inbox_outlined,
      accentColor: isUnreadFilter ? palette.success : palette.primary,
      title: context.tr(
        isUnreadFilter ? 'empty.unread.title' : 'empty.all.title',
      ),
      description: context.tr(
        isUnreadFilter ? 'empty.unread.description' : 'empty.all.description',
      ),
    );
  }
}
