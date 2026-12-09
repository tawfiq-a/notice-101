import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notice101/core/storage/local_storage_service.dart';

final localStorageServiceProvider = Provider<LocalStorageService>(
  (ref) => throw StateError(
    'localStorageServiceProvider must be overridden at startup.',
  ),
);
