import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/utils/app_logger.dart';

abstract class SettingsLocalDataSource {
  Future<ThemeMode> getThemeMode();
  Future<void> saveThemeMode(ThemeMode themeMode);
  Future<String> getLanguage();
  Future<void> saveLanguage(String languageCode);
  Future<bool> getNotificationsEnabled();
  Future<void> setNotificationsEnabled(bool enabled);
}

class SettingsLocalDataSourceImpl implements SettingsLocalDataSource {
  final SharedPreferences sharedPreferences;

  // مفاتيح التخزين
  static const String _themeKey = 'THEME_MODE';
  static const String _languageKey = 'LANGUAGE_CODE';
  static const String _notificationsKey = 'NOTIFICATIONS_ENABLED';

  // القيم الافتراضية
  static const ThemeMode _defaultThemeMode = ThemeMode.system;
  static const String _defaultLanguage = 'ar';
  static const bool _defaultNotificationsEnabled = true;

  SettingsLocalDataSourceImpl({
    required this.sharedPreferences,
  });

  @override
  Future<ThemeMode> getThemeMode() async {
    try {
      AppLogger.startOperation('Get Theme Mode from Local Storage');
      
      final themeModeString = sharedPreferences.getString(_themeKey);
      
      if (themeModeString == null) {
        AppLogger.info('No theme mode found, returning default: $_defaultThemeMode');
        return _defaultThemeMode;
      }

      final themeMode = _stringToThemeMode(themeModeString);
      
      AppLogger.info('Theme mode loaded from storage: $themeMode');
      AppLogger.endOperation('Get Theme Mode from Local Storage');
      
      return themeMode;
    } catch (e, stackTrace) {
      AppLogger.error('Error getting theme mode from storage', error: e, stackTrace: stackTrace);
      throw CacheException('فشل في قراءة إعدادات الثيم من التخزين المحلي');
    }
  }

  @override
  Future<void> saveThemeMode(ThemeMode themeMode) async {
    try {
      AppLogger.startOperation('Save Theme Mode to Local Storage');
      
      final themeModeString = _themeModeToString(themeMode);
      final success = await sharedPreferences.setString(_themeKey, themeModeString);
      
      if (!success) {
        throw CacheException('فشل في كتابة إعدادات الثيم إلى التخزين المحلي');
      }
      
      AppLogger.info('Theme mode saved to storage: $themeMode');
      AppLogger.endOperation('Save Theme Mode to Local Storage');
    } catch (e, stackTrace) {
      AppLogger.error('Error saving theme mode to storage', error: e, stackTrace: stackTrace);
      if (e is CacheException) rethrow;
      throw CacheException('فشل في حفظ إعدادات الثيم إلى التخزين المحلي');
    }
  }

  @override
  Future<String> getLanguage() async {
    try {
      AppLogger.startOperation('Get Language from Local Storage');
      
      final language = sharedPreferences.getString(_languageKey) ?? _defaultLanguage;
      
      AppLogger.info('Language loaded from storage: $language');
      AppLogger.endOperation('Get Language from Local Storage');
      
      return language;
    } catch (e, stackTrace) {
      AppLogger.error('Error getting language from storage', error: e, stackTrace: stackTrace);
      throw CacheException('فشل في قراءة إعدادات اللغة من التخزين المحلي');
    }
  }

  @override
  Future<void> saveLanguage(String languageCode) async {
    try {
      AppLogger.startOperation('Save Language to Local Storage');
      
      final success = await sharedPreferences.setString(_languageKey, languageCode);
      
      if (!success) {
        throw CacheException('فشل في كتابة إعدادات اللغة إلى التخزين المحلي');
      }
      
      AppLogger.info('Language saved to storage: $languageCode');
      AppLogger.endOperation('Save Language to Local Storage');
    } catch (e, stackTrace) {
      AppLogger.error('Error saving language to storage', error: e, stackTrace: stackTrace);
      if (e is CacheException) rethrow;
      throw CacheException('فشل في حفظ إعدادات اللغة إلى التخزين المحلي');
    }
  }

