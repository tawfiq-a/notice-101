import 'package:flutter/material.dart';
import 'package:notice101/core/constants/app_constants.dart';
import 'package:notice101/core/extensions/context_extensions.dart';
import 'package:notice101/core/theme/app_radius.dart';
import 'package:notice101/core/theme/app_spacing.dart';

class NoticeSkeletonList extends StatefulWidget {
  const NoticeSkeletonList({super.key});

  static const Key listKey = ValueKey('notice-skeleton-list');

  @override
  State<NoticeSkeletonList> createState() => _NoticeSkeletonListState();
}

class _NoticeSkeletonListState extends State<NoticeSkeletonList>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  late final Animation<double> _opacity = Tween<double>(
    begin: 0.45,
    end: 1,
  ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      key: NoticeSkeletonList.listKey,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screen,
        AppSpacing.sm,
        AppSpacing.screen,
        AppSpacing.xxxl,
      ),
      itemCount: AppConstants.skeletonPlaceholderCount,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
      itemBuilder: (_, _) =>
          FadeTransition(opacity: _opacity, child: const NoticeSkeletonCard()),
    );
  }
}

class NoticeSkeletonCard extends StatelessWidget {
  const NoticeSkeletonCard({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: AppRadius.allLg,
        border: Border.all(color: palette.border),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _Bar(width: 68, height: 20, radius: AppRadius.sm),
              SizedBox(width: AppSpacing.sm),
              _Bar(width: 44, height: 11, radius: AppRadius.sm),
              Spacer(),
              _Bar(width: 34, height: 11, radius: AppRadius.sm),
            ],
          ),
          SizedBox(height: AppSpacing.md),
          _Bar(width: double.infinity, height: 15, radius: AppRadius.sm),
          SizedBox(height: AppSpacing.sm),
          FractionallySizedBox(
            widthFactor: 0.62,
            alignment: Alignment.centerLeft,
            child: _Bar(
              width: double.infinity,
              height: 15,
              radius: AppRadius.sm,
            ),
          ),
          SizedBox(height: AppSpacing.md + 2),
          _Bar(width: 96, height: 10, radius: AppRadius.sm),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.width, required this.height, this.radius});

  final double width;
  final double height;
  final double? radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: context.palette.skeletonBase,
        borderRadius: BorderRadius.circular(radius ?? AppRadius.sm),
      ),
    );
  }
}
