import 'package:flutter/material.dart';
import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../domain/repositories/settings_repository.dart';
import '../datasources/settings_local_data_source.dart';
import '../../../../core/utils/app_logger.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  final SettingsLocalDataSource localDataSource;

  SettingsRepositoryImpl({
    required this.localDataSource,
  });

  @override
  Future<Either<Failure, ThemeMode>> getThemeMode() async {
    try {
      AppLogger.startOperation('Get Theme Mode from Repository');
      
      final themeMode = await localDataSource.getThemeMode();
      
      AppLogger.info('Theme mode retrieved: $themeMode');
      AppLogger.endOperation('Get Theme Mode from Repository');
      
      return Right(themeMode);
    } on CacheException catch (e) {
      AppLogger.error('Cache exception in getThemeMode', error: e);
      return Left(CacheFailure(e.message, e.code));
    } catch (e, stackTrace) {
      AppLogger.error('Unexpected error in getThemeMode', error: e, stackTrace: stackTrace);
      return Left(UnknownFailure('فشل في تحميل إعدادات الثيم'));
    }
  }

  @override
  Future<Either<Failure, void>> saveThemeMode(ThemeMode themeMode) async {
    try {
      AppLogger.startOperation('Save Theme Mode to Repository');
      
      await localDataSource.saveThemeMode(themeMode);
      
      AppLogger.info('Theme mode saved: $themeMode');
      AppLogger.endOperation('Save Theme Mode to Repository');
      
      return const Right(null);
    } on CacheException catch (e) {
      AppLogger.error('Cache exception in saveThemeMode', error: e);
      return Left(CacheFailure(e.message, e.code));
    } catch (e, stackTrace) {
      AppLogger.error('Unexpected error in saveThemeMode', error: e, stackTrace: stackTrace);
      return Left(UnknownFailure('فشل في حفظ إعدادات الثيم'));
    }
  }

  @override
  Future<Either<Failure, String>> getLanguage() async {
    try {
      AppLogger.startOperation('Get Language from Repository');
      
      final language = await localDataSource.getLanguage();
      
      AppLogger.info('Language retrieved: $language');
      AppLogger.endOperation('Get Language from Repository');
      
      return Right(language);
    } on CacheException catch (e) {
      AppLogger.error('Cache exception in getLanguage', error: e);
      return Left(CacheFailure(e.message, e.code));
    } catch (e, stackTrace) {
      AppLogger.error('Unexpected error in getLanguage', error: e, stackTrace: stackTrace);
      return Left(UnknownFailure('فشل في تحميل إعدادات اللغة'));
    }
  }

  @override
  Future<Either<Failure, void>> saveLanguage(String languageCode) async {
    try {
      AppLogger.startOperation('Save Language to Repository');
      
      await localDataSource.saveLanguage(languageCode);
      
      AppLogger.info('Language saved: $languageCode');
      AppLogger.endOperation('Save Language to Repository');
      
      return const Right(null);
    } on CacheException catch (e) {
      AppLogger.error('Cache exception in saveLanguage', error: e);
      return Left(CacheFailure(e.message, e.code));
    } catch (e, stackTrace) {
      AppLogger.error('Unexpected error in saveLanguage', error: e, stackTrace: stackTrace);
      return Left(UnknownFailure('فشل في حفظ إعدادات اللغة'));
    }
  }

  @override
  Future<Either<Failure, bool>> getNotificationsEnabled() async {
    try {
      AppLogger.startOperation('Get Notifications Setting from Repository');
      
      final enabled = await localDataSource.getNotificationsEnabled();
      
      AppLogger.info('Notifications enabled: $enabled');
      AppLogger.endOperation('Get Notifications Setting from Repository');
      
      return Right(enabled);
    } on CacheException catch (e) {
      AppLogger.error('Cache exception in getNotificationsEnabled', error: e);
      return Left(CacheFailure(e.message, e.code));
    } catch (e, stackTrace) {
      AppLogger.error('Unexpected error in getNotificationsEnabled', error: e, stackTrace: stackTrace);
      return Left(UnknownFailure('فشل في تحميل إعدادات الإشعارات'));
    }
  }

  @override
  Future<Either<Failure, void>> setNotificationsEnabled(bool enabled) async {
    try {
      AppLogger.startOperation('Save Notifications Setting to Repository');
      
      await localDataSource.setNotificationsEnabled(enabled);
      
      AppLogger.info('Notifications enabled set to: $enabled');
      AppLogger.endOperation('Save Notifications Setting to Repository');
      
      return const Right(null);
    } on CacheException catch (e) {
      AppLogger.error('Cache exception in setNotificationsEnabled', error: e);
      return Left(CacheFailure(e.message, e.code));
    } catch (e, stackTrace) {
      AppLogger.error('Unexpected error in setNotificationsEnabled', error: e, stackTrace: stackTrace);
      return Left(UnknownFailure('فشل في حفظ إعدادات الإشعارات'));
    }
  }
}

