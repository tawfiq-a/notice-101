import 'package:flutter/material.dart';

abstract final class AppColors {
  static const Color primary = Color(0xFF0891B2);
  static const Color primaryLight = Color(0xFFE6F6FA);
  static const Color brandInk = Color(0xFF0F2530);
  static const Color brandError = Color(0xFFE5484D);

  static const Color lightBackground = Color(0xFFF5F8F9);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceMuted = Color(0xFFEDF2F4);
  static const Color lightBorder = Color(0xFFE3EAED);
  static const Color lightTextPrimary = brandInk;
  static const Color lightTextSecondary = Color(0xFF5A6F78);
  static const Color lightTextTertiary = Color(0xFF8A9CA4);
  static const Color lightUnreadSurface = Color(0xFFF0FAFC);
  static const Color lightUnreadBorder = Color(0xFFBFE7F0);
  static const Color lightError = brandError;
  static const Color lightErrorSoft = Color(0xFFFDECEC);
  static const Color lightSuccess = Color(0xFF1B8F5A);
  static const Color lightSuccessSoft = Color(0xFFE7F6EE);
  static const Color lightWarning = Color(0xFFB45309);
  static const Color lightWarningSoft = Color(0xFFFDF3E3);
  static const Color lightDisabled = Color(0xFFB9C6CB);
  static const Color lightSkeletonBase = Color(0xFFE8EEF1);
  static const Color lightSkeletonHighlight = Color(0xFFF4F8FA);
  static const Color lightShadow = Color(0x140F2530);

  static const Color darkBackground = Color(0xFF0A1316);
  static const Color darkSurface = Color(0xFF121E23);
  static const Color darkSurfaceMuted = Color(0xFF18272D);
  static const Color darkBorder = Color(0xFF23343B);
  static const Color darkPrimary = Color(0xFF35B6D1);
  static const Color darkPrimarySoft = Color(0xFF0F2B34);
  static const Color darkOnPrimary = Color(0xFF04212A);
  static const Color darkTextPrimary = Color(0xFFE8F2F4);
  static const Color darkTextSecondary = Color(0xFFA2B5BC);
  static const Color darkTextTertiary = Color(0xFF7B8F96);
  static const Color darkUnreadSurface = Color(0xFF10242B);
  static const Color darkUnreadBorder = Color(0xFF1C4450);
  static const Color darkError = Color(0xFFFF6B70);
  static const Color darkErrorSoft = Color(0xFF2B1517);
  static const Color darkSuccess = Color(0xFF3CCB8C);
  static const Color darkSuccessSoft = Color(0xFF0F2A20);
  static const Color darkWarning = Color(0xFFF3B562);
  static const Color darkWarningSoft = Color(0xFF2B2113);
  static const Color darkDisabled = Color(0xFF455A62);
  static const Color darkSkeletonBase = Color(0xFF17262C);
  static const Color darkSkeletonHighlight = Color(0xFF1E3138);
  static const Color darkShadow = Color(0x33000000);
}

