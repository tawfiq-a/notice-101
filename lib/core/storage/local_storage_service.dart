import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:notice101/core/constants/storage_keys.dart';
import 'package:notice101/core/errors/app_exception.dart';
import 'package:notice101/core/utils/logger.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageService {
  LocalStorageService._(this._preferences, this._readStates, this._themeMode);

  static const AppLogger _logger = AppLogger('Storage');

  final SharedPreferences _preferences;
  Map<String, bool> _readStates;
  ThemeMode? _themeMode;

  static Future<LocalStorageService> create() async {
    final preferences = await SharedPreferences.getInstance();
    return LocalStorageService._(
      preferences,
      _decodeReadStates(preferences.getString(StorageKeys.noticeReadStates)),
      _decodeThemeMode(preferences.getString(StorageKeys.themeMode)),
    );
  }

  Map<String, bool> get readStates => Map.unmodifiable(_readStates);

  ThemeMode? get themeMode => _themeMode;

  String? get localeCode {
    final code = _preferences.getString(StorageKeys.localeCode);
    return code == 'en' || code == 'bn' ? code : null;
  }

  Future<void> saveReadStates(Map<String, bool> states) async {
    _readStates = Map<String, bool>.from(states);
    await _writeReadStates();
  }

  Future<void> setNoticeRead(String noticeId, {required bool isRead}) async {
    _readStates = {..._readStates, noticeId: isRead};
    await _writeReadStates();
  }

  Future<void> markAllRead() async {
    _readStates = {for (final entry in _readStates.entries) entry.key: true};
    await _writeReadStates();
  }

  Future<void> saveThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    try {
      await _preferences.setString(StorageKeys.themeMode, mode.name);
    } catch (error, stackTrace) {
      _logger.error('Unable to persist theme mode', error, stackTrace);
      throw AppException.storage(
        message: error.toString(),
        cause: error,
        stackTrace: stackTrace,
      );
    }
  }

  Future<void> saveLocaleCode(String code) async {
    try {
      await _preferences.setString(StorageKeys.localeCode, code);
    } catch (error, stackTrace) {
      _logger.error('Unable to persist locale', error, stackTrace);
      throw AppException.storage(
        message: error.toString(),
        cause: error,
        stackTrace: stackTrace,
      );
    }
  }

  Future<void> _writeReadStates() async {
    try {
      await _preferences.setString(
        StorageKeys.noticeReadStates,
        jsonEncode(_readStates),
      );
    } catch (error, stackTrace) {
      _logger.error('Unable to persist read states', error, stackTrace);
      throw AppException.storage(
        message: error.toString(),
        cause: error,
        stackTrace: stackTrace,
      );
    }
  }

  static Map<String, bool> _decodeReadStates(String? raw) {
    if (raw == null || raw.isEmpty) return <String, bool>{};

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return <String, bool>{};

      return {
        for (final entry in decoded.entries)
          if (entry.value is bool) entry.key: entry.value as bool,
      };
    } catch (error) {
      _logger.warning('Discarding corrupted read-state storage: $error');
      return <String, bool>{};
    }
  }

  static ThemeMode? _decodeThemeMode(String? raw) => switch (raw) {
    'light' => ThemeMode.light,
    'dark' => ThemeMode.dark,
    'system' => ThemeMode.system,
    _ => null,
  };
}
