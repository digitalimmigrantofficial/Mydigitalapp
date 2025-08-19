import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';

import '../network/dio_client.dart';
import '../network/network_info.dart';
import '../storage/local_storage.dart';
import '../../features/settings/data/datasources/settings_local_data_source.dart';
import '../../features/settings/data/repositories/settings_repository_impl.dart';
import '../../features/settings/domain/repositories/settings_repository.dart';
import '../../features/settings/domain/usecases/get_theme_mode.dart';
import '../../features/settings/domain/usecases/save_theme_mode.dart';
import '../../features/settings/presentation/cubit/theme_cubit.dart';

final sl = GetIt.instance;

Future<void> init() async {
  //! Features
  await _initSettings();
  
  //! Core
  await _initCore();
  
  //! External
  await _initExternal();
}

Future<void> _initSettings() async {
  // Cubit
  sl.registerFactory(() => ThemeCubit(
    getThemeMode: sl(),
    saveThemeMode: sl(),
  ));
  
  // Use cases
  sl.registerLazySingleton(() => GetThemeMode(sl()));
  sl.registerLazySingleton(() => SaveThemeMode(sl()));
  
  // Repository
  sl.registerLazySingleton<SettingsRepository>(
    () => SettingsRepositoryImpl(localDataSource: sl()),
  );
  
  // Data sources
  sl.registerLazySingleton<SettingsLocalDataSource>(
    () => SettingsLocalDataSourceImpl(sharedPreferences: sl()),
  );
}

Future<void> _initCore() async {
  // Network
  sl.registerLazySingleton<NetworkInfo>(() => NetworkInfoImpl(sl()));
  
  // Storage
  sl.registerLazySingleton<LocalStorage>(() => LocalStorageImpl(sl()));
  
  // HTTP Client
  sl.registerLazySingleton<DioClient>(() => DioClient());
}

Future<void> _initExternal() async {
  // SharedPreferences
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => sharedPreferences);
  
  // Connectivity
  sl.registerLazySingleton(() => Connectivity());
  
  // Dio
  sl.registerLazySingleton(() => Dio());
}

