abstract final class ApiConstants {
  static const String baseUrl = 'https://api.notice101.example.edu/v1';

  static const String notices = '/notices';
  static const String noticesReadAll = '/notices/read-all';

  static const String unreadFilter = 'unread';
  static const String filterQueryParameter = 'filter';

  static String noticeRead(String noticeId) => '$notices/$noticeId/read';

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 20);
}
