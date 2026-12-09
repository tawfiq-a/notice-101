import 'dart:ui';

enum AppLocale {
  english(code: 'en', label: 'English', shortLabel: 'EN'),
  bangla(code: 'bn', label: 'বাংলা', shortLabel: 'বাং');

  const AppLocale({
    required this.code,
    required this.label,
    required this.shortLabel,
  });

  final String code;

  final String label;

  final String shortLabel;

  Locale get locale => Locale(code);

  static AppLocale fromCode(String? code) => values.firstWhere(
    (locale) => locale.code == code,
    orElse: () => AppLocale.english,
  );
}