  @override
  Future<bool> getNotificationsEnabled() async {
    try {
      AppLogger.startOperation('Get Notifications Setting from Local Storage');
      
      final enabled = sharedPreferences.getBool(_notificationsKey) ?? _defaultNotificationsEnabled;
      
      AppLogger.info('Notifications enabled loaded from storage: $enabled');
      AppLogger.endOperation('Get Notifications Setting from Local Storage');
      
      return enabled;
    } catch (e, stackTrace) {
      AppLogger.error('Error getting notifications setting from storage', error: e, stackTrace: stackTrace);
      throw CacheException('فشل في قراءة إعدادات الإشعارات من التخزين المحلي');
    }
  }

  @override
  Future<void> setNotificationsEnabled(bool enabled) async {
    try {
      AppLogger.startOperation('Save Notifications Setting to Local Storage');
      
      final success = await sharedPreferences.setBool(_notificationsKey, enabled);
      
      if (!success) {
        throw CacheException('فشل في كتابة إعدادات الإشعارات إلى التخزين المحلي');
      }
      
      AppLogger.info('Notifications enabled saved to storage: $enabled');
      AppLogger.endOperation('Save Notifications Setting to Local Storage');
    } catch (e, stackTrace) {
      AppLogger.error('Error saving notifications setting to storage', error: e, stackTrace: stackTrace);
      if (e is CacheException) rethrow;
      throw CacheException('فشل في حفظ إعدادات الإشعارات إلى التخزين المحلي');
    }
  }

  // مساعدات التحويل
  String _themeModeToString(ThemeMode themeMode) {
    switch (themeMode) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.system:
        return 'system';
    }
  }

  ThemeMode _stringToThemeMode(String themeModeString) {
    switch (themeModeString) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      case 'system':
        return ThemeMode.system;
      default:
        AppLogger.warning('Unknown theme mode string: $themeModeString, returning default');
        return _defaultThemeMode;
    }
  }

  // مساعدات إضافية
  Future<void> clearAllSettings() async {
    try {
      AppLogger.startOperation('Clear All Settings');
      
      await Future.wait([
        sharedPreferences.remove(_themeKey),
        sharedPreferences.remove(_languageKey),
        sharedPreferences.remove(_notificationsKey),
      ]);
      
      AppLogger.info('All settings cleared successfully');
      AppLogger.endOperation('Clear All Settings');
    } catch (e, stackTrace) {
      AppLogger.error('Error clearing settings', error: e, stackTrace: stackTrace);
      throw CacheException('فشل في مسح الإعدادات');
    }
  }

  Future<Map<String, dynamic>> getAllSettings() async {
    try {
      AppLogger.startOperation('Get All Settings');
      
      final settings = {
        'themeMode': await getThemeMode(),
        'language': await getLanguage(),
        'notificationsEnabled': await getNotificationsEnabled(),
      };
      
      AppLogger.info('All settings retrieved: $settings');
      AppLogger.endOperation('Get All Settings');
      
      return settings;
    } catch (e, stackTrace) {
      AppLogger.error('Error getting all settings', error: e, stackTrace: stackTrace);
      throw CacheException('فشل في قراءة جميع الإعدادات');
    }
  }

  Future<bool> hasSettings() async {
    try {
      final hasTheme = sharedPreferences.containsKey(_themeKey);
      final hasLanguage = sharedPreferences.containsKey(_languageKey);
      final hasNotifications = sharedPreferences.containsKey(_notificationsKey);
      
      return hasTheme || hasLanguage || hasNotifications;
    } catch (e, stackTrace) {
      AppLogger.error('Error checking if settings exist', error: e, stackTrace: stackTrace);
      return false;
    }
  }
}

