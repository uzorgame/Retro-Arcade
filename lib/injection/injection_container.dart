import 'package:get_it/get_it.dart';
import 'package:retro_arcade_collection/core/utils/storage_manager.dart';
import 'package:retro_arcade_collection/core/utils/sound_manager.dart';
import 'package:retro_arcade_collection/core/utils/vibration_manager.dart';
import 'package:retro_arcade_collection/core/errors/error_handler.dart';
import 'package:retro_arcade_collection/core/errors/logger.dart';
import 'package:retro_arcade_collection/features/retro_tanks_modern/data/repositories/tank_repository_impl.dart';
import 'package:retro_arcade_collection/features/retro_tanks_modern/domain/repositories/tank_repository.dart';
import 'package:retro_arcade_collection/features/leaderboard/data/repositories/leaderboard_repository_impl.dart';
import 'package:retro_arcade_collection/features/leaderboard/domain/repositories/leaderboard_repository.dart';

final getIt = GetIt.instance;


Future<void> setupDependencies() async {


  getIt.registerSingleton<SoundManager>(SoundManager());

  getIt.registerSingleton<VibrationManager>(VibrationManager());

  getIt.registerSingleton<ErrorHandler>(ErrorHandler());

  getIt.registerSingleton<Logger>(Logger());


  getIt.registerSingleton<LeaderboardRepository>(
    LeaderboardRepositoryImpl(),
  );


  if (getIt.isRegistered<StorageManager>()) {
    getIt.registerSingleton<TankRepository>(
      TankRepositoryImpl(
        leaderboardRepository: getIt<LeaderboardRepository>(),
        storageManager: getIt<StorageManager>(),
      ),
    );
  }



}

T get<T extends Object>({String? instanceName, dynamic param1, dynamic param2}) {
  return getIt.get<T>(instanceName: instanceName, param1: param1, param2: param2);
}

void registerLazySingleton<T extends Object>(
  T Function() factoryFunc, {
  String? instanceName,
}) {
  getIt.registerLazySingleton<T>(factoryFunc, instanceName: instanceName);
}

void registerFactory<T extends Object>(
  T Function() factoryFunc, {
  String? instanceName,
}) {
  getIt.registerFactory<T>(factoryFunc, instanceName: instanceName);
}

Future<void> unregister<T extends Object>({String? instanceName}) async {
  await getIt.unregister<T>(instanceName: instanceName);
}

Future<void> resetDependencies() async {
  await getIt.reset();
}