@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.background,
    required this.surface,
    required this.surfaceMuted,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.primary,
    required this.primarySoft,
    required this.onPrimary,
    required this.unreadSurface,
    required this.unreadBorder,
    required this.error,
    required this.errorSoft,
    required this.success,
    required this.successSoft,
    required this.warning,
    required this.warningSoft,
    required this.disabled,
    required this.skeletonBase,
    required this.skeletonHighlight,
    required this.shadow,
  });

  final Color background;
  final Color surface;
  final Color surfaceMuted;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color primary;
  final Color primarySoft;
  final Color onPrimary;
  final Color unreadSurface;
  final Color unreadBorder;
  final Color error;
  final Color errorSoft;
  final Color success;
  final Color successSoft;
  final Color warning;
  final Color warningSoft;
  final Color disabled;
  final Color skeletonBase;
  final Color skeletonHighlight;
  final Color shadow;

  static const AppPalette light = AppPalette(
    background: AppColors.lightBackground,
    surface: AppColors.lightSurface,
    surfaceMuted: AppColors.lightSurfaceMuted,
    border: AppColors.lightBorder,
    textPrimary: AppColors.lightTextPrimary,
    textSecondary: AppColors.lightTextSecondary,
    textTertiary: AppColors.lightTextTertiary,
    primary: AppColors.primary,
    primarySoft: AppColors.primaryLight,
    onPrimary: Colors.white,
    unreadSurface: AppColors.lightUnreadSurface,
    unreadBorder: AppColors.lightUnreadBorder,
    error: AppColors.lightError,
    errorSoft: AppColors.lightErrorSoft,
    success: AppColors.lightSuccess,
    successSoft: AppColors.lightSuccessSoft,
    warning: AppColors.lightWarning,
    warningSoft: AppColors.lightWarningSoft,
    disabled: AppColors.lightDisabled,
    skeletonBase: AppColors.lightSkeletonBase,
    skeletonHighlight: AppColors.lightSkeletonHighlight,
    shadow: AppColors.lightShadow,
  );

  static const AppPalette dark = AppPalette(
    background: AppColors.darkBackground,
    surface: AppColors.darkSurface,
    surfaceMuted: AppColors.darkSurfaceMuted,
    border: AppColors.darkBorder,
    textPrimary: AppColors.darkTextPrimary,
    textSecondary: AppColors.darkTextSecondary,
    textTertiary: AppColors.darkTextTertiary,
    primary: AppColors.darkPrimary,
    primarySoft: AppColors.darkPrimarySoft,
    onPrimary: AppColors.darkOnPrimary,
    unreadSurface: AppColors.darkUnreadSurface,
    unreadBorder: AppColors.darkUnreadBorder,
    error: AppColors.darkError,
    errorSoft: AppColors.darkErrorSoft,
    success: AppColors.darkSuccess,
    successSoft: AppColors.darkSuccessSoft,
    warning: AppColors.darkWarning,
    warningSoft: AppColors.darkWarningSoft,
    disabled: AppColors.darkDisabled,
    skeletonBase: AppColors.darkSkeletonBase,
    skeletonHighlight: AppColors.darkSkeletonHighlight,
    shadow: AppColors.darkShadow,
  );

  @override
  AppPalette copyWith({
    Color? background,
    Color? surface,
    Color? surfaceMuted,
    Color? border,
    Color? textPrimary,
    Color? textSecondary,
    Color? textTertiary,
    Color? primary,
    Color? primarySoft,
    Color? onPrimary,
    Color? unreadSurface,
    Color? unreadBorder,
    Color? error,
    Color? errorSoft,
    Color? success,
    Color? successSoft,
    Color? warning,
    Color? warningSoft,
    Color? disabled,
    Color? skeletonBase,
    Color? skeletonHighlight,
    Color? shadow,
  }) {
    return AppPalette(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      border: border ?? this.border,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textTertiary: textTertiary ?? this.textTertiary,
      primary: primary ?? this.primary,
      primarySoft: primarySoft ?? this.primarySoft,
      onPrimary: onPrimary ?? this.onPrimary,
      unreadSurface: unreadSurface ?? this.unreadSurface,
      unreadBorder: unreadBorder ?? this.unreadBorder,
      error: error ?? this.error,
      errorSoft: errorSoft ?? this.errorSoft,
      success: success ?? this.success,
      successSoft: successSoft ?? this.successSoft,
      warning: warning ?? this.warning,
      warningSoft: warningSoft ?? this.warningSoft,
      disabled: disabled ?? this.disabled,
      skeletonBase: skeletonBase ?? this.skeletonBase,
      skeletonHighlight: skeletonHighlight ?? this.skeletonHighlight,
      shadow: shadow ?? this.shadow,
    );
  }

  @override
  AppPalette lerp(covariant AppPalette? other, double t) {
    if (other == null) return this;
    Color blend(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppPalette(
      background: blend(background, other.background),
      surface: blend(surface, other.surface),
      surfaceMuted: blend(surfaceMuted, other.surfaceMuted),
      border: blend(border, other.border),
      textPrimary: blend(textPrimary, other.textPrimary),
      textSecondary: blend(textSecondary, other.textSecondary),
      textTertiary: blend(textTertiary, other.textTertiary),
      primary: blend(primary, other.primary),
      primarySoft: blend(primarySoft, other.primarySoft),
      onPrimary: blend(onPrimary, other.onPrimary),
      unreadSurface: blend(unreadSurface, other.unreadSurface),
      unreadBorder: blend(unreadBorder, other.unreadBorder),
      error: blend(error, other.error),
      errorSoft: blend(errorSoft, other.errorSoft),
      success: blend(success, other.success),
      successSoft: blend(successSoft, other.successSoft),
      warning: blend(warning, other.warning),
      warningSoft: blend(warningSoft, other.warningSoft),
      disabled: blend(disabled, other.disabled),
      skeletonBase: blend(skeletonBase, other.skeletonBase),
      skeletonHighlight: blend(skeletonHighlight, other.skeletonHighlight),
      shadow: blend(shadow, other.shadow),
    );
  }
}

enum AppCategoryTone { academic, exam, event, general, urgent }

@immutable
class CategoryColors {
  const CategoryColors({required this.foreground, required this.background});

  final Color foreground;
  final Color background;

  static CategoryColors of(AppCategoryTone tone, Brightness brightness) =>
      brightness == Brightness.dark ? _dark[tone]! : _light[tone]!;

  static const Map<AppCategoryTone, CategoryColors> _light = {
    AppCategoryTone.academic: CategoryColors(
      foreground: Color(0xFF046F88),
      background: AppColors.primaryLight,
    ),
    AppCategoryTone.exam: CategoryColors(
      foreground: Color(0xFF9A5B00),
      background: Color(0xFFFDF3E3),
    ),
    AppCategoryTone.event: CategoryColors(
      foreground: Color(0xFF6D28D9),
      background: Color(0xFFF2ECFE),
    ),
    AppCategoryTone.general: CategoryColors(
      foreground: Color(0xFF475569),
      background: Color(0xFFEEF2F6),
    ),
    AppCategoryTone.urgent: CategoryColors(
      foreground: Color(0xFFC62A30),
      background: Color(0xFFFDECEC),
    ),
  };

  static const Map<AppCategoryTone, CategoryColors> _dark = {
    AppCategoryTone.academic: CategoryColors(
      foreground: Color(0xFF7CD8EC),
      background: AppColors.darkPrimarySoft,
    ),
    AppCategoryTone.exam: CategoryColors(
      foreground: Color(0xFFF3B562),
      background: AppColors.darkWarningSoft,
    ),
    AppCategoryTone.event: CategoryColors(
      foreground: Color(0xFFC4A7FF),
      background: Color(0xFF241B3A),
    ),
    AppCategoryTone.general: CategoryColors(
      foreground: Color(0xFFA9BAC6),
      background: Color(0xFF1B262C),
    ),
    AppCategoryTone.urgent: CategoryColors(
      foreground: Color(0xFFFF8A8E),
      background: AppColors.darkErrorSoft,
    ),
  };
}
