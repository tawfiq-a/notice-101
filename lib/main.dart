import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notice101/app/app.dart';
import 'package:notice101/app/app_initializer.dart';
import 'package:notice101/app/app_providers.dart';
import 'package:notice101/core/localization/localization_service.dart';
import 'package:notice101/core/storage/storage_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await LocalizationService.initialize();

  final initialized = await const AppInitializer().initialize();

  runApp(
    ProviderScope(
      retry: (retryCount, error) => null,
      overrides: [
        localStorageServiceProvider.overrideWithValue(initialized.storage),
        appDependenciesProvider.overrideWithValue(initialized.dependencies),
      ],
      child: const Notice101App(),
    ),
  );
}
