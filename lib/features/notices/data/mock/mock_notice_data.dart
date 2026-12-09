import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:notice101/core/constants/app_constants.dart';
import 'package:notice101/core/utils/logger.dart';

abstract final class MockNoticeData {
  static const AppLogger _logger = AppLogger('MockNoticeData');

  static Future<List<Map<String, dynamic>>> load() async {
    try {
      final raw = await rootBundle.loadString(AppConstants.mockNoticesAsset);
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Mock data must be a JSON object');
      }

      final notices = decoded['notices'];
      if (notices is! List<dynamic>) {
        throw const FormatException('Mock data is missing the notices array');
      }

      return notices
          .whereType<Map<String, dynamic>>()
          .map(Map<String, dynamic>.from)
          .toList(growable: false);
    } on Object catch (error, stackTrace) {
      _logger.error('Unable to load mock notices', error, stackTrace);
      return const <Map<String, dynamic>>[];
    }
  }
}
