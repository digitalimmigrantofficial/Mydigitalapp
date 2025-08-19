import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

// App Settings State
class AppSettings {
  final bool isDarkMode;
  final String language;
  final double fontSize;
  final bool notificationsEnabled;
  final String lastRoute;

  const AppSettings({
    this.isDarkMode = false,
    this.language = 'ar',
    this.fontSize = 14.0,
    this.notificationsEnabled = true,
    this.lastRoute = '/home',
  });

  AppSettings copyWith({
    bool? isDarkMode,
    String? language,
    double? fontSize,
    bool? notificationsEnabled,
    String? lastRoute,
  }) {
    return AppSettings(
      isDarkMode: isDarkMode ?? this.isDarkMode,
      language: language ?? this.language,
      fontSize: fontSize ?? this.fontSize,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      lastRoute: lastRoute ?? this.lastRoute,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'isDarkMode': isDarkMode,
      'language': language,
      'fontSize': fontSize,
      'notificationsEnabled': notificationsEnabled,
      'lastRoute': lastRoute,
    };
  }

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      isDarkMode: json['isDarkMode'] ?? false,
      language: json['language'] ?? 'ar',
      fontSize: json['fontSize'] ?? 14.0,
      notificationsEnabled: json['notificationsEnabled'] ?? true,
      lastRoute: json['lastRoute'] ?? '/home',
    );
  }
}

// Connectivity State
enum ConnectivityState {
  connected,
  disconnected,
  unknown,
}

// Navigation State
class NavigationState {
  final int currentIndex;
  final List<String> history;
  final String currentRoute;

  const NavigationState({
    this.currentIndex = 0,
    this.history = const ['/home'],
    this.currentRoute = '/home',
  });

  NavigationState copyWith({
    int? currentIndex,
    List<String>? history,
    String? currentRoute,
  }) {
    return NavigationState(
      currentIndex: currentIndex ?? this.currentIndex,
      history: history ?? this.history,
      currentRoute: currentRoute ?? this.currentRoute,
    );
  }
}

// WebView State
class WebViewState {
  final Map<int, String> webViewUrls;
  final Map<int, String> webViewTitles;
  final Map<int, bool> loadingStates;
  final Map<int, double> loadingProgress;

  const WebViewState({
    this.webViewUrls = const {},
    this.webViewTitles = const {},
    this.loadingStates = const {},
    this.loadingProgress = const {},
  });

  WebViewState copyWith({
    Map<int, String>? webViewUrls,
    Map<int, String>? webViewTitles,
    Map<int, bool>? loadingStates,
    Map<int, double>? loadingProgress,
  }) {
    return WebViewState(
      webViewUrls: webViewUrls ?? this.webViewUrls,
      webViewTitles: webViewTitles ?? this.webViewTitles,
      loadingStates: loadingStates ?? this.loadingStates,
      loadingProgress: loadingProgress ?? this.loadingProgress,
    );
  }
}

// Providers
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError();
});

final connectivityProvider = StreamProvider<ConnectivityState>((ref) {
  return Connectivity().onConnectivityChanged.map((result) {
    switch (result) {
      case ConnectivityResult.mobile:
      case ConnectivityResult.wifi:
      case ConnectivityResult.ethernet:
        return ConnectivityState.connected;
      case ConnectivityResult.none:
        return ConnectivityState.disconnected;
      default:
        return ConnectivityState.unknown;
    }
  });
});

final appSettingsProvider = StateNotifierProvider<AppSettingsNotifier, AppSettings>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return AppSettingsNotifier(prefs);
});

final navigationProvider = StateNotifierProvider<NavigationNotifier, NavigationState>((ref) {
  return NavigationNotifier();
});

final webViewProvider = StateNotifierProvider<WebViewNotifier, WebViewState>((ref) {
  return WebViewNotifier();
});

// State Notifiers
class AppSettingsNotifier extends StateNotifier<AppSettings> {
  final SharedPreferences _prefs;

  AppSettingsNotifier(this._prefs) : super(const AppSettings()) {
    _loadSettings();
  }

  void _loadSettings() {
    final settingsJson = _prefs.getString('app_settings');
    if (settingsJson != null) {
      try {
        final Map<String, dynamic> json = 
            Map<String, dynamic>.from(_prefs.getString('app_settings') as Map);
        state = AppSettings.fromJson(json);
      } catch (e) {
        // If loading fails, keep default settings
      }
    }
  }

  Future<void> updateSettings(AppSettings newSettings) async {
    state = newSettings;
    await _saveSettings();
  }

  Future<void> toggleTheme() async {
    final newSettings = state.copyWith(isDarkMode: !state.isDarkMode);
    await updateSettings(newSettings);
  }

  Future<void> setLanguage(String language) async {
    final newSettings = state.copyWith(language: language);
    await updateSettings(newSettings);
  }

  Future<void> setFontSize(double fontSize) async {
    final newSettings = state.copyWith(fontSize: fontSize);
    await updateSettings(newSettings);
  }

  Future<void> setNotifications(bool enabled) async {
    final newSettings = state.copyWith(notificationsEnabled: enabled);
    await updateSettings(newSettings);
  }

  Future<void> setLastRoute(String route) async {
    final newSettings = state.copyWith(lastRoute: route);
    await updateSettings(newSettings);
  }

  Future<void> _saveSettings() async {
    await _prefs.setString('app_settings', state.toJson().toString());
  }
}

class NavigationNotifier extends StateNotifier<NavigationState> {
  NavigationNotifier() : super(const NavigationState());

  void setCurrentIndex(int index) {
    state = state.copyWith(currentIndex: index);
  }

  void navigateToRoute(String route) {
    final newHistory = List<String>.from(state.history)..add(route);
    state = state.copyWith(
      currentRoute: route,
      history: newHistory,
    );
  }

  void goBack() {
    if (state.history.length > 1) {
      final newHistory = List<String>.from(state.history)..removeLast();
      final previousRoute = newHistory.last;
      state = state.copyWith(
        currentRoute: previousRoute,
        history: newHistory,
      );
    }
  }

  bool get canGoBack => state.history.length > 1;
}

class WebViewNotifier extends StateNotifier<WebViewState> {
  WebViewNotifier() : super(const WebViewState());

  void updateUrl(int index, String url) {
    final newUrls = Map<int, String>.from(state.webViewUrls);
    newUrls[index] = url;
    state = state.copyWith(webViewUrls: newUrls);
  }

  void updateTitle(int index, String title) {
    final newTitles = Map<int, String>.from(state.webViewTitles);
    newTitles[index] = title;
    state = state.copyWith(webViewTitles: newTitles);
  }

  void updateLoadingState(int index, bool loading) {
    final newLoadingStates = Map<int, bool>.from(state.loadingStates);
    newLoadingStates[index] = loading;
    state = state.copyWith(loadingStates: newLoadingStates);
  }

  void updateLoadingProgress(int index, double progress) {
    final newProgress = Map<int, double>.from(state.loadingProgress);
    newProgress[index] = progress;
    state = state.copyWith(loadingProgress: newProgress);
  }
}
