import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notice101/app/app_providers.dart';
import 'package:notice101/core/extensions/context_extensions.dart';
import 'package:notice101/core/theme/app_radius.dart';
import 'package:notice101/core/theme/app_spacing.dart';

class DebugToolsSheet extends ConsumerWidget {
  const DebugToolsSheet({super.key});

  static const Key failNextGetKey = ValueKey('dev-fail-next-get');
  static const Key failNextSaveKey = ValueKey('dev-fail-next-save');
  static const Key emptyListKey = ValueKey('dev-empty-list');

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const DebugToolsSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final flags = ref.watch(appDependenciesProvider).debugFailureFlags;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.sm,
          AppSpacing.xl,
          AppSpacing.xl,
        ),
        child: ListenableBuilder(
          listenable: flags,
          builder: (context, _) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: palette.border,
                      borderRadius: AppRadius.allPill,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        context.tr('dev.title'),
                        style: context.textStyles.titleLarge,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded, size: 20),
                      tooltip: context.tr('actions.close'),
                      style: IconButton.styleFrom(
                        foregroundColor: palette.textSecondary,
                      ),
                    ),
                  ],
                ),
                Text(
                  context.tr('dev.subtitle'),
                  style: context.textStyles.bodySmall?.copyWith(
                    color: palette.textSecondary,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                _DebugSwitchTile(
                  key: failNextGetKey,
                  title: context.tr('dev.failNextGet'),
                  description: context.tr('dev.failNextGetDescription'),
                  value: flags.failNextGet,
                  onChanged: (value) => flags.failNextGet = value,
                ),
                _DebugSwitchTile(
                  key: failNextSaveKey,
                  title: context.tr('dev.failNextSave'),
                  description: context.tr('dev.failNextSaveDescription'),
                  value: flags.failNextSave,
                  onChanged: (value) => flags.failNextSave = value,
                ),
                _DebugSwitchTile(
                  key: emptyListKey,
                  title: context.tr('dev.emptyList'),
                  description: context.tr('dev.emptyListDescription'),
                  value: flags.returnEmptyNotices,
                  onChanged: (value) => flags.returnEmptyNotices = value,
                ),
                const SizedBox(height: AppSpacing.sm),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: palette.surfaceMuted,
                    borderRadius: AppRadius.allMd,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.timer_outlined,
                        size: 20,
                        color: palette.primary,
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.tr('dev.delay'),
                              style: context.textStyles.labelLarge,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              context.tr('dev.delayDescription'),
                              style: context.textStyles.bodySmall?.copyWith(
                                color: palette.textSecondary,
                                height: 1.45,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _DebugSwitchTile extends StatelessWidget {
  const _DebugSwitchTile({
    super.key,
    required this.title,
    required this.description,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String description;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: context.textStyles.titleSmall),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: context.textStyles.bodySmall?.copyWith(
                    color: palette.textSecondary,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Switch.adaptive(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}
