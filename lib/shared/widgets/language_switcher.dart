import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notice101/core/constants/app_constants.dart';
import 'package:notice101/core/extensions/context_extensions.dart';
import 'package:notice101/core/localization/locale_provider.dart';
import 'package:notice101/core/theme/app_radius.dart';
import 'package:notice101/shared/models/app_locale.dart';

class LanguageSwitcher extends ConsumerWidget {
  const LanguageSwitcher({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final currentLocale = ref.watch(appLocaleProvider);

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: palette.surfaceMuted,
        borderRadius: AppRadius.allPill,
        border: Border.all(color: palette.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final locale in AppLocale.values)
            _LocaleOption(
              locale: locale,
              selected: locale == currentLocale,
              onTap: () =>
                  ref.read(localeControllerProvider.notifier).select(locale),
            ),
        ],
      ),
    );
  }
}

class _LocaleOption extends StatelessWidget {
  const _LocaleOption({
    required this.locale,
    required this.selected,
    required this.onTap,
  });

  final AppLocale locale;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final semanticsLabel = context.tr(
      locale == AppLocale.english
          ? 'a11y.languageEnglish'
          : 'a11y.languageBangla',
    );

    return Semantics(
      button: true,
      selected: selected,
      label: semanticsLabel,
      child: Tooltip(
        message: locale.label,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: AppRadius.allPill,
            child: AnimatedContainer(
              duration: AppConstants.chipSelectionDuration,
              curve: Curves.easeOutCubic,
              constraints: const BoxConstraints(minWidth: 44, minHeight: 38),
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              decoration: BoxDecoration(
                color: selected ? palette.surface : Colors.transparent,
                borderRadius: AppRadius.allPill,
                boxShadow: selected
                    ? [
                        BoxShadow(
                          color: palette.shadow,
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : null,
              ),
              child: Text(
                locale.shortLabel,
                style: context.textStyles.labelMedium?.copyWith(
                  color: selected ? palette.primary : palette.textTertiary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
