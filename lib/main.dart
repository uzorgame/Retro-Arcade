import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:retro_arcade_collection/core/theme/app_theme.dart';
import 'package:retro_arcade_collection/core/errors/error_handler.dart';
import 'package:retro_arcade_collection/core/utils/storage_manager.dart';
import 'package:retro_arcade_collection/injection/injection_container.dart';
import 'package:retro_arcade_collection/navigation/app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  FlutterError.onError = ErrorHandler.handleFlutterError;

  runZonedGuarded(
    () async {

      try {
        await Hive.initFlutter();
      } catch (e) {
        if (kDebugMode) {
          print('Hive initialization failed: $e');
        }
      }

      try {
        final storageManager = StorageManager();
        await storageManager.initialize();
        getIt.registerSingleton<StorageManager>(storageManager);
      } catch (e) {
        if (kDebugMode) {
          print('StorageManager initialization failed: $e');
        }


        getIt.registerSingleton<StorageManager>(StorageManager());
      }

      try {
        await setupDependencies();
      } catch (e) {
        if (kDebugMode) {
          print('Dependency injection setup failed: $e');
        }
      }

      runApp(const RetroArcadeApp());
    },
    ErrorHandler.handleZoneError,
  );
}

class RetroArcadeApp extends StatelessWidget {
  const RetroArcadeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Retro Arcade Collection',
      theme: AppTheme.darkTheme,
      routerConfig: AppRouter.router,
      debugShowCheckedModeBanner: false,
    );
  }
}

