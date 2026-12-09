abstract final class AppConstants {
  static const String appName = 'Notice 101';

  static const String mockNoticesAsset = 'assets/data/notices.json';

  static const int mockGetDelayMs = int.fromEnvironment(
    'MOCK_GET_DELAY_MS',
    defaultValue: 5000,
  );

  static const int mockSaveDelayMs = int.fromEnvironment(
    'MOCK_SAVE_DELAY_MS',
    defaultValue: 900,
  );

  static const Duration cardExpansionDuration = Duration(milliseconds: 260);
  static const Duration chipSelectionDuration = Duration(milliseconds: 180);
  static const Duration snackBarDuration = Duration(seconds: 8);
  static const int skeletonPlaceholderCount = 5;

  static const String fallbackLanguageCode = 'en';
}
