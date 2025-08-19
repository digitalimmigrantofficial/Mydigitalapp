import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'dart:ui' as ui;
import 'dart:html' as html;
import 'dart:async';
import 'dart:js' as js;
import 'package:flutter/services.dart';
import 'splash_screen.dart';
import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'dart:ui';
//import 'services/notification_service.dart';
//import 'services/search_service.dart';
//import 'widgets/animated_widgets.dart';
//import 'widgets/modern_buttons.dart';
//import 'widgets/modern_card.dart';
//import 'widgets/modern_navigation.dart';
//import 'widgets/visual_effects.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import 'dart:math' as math;


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // تحسين أداء التطبيق
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  
  final prefs = await SharedPreferences.getInstance();
  final initialRoute = prefs.getString('lastRoute') ?? '/home';
  
  final connectivityResult = await Connectivity().checkConnectivity();
  
  runApp(AcademicProApp(
    initialRoute: initialRoute,
    hasInternet: connectivityResult != ConnectivityResult.none,
  ));
}

class AcademicProApp extends StatefulWidget {
  final String initialRoute;
  final bool hasInternet;

  const AcademicProApp({
    super.key,
    required this.initialRoute,
    required this.hasInternet,
  });

  @override
  State<AcademicProApp> createState() => _AcademicProAppState();
}

class _AcademicProAppState extends State<AcademicProApp> with TickerProviderStateMixin {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  late bool _hasInternet;
  bool _isDarkMode = false;
  bool _showSplash = true;
  late AnimationController _themeAnimationController;
  late AnimationController _appTransitionController;

  @override
  void initState() {
    super.initState();
    _hasInternet = widget.hasInternet;
    _loadThemePreference();
    
    _themeAnimationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _appTransitionController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    
    Connectivity().onConnectivityChanged.listen((result) {
      setState(() => _hasInternet = result != ConnectivityResult.none);
    });
  }

  @override
  void dispose() {
    _themeAnimationController.dispose();
    _appTransitionController.dispose();
    super.dispose();
  }

  Future<void> _loadThemePreference() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _isDarkMode = prefs.getBool('darkMode') ?? false;
    });
  }

  Future<void> _toggleTheme(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    _themeAnimationController.forward().then((_) {
      setState(() {
        _isDarkMode = value;
        prefs.setBool('darkMode', value);
      });
      _themeAnimationController.reverse();
    });
  }

  void _onSplashComplete() {
    _appTransitionController.forward().then((_) {
      setState(() => _showSplash = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _themeAnimationController,
      builder: (context, child) {
        return MaterialApp(
          title: 'أكاديميك برو - بوابة المعرفة الذكية',
          navigatorKey: _navigatorKey,
          theme: _isDarkMode ? _buildDarkTheme() : _buildLightTheme(),
          darkTheme: _buildDarkTheme(),
          themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
          debugShowCheckedModeBanner: false,
          home: _showSplash 
              ? SplashScreen(onComplete: _onSplashComplete)
              : AnimatedBuilder(
                  animation: _appTransitionController,
                  builder: (context, child) {
                    return FadeTransition(
                      opacity: _appTransitionController,
                      child: ScaleTransition(
                        scale: Tween<double>(begin: 0.95, end: 1.0)
                            .animate(_appTransitionController),
                        child: MainProScreen(
                          initialRoute: widget.initialRoute,
                          hasInternet: _hasInternet,
                          isDarkMode: _isDarkMode,
                          onThemeChanged: _toggleTheme,
                        ),
                      ),
                    );
                  },
                ),
          builder: (context, child) {
            return _hasInternet 
                ? child! 
                : _buildNoInternetOverlay(context, child!);
          },
        );
      },
    );
  }

  Widget _buildNoInternetOverlay(BuildContext context, Widget child) {
    return Stack(
      children: [
        child,
        Positioned.fill(
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.4),
                    Colors.black.withOpacity(0.7),
                  ],
                ),
              ),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.all(40),
                  margin: const EdgeInsets.symmetric(horizontal: 24),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 40,
                        spreadRadius: 8,
                        offset: const Offset(0, 15),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Theme.of(context).colorScheme.error,
                              Theme.of(context).colorScheme.error.withOpacity(0.8),
                            ],
                          ),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Theme.of(context).colorScheme.error.withOpacity(0.3),
                              blurRadius: 20,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.wifi_off_rounded,
                          size: 56,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 32),
                      Text(
                        'اتصال الإنترنت غير متاح',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'يحتاج التطبيق إلى اتصال بالإنترنت للعمل بشكل صحيح',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 40),
                      FilledButton.icon(
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text('إعادة المحاولة'),
                        style: FilledButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 40, vertical: 20),
                          elevation: 4,
                          shadowColor: Theme.of(context).colorScheme.primary.withOpacity(0.3),
                        ),
                        onPressed: () async {
                          final result = await Connectivity().checkConnectivity();
                          setState(() => _hasInternet = result != ConnectivityResult.none);
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  ThemeData _buildLightTheme() {
    const primaryColor = Color(0xFF6366F1); // Indigo modern
    const secondaryColor = Color(0xFFF59E0B); // Amber modern
    const surfaceColor = Color(0xFFFAFAFA);
    const backgroundColor = Color(0xFFF8FAFC);
    
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.light(
        primary: primaryColor,
        onPrimary: Colors.white,
        primaryContainer: primaryColor.withOpacity(0.1),
        onPrimaryContainer: primaryColor,
        secondary: secondaryColor,
        onSecondary: Colors.white,
        secondaryContainer: secondaryColor.withOpacity(0.1),
        onSecondaryContainer: secondaryColor,
        surface: surfaceColor,
        onSurface: const Color(0xFF1F2937),
        surfaceVariant: const Color(0xFFF1F5F9),
        onSurfaceVariant: const Color(0xFF64748B),
        background: backgroundColor,
        onBackground: const Color(0xFF1F2937),
        error: const Color(0xFFEF4444),
        onError: Colors.white,
        errorContainer: const Color(0xFFEF4444).withOpacity(0.1),
        onErrorContainer: const Color(0xFFEF4444),
        outline: const Color(0xFFE2E8F0),
        outlineVariant: const Color(0xFFF1F5F9),
      ),
      fontFamily: 'Tajawal',
      appBarTheme: AppBarTheme(
        elevation: 0,
        centerTitle: true,
        scrolledUnderElevation: 2,
        backgroundColor: surfaceColor,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: const TextStyle(
          color: Color(0xFF1F2937),
          fontSize: 22,
          fontWeight: FontWeight.w700,
          fontFamily: 'Tajawal',
        ),
        iconTheme: const IconThemeData(color: primaryColor, size: 24),
        actionsIconTheme: const IconThemeData(color: primaryColor, size: 24),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        elevation: 12,
        height: 85,
        backgroundColor: surfaceColor,
        surfaceTintColor: Colors.transparent,
        indicatorColor: primaryColor.withOpacity(0.15),
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        labelTextStyle: MaterialStateProperty.resolveWith<TextStyle>(
          (Set<MaterialState> states) {
            if (states.contains(MaterialState.selected)) {
              return const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: primaryColor,
              );
            }
            return const TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 12,
              color: Color(0xFF64748B),
            );
          },
        ),
        iconTheme: MaterialStateProperty.resolveWith<IconThemeData>(
          (Set<MaterialState> states) {
            if (states.contains(MaterialState.selected)) {
              return const IconThemeData(color: primaryColor, size: 26);
            }
            return const IconThemeData(color: Color(0xFF64748B), size: 24);
          },
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 12,
        focusElevation: 16,
        hoverElevation: 16,
        highlightElevation: 20,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
      ),
      cardTheme: CardTheme(
        elevation: 4,
        shadowColor: Colors.black.withOpacity(0.1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        color: surfaceColor,
        surfaceTintColor: Colors.transparent,
        margin: const EdgeInsets.all(8),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(color: primaryColor, width: 2),
        ),
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        hintStyle: const TextStyle(color: Color(0xFF94A3B8)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        elevation: 12,
        backgroundColor: const Color(0xFF1F2937),
        contentTextStyle: const TextStyle(color: Colors.white, fontSize: 15),
        actionTextColor: primaryColor,
      ),
      dividerTheme: const DividerThemeData(
        color: Color(0xFFE2E8F0),
        thickness: 1,
        space: 1,
      ),
      listTileTheme: ListTileThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      ),
    );
  }

  ThemeData _buildDarkTheme() {
    const primaryColor = Color(0xFF818CF8); // Indigo lighter for dark
    const secondaryColor = Color(0xFFFBBF24); // Amber lighter for dark
    const surfaceColor = Color(0xFF1E293B);
    const backgroundColor = Color(0xFF0F172A);
    
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.dark(
        primary: primaryColor,
        onPrimary: const Color(0xFF0F172A),
        primaryContainer: primaryColor.withOpacity(0.2),
        onPrimaryContainer: primaryColor,
        secondary: secondaryColor,
        onSecondary: const Color(0xFF0F172A),
        secondaryContainer: secondaryColor.withOpacity(0.2),
        onSecondaryContainer: secondaryColor,
        surface: surfaceColor,
        onSurface: const Color(0xFFF1F5F9),
        surfaceVariant: const Color(0xFF334155),
        onSurfaceVariant: const Color(0xFF94A3B8),
        background: backgroundColor,
        onBackground: const Color(0xFFF1F5F9),
        error: const Color(0xFFF87171),
        onError: const Color(0xFF0F172A),
        errorContainer: const Color(0xFFF87171).withOpacity(0.2),
        onErrorContainer: const Color(0xFFF87171),
        outline: const Color(0xFF475569),
        outlineVariant: const Color(0xFF334155),
      ),
      fontFamily: 'Tajawal',
      appBarTheme: AppBarTheme(
        elevation: 0,
        centerTitle: true,
        scrolledUnderElevation: 2,
        backgroundColor: surfaceColor,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: const TextStyle(
          color: Color(0xFFF1F5F9),
          fontSize: 22,
          fontWeight: FontWeight.w700,
          fontFamily: 'Tajawal',
        ),
        iconTheme: const IconThemeData(color: primaryColor, size: 24),
        actionsIconTheme: const IconThemeData(color: primaryColor, size: 24),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        elevation: 12,
        height: 85,
        backgroundColor: surfaceColor,
        surfaceTintColor: Colors.transparent,
        indicatorColor: primaryColor.withOpacity(0.2),
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        labelTextStyle: MaterialStateProperty.resolveWith<TextStyle>(
          (Set<MaterialState> states) {
            if (states.contains(MaterialState.selected)) {
              return const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: primaryColor,
              );
            }
            return const TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 12,
              color: Color(0xFF94A3B8),
            );
          },
        ),
        iconTheme: MaterialStateProperty.resolveWith<IconThemeData>(
          (Set<MaterialState> states) {
            if (states.contains(MaterialState.selected)) {
              return const IconThemeData(color: primaryColor, size: 26);
            }
            return const IconThemeData(color: Color(0xFF94A3B8), size: 24);
          },
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primaryColor,
        foregroundColor: const Color(0xFF0F172A),
        elevation: 12,
        focusElevation: 16,
        hoverElevation: 16,
        highlightElevation: 20,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
      ),
      cardTheme: CardTheme(
        elevation: 8,
        shadowColor: Colors.black.withOpacity(0.4),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        color: surfaceColor,
        surfaceTintColor: Colors.transparent,
        margin: const EdgeInsets.all(8),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(color: Color(0xFF475569)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(color: Color(0xFF475569)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(color: primaryColor, width: 2),
        ),
        filled: true,
        fillColor: const Color(0xFF334155),
        contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        hintStyle: const TextStyle(color: Color(0xFF64748B)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        elevation: 12,
        backgroundColor: const Color(0xFF334155),
        contentTextStyle: const TextStyle(color: Color(0xFFF1F5F9), fontSize: 15),
        actionTextColor: primaryColor,
      ),
      dividerTheme: const DividerThemeData(
        color: Color(0xFF475569),
        thickness: 1,
        space: 1,
      ),
      listTileTheme: ListTileThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(fontSize: 34, fontWeight: FontWeight.w700, color: Color(0xFFF1F5F9)),
        displayMedium: TextStyle(fontSize: 30, fontWeight: FontWeight.w600, color: Color(0xFFF1F5F9)),
        displaySmall: TextStyle(fontSize: 26, fontWeight: FontWeight.w600, color: Color(0xFFF1F5F9)),
        headlineLarge: TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: Color(0xFFF1F5F9)),
        headlineMedium: TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: Color(0xFFF1F5F9)),
        headlineSmall: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Color(0xFFF1F5F9)),
        titleLarge: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Color(0xFFF1F5F9)),
        titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Color(0xFFF1F5F9)),
        titleSmall: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Color(0xFFF1F5F9)),
        bodyLarge: TextStyle(fontSize: 18, fontWeight: FontWeight.w400, color: Color(0xFFE2E8F0)),
        bodyMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w400, color: Color(0xFFE2E8F0)),
        bodySmall: TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: Color(0xFFE2E8F0)),
        labelLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Color(0xFFF1F5F9)),
        labelMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Color(0xFFF1F5F9)),
        labelSmall: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Color(0xFFF1F5F9)),
      ),
    );
  }
}

class MainProScreen extends StatefulWidget {
  final String initialRoute;
  final bool hasInternet;
  final bool isDarkMode;
  final Function(bool) onThemeChanged;

  const MainProScreen({
    super.key,
    required this.initialRoute,
    required this.hasInternet,
    required this.isDarkMode,
    required this.onThemeChanged,
  });

  @override
  State<MainProScreen> createState() => _MainProScreenState();
}

class _MainProScreenState extends State<MainProScreen> 
    with TickerProviderStateMixin, WidgetsBindingObserver {
  int _currentIndex = 0;
  late List<WebViewProScreen> _webViewScreens;
  late AnimationController _fabAnimationController;
  late AnimationController _pageAnimationController;
  late AnimationController _bottomNavController;
  bool _isFabOpen = false;
  late SharedPreferences _prefs;
  final List<GlobalKey> _webViewKeys = [
    GlobalKey(),
    GlobalKey(),
    GlobalKey(),
    GlobalKey(),
    GlobalKey(),
  ];
  late StreamSubscription<ConnectivityResult> _connectivitySubscription;
  
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initPrefs();
    _initWebViewScreens();
    
    _fabAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    
    _pageAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    
    _bottomNavController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    
    // تأخير ظهور شريط التنقل السفلي
    Future.delayed(const Duration(milliseconds: 500), () {
      _bottomNavController.forward();
    });
    
    _connectivitySubscription =
    Connectivity().onConnectivityChanged.listen((result) {
  if (result == ConnectivityResult.none) {
    _showConnectivitySnackBar(
      'تم فقدان الاتصال بالإنترنت',
      Icons.wifi_off_rounded,
      Theme.of(context).colorScheme.error,
    );
  }

      else {
        _showConnectivitySnackBar(
          'تم استعادة الاتصال بالإنترنت',
          Icons.wifi_rounded,
          Theme.of(context).colorScheme.secondary,
        );
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    Future.delayed(const Duration(milliseconds: 1200), () {
      _showWelcomeMessage();
    });
  }

  void _showWelcomeMessage() {
    if (!mounted) return;
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Theme.of(context).colorScheme.primary,
                    Theme.of(context).colorScheme.primary.withOpacity(0.8),
                  ],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.waving_hand_rounded,
                size: 22,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 16),
            const Expanded(
              child: Text(
                'مرحباً بك في أكاديميك برو المحدث!',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
              ),
            ),
          ],
        ),
        duration: const Duration(seconds: 5),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(20),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        action: SnackBarAction(
          label: 'إغلاق',
          onPressed: () {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
          },
        ),
      ),
    );
  }

  void _showConnectivitySnackBar(String message, IconData icon, Color color) {
    if (!mounted) return;
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        duration: const Duration(seconds: 4),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(20),
        backgroundColor: Theme.of(context).colorScheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _fabAnimationController.dispose();
    _pageAnimationController.dispose();
    _bottomNavController.dispose();
    _connectivitySubscription.cancel();
    super.dispose();
  }

  Future<void> _initPrefs() async {
    _prefs = await SharedPreferences.getInstance();
  }

  void _initWebViewScreens() {
    _webViewScreens = [
      WebViewProScreen(
        key: _webViewKeys[0],
        initialUrl: 'https://flutter.dev/',
        title: 'الرئيسية',
        route: '/home',
      ),
      WebViewProScreen(
        key: _webViewKeys[1],
        initialUrl: 'http://localhost:8000/Academic/courses',
        title: 'الدورات',
        route: '/courses',
      ),
      WebViewProScreen(
        key: _webViewKeys[2],
        initialUrl: 'http://localhost:8000/Academic/studentprofile',
        title: 'البروفايل',
        route: '/profile',
      ),
      WebViewProScreen(
        key: _webViewKeys[3],
        initialUrl: 'http://localhost:8000/Academic/products',
        title: 'المنتجات',
        route: '/products',
      ),
      WebViewProScreen(
        key: _webViewKeys[4],
        initialUrl: 'http://localhost:8000/Academic/services',
        title: 'الخدمات',
        route: '/services',
      ),
    ];
  }

  void _toggleFab() {
    setState(() {
      _isFabOpen = !_isFabOpen;
      _isFabOpen
          ? _fabAnimationController.forward()
          : _fabAnimationController.reverse();
    });
  }

  void _onTabChange(int index) async {
    if (_currentIndex == index) return;
    
    _pageAnimationController.forward().then((_) {
      setState(() => _currentIndex = index);
      _pageAnimationController.reverse();
    });
    
    await _prefs.setString('lastRoute', _webViewScreens[index].route);
    
    // إضافة تأثير اهتزاز خفيف للتأكيد
    HapticFeedback.selectionClick();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: _buildBody(),
      bottomNavigationBar: _buildBottomNavBar(),
      floatingActionButton: _buildFloatingActionButton(),
      drawer: _buildSideMenu(),
      extendBody: true,
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: AnimatedSwitcher(
        duration: const Duration(milliseconds: 400),
        transitionBuilder: (child, animation) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.3),
              end: Offset.zero,
            ).animate(animation),
            child: FadeTransition(opacity: animation, child: child),
          );
        },
        child: Text(
          _webViewScreens[_currentIndex].title,
          key: ValueKey(_currentIndex),
        ),
      ),
      actions: [
        _buildNotificationButton(),
        _buildSearchButton(),
        _buildProfileAvatar(),
        const SizedBox(width: 12),
      ],
      flexibleSpace: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Theme.of(context).colorScheme.surface,
              Theme.of(context).colorScheme.surface.withOpacity(0.9),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationButton() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      child: IconButton(
        icon: Stack(
          children: [
            const Icon(Icons.notifications_none_rounded),
            Positioned(
              right: 0,
              top: 0,
              child: Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Theme.of(context).colorScheme.error,
                      Theme.of(context).colorScheme.error.withOpacity(0.8),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                constraints: const BoxConstraints(
                  minWidth: 14,
                  minHeight: 14,
                ),
                child: const Text(
                  '3',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ],
        ),
        onPressed: () => _navigateTo('student-notifications'),
        tooltip: 'الإشعارات',
        style: IconButton.styleFrom(
          backgroundColor: Theme.of(context).colorScheme.primaryContainer,
          foregroundColor: Theme.of(context).colorScheme.primary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchButton() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      child: IconButton(
        icon: const Icon(Icons.search_rounded),
        onPressed: _showSearchDialog,
        tooltip: 'بحث',
        style: IconButton.styleFrom(
          backgroundColor: Theme.of(context).colorScheme.primaryContainer,
          foregroundColor: Theme.of(context).colorScheme.primary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileAvatar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () => _navigateTo('studentprofile'),
        child: Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Theme.of(context).colorScheme.primary,
                Theme.of(context).colorScheme.secondary,
              ],
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
                blurRadius: 8,
                spreadRadius: 1,
              ),
            ],
          ),
          child: CircleAvatar(
            radius: 20,
            backgroundColor: Theme.of(context).colorScheme.surface,
            child: Text(
              "أ",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    return AnimatedBuilder(
      animation: _pageAnimationController,
      builder: (context, child) {
        return Transform.scale(
          scale: 1.0 - (_pageAnimationController.value * 0.03),
          child: Opacity(
            opacity: 1.0 - (_pageAnimationController.value * 0.4),
            child: IndexedStack(
              index: _currentIndex,
              children: _webViewScreens,
            ),
          ),
        );
      },
    );
  }

  Widget _buildBottomNavBar() {
    return AnimatedBuilder(
      animation: _bottomNavController,
      builder: (context, child) {
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 1),
            end: Offset.zero,
          ).animate(CurvedAnimation(
            parent: _bottomNavController,
            curve: Curves.easeOutCubic,
          )),
          child: FadeTransition(
            opacity: _bottomNavController,
            child: Container(
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 20,
                    spreadRadius: 0,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: NavigationBar(
                selectedIndex: _currentIndex,
                onDestinationSelected: _onTabChange,
                destinations: const [
                  NavigationDestination(
                    icon: Icon(Icons.home_outlined),
                    selectedIcon: Icon(Icons.home_rounded),
                    label: 'الرئيسية',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.school_outlined),
                    selectedIcon: Icon(Icons.school_rounded),
                    label: 'الدورات',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.person_outline_rounded),
                    selectedIcon: Icon(Icons.person_rounded),
                    label: 'البروفايل',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.shopping_bag_outlined),
                    selectedIcon: Icon(Icons.shopping_bag_rounded),
                    label: 'المنتجات',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.miscellaneous_services_outlined),
                    selectedIcon: Icon(Icons.miscellaneous_services_rounded),
                    label: 'الخدمات',
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildFloatingActionButton() {
    return AnimatedBuilder(
      animation: _fabAnimationController,
      builder: (context, child) {
        return Transform.scale(
          scale: 1.0 + (_fabAnimationController.value * 0.1),
          child: FloatingActionButton(
            onPressed: _toggleFab,
            tooltip: 'المزيد',
            child: AnimatedRotation(
              turns: _fabAnimationController.value * 0.125,
              duration: const Duration(milliseconds: 300),
              child: Icon(
                _isFabOpen ? Icons.close_rounded : Icons.add_rounded,
                size: 28,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSideMenu() {
    return Drawer(
      width: MediaQuery.of(context).size.width * 0.85,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(28)),
      ),
      child: Column(
        children: [
          _buildDrawerHeader(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                _buildMenuSection('التنقل الرئيسي', [
                  _buildMenuListTile(
                    icon: Icons.home_rounded,
                    title: 'الرئيسية',
                    isSelected: _currentIndex == 0,
                    onTap: () {
                      _onTabChange(0);
                      Navigator.pop(context);
                    },
                  ),
                  _buildMenuListTile(
                    icon: Icons.school_rounded,
                    title: 'الدورات',
                    isSelected: _currentIndex == 1,
                    onTap: () {
                      _onTabChange(1);
                      Navigator.pop(context);
                    },
                  ),
                  _buildMenuListTile(
                    icon: Icons.person_rounded,
                    title: 'البروفايل',
                    isSelected: _currentIndex == 2,
                    onTap: () {
                      _onTabChange(2);
                      Navigator.pop(context);
                    },
                  ),
                ]),
                const SizedBox(height: 20),
                _buildMenuSection('الخدمات', [
                  _buildMenuListTile(
                    icon: Icons.shopping_bag_rounded,
                    title: 'المنتجات',
                    isSelected: _currentIndex == 3,
                    onTap: () {
                      _onTabChange(3);
                      Navigator.pop(context);
                    },
                  ),
                  _buildMenuListTile(
                    icon: Icons.miscellaneous_services_rounded,
                    title: 'الخدمات',
                    isSelected: _currentIndex == 4,
                    onTap: () {
                      _onTabChange(4);
                      Navigator.pop(context);
                    },
                  ),
                ]),
                const SizedBox(height: 20),
                _buildMenuSection('الإعدادات', [
                  _buildMenuListTile(
                    icon: Icons.settings_rounded,
                    title: 'الإعدادات',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => SettingsScreen(
                            isDarkMode: widget.isDarkMode,
                            onThemeChanged: widget.onThemeChanged,
                          ),
                        ),
                      );
                    },
                  ),
                  _buildMenuListTile(
                    icon: Icons.info_rounded,
                    title: 'عن التطبيق',
                    onTap: () {
                      Navigator.pop(context);
                      _navigateTo('about');
                    },
                  ),
                ]),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerHeader() {
    return Container(
      height: 200,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Theme.of(context).colorScheme.primary,
            Theme.of(context).colorScheme.secondary,
          ],
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(
                  Icons.school_rounded,
                  size: 40,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'أكاديميك برو',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const Text(
                'بوابة المعرفة الذكية',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuSection(String title, List<Widget> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        ...items,
      ],
    );
  }

  Widget _buildMenuListTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool isSelected = false,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 2),
      decoration: BoxDecoration(
        color: isSelected 
            ? Theme.of(context).colorScheme.primaryContainer
            : Colors.transparent,
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        leading: Icon(
          icon,
          color: isSelected 
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            color: isSelected 
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context).colorScheme.onSurface,
          ),
        ),
        onTap: onTap,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }

  void _navigateTo(String route) {
    // تنفيذ التنقل حسب المسار
  }

  void _showSearchDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('البحث'),
        content: const TextField(
          decoration: InputDecoration(
            hintText: 'ابحث عن...',
            prefixIcon: Icon(Icons.search_rounded),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('بحث'),
          ),
        ],
      ),
    );
  }
}

// باقي الكلاسات (WebViewProScreen, SettingsScreen, إلخ) ستبقى كما هي مع تحسينات طفيفة
class WebViewProScreen extends StatefulWidget {
  final String initialUrl;
  final String title;
  final String route;

  const WebViewProScreen({
    super.key,
    required this.initialUrl,
    required this.title,
    required this.route,
  });

  @override
  State<WebViewProScreen> createState() => _WebViewProScreenState();
}

class _WebViewProScreenState extends State<WebViewProScreen> {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Theme.of(context).colorScheme.surface,
            Theme.of(context).colorScheme.background,
          ],
        ),
      ),
      child: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 20),
            Text('جاري التحميل...'),
          ],
        ),
      ),
    );
  }
}

class SettingsScreen extends StatelessWidget {
  final bool isDarkMode;
  final Function(bool) onThemeChanged;

  const SettingsScreen({
    super.key,
    required this.isDarkMode,
    required this.onThemeChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('الإعدادات'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: SwitchListTile(
              title: const Text('الوضع الليلي'),
              subtitle: const Text('تفعيل الثيم المظلم'),
              value: isDarkMode,
              onChanged: onThemeChanged,
              secondary: Icon(
                isDarkMode ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
              ),
            ),
          ),
        ],
      ),
    );
  }
}



class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final List<AppNotification> _notifications = [];
  final StreamController<List<AppNotification>> _notificationController = 
      StreamController<List<AppNotification>>.broadcast();

  Stream<List<AppNotification>> get notificationStream => _notificationController.stream;
  List<AppNotification> get notifications => List.unmodifiable(_notifications);
  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  void addNotification(AppNotification notification) {
    _notifications.insert(0, notification);
    _notificationController.add(_notifications);
    
    // تشغيل اهتزاز خفيف
    HapticFeedback.lightImpact();
    
    // إزالة الإشعارات القديمة (الاحتفاظ بآخر 50 إشعار)
    if (_notifications.length > 50) {
      _notifications.removeRange(50, _notifications.length);
    }
  }

  void markAsRead(String id) {
    final index = _notifications.indexWhere((n) => n.id == id);
    if (index != -1) {
      _notifications[index] = _notifications[index].copyWith(isRead: true);
      _notificationController.add(_notifications);
    }
  }

  void markAllAsRead() {
    for (int i = 0; i < _notifications.length; i++) {
      _notifications[i] = _notifications[i].copyWith(isRead: true);
    }
    _notificationController.add(_notifications);
  }

  void removeNotification(String id) {
    _notifications.removeWhere((n) => n.id == id);
    _notificationController.add(_notifications);
  }

  void clearAll() {
    _notifications.clear();
    _notificationController.add(_notifications);
  }

  void dispose() {
    _notificationController.close();
  }

  // إشعارات تلقائية للترحيب والتحديثات
  void showWelcomeNotification() {
    addNotification(AppNotification(
      id: 'welcome_${DateTime.now().millisecondsSinceEpoch}',
      title: 'مرحباً بك!',
      message: 'نرحب بك في أكاديميك برو المحدث مع ميزات جديدة ومثيرة',
      type: NotificationType.info,
      timestamp: DateTime.now(),
      icon: Icons.waving_hand_rounded,
      color: Colors.blue,
    ));
  }

  void showUpdateNotification() {
    addNotification(AppNotification(
      id: 'update_${DateTime.now().millisecondsSinceEpoch}',
      title: 'تحديث جديد!',
      message: 'تم تحديث التطبيق بميزات جديدة وتحسينات في الأداء',
      type: NotificationType.success,
      timestamp: DateTime.now(),
      icon: Icons.system_update_rounded,
      color: Colors.green,
    ));
  }

  void showCourseReminder(String courseName) {
    addNotification(AppNotification(
      id: 'course_${DateTime.now().millisecondsSinceEpoch}',
      title: 'تذكير بالدورة',
      message: 'لديك درس في دورة $courseName خلال 30 دقيقة',
      type: NotificationType.reminder,
      timestamp: DateTime.now(),
      icon: Icons.schedule_rounded,
      color: Colors.orange,
    ));
  }

  void showAchievementNotification(String achievement) {
    addNotification(AppNotification(
      id: 'achievement_${DateTime.now().millisecondsSinceEpoch}',
      title: 'إنجاز جديد! 🎉',
      message: 'تهانينا! لقد حققت: $achievement',
      type: NotificationType.achievement,
      timestamp: DateTime.now(),
      icon: Icons.emoji_events_rounded,
      color: Colors.amber,
    ));
  }
}

enum NotificationType {
  info,
  success,
  warning,
  error,
  reminder,
  achievement,
}

class AppNotification {
  final String id;
  final String title;
  final String message;
  final NotificationType type;
  final DateTime timestamp;
  final bool isRead;
  final IconData? icon;
  final Color? color;
  final String? actionText;
  final VoidCallback? onAction;

  const AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.timestamp,
    this.isRead = false,
    this.icon,
    this.color,
    this.actionText,
    this.onAction,
  });

  AppNotification copyWith({
    String? id,
    String? title,
    String? message,
    NotificationType? type,
    DateTime? timestamp,
    bool? isRead,
    IconData? icon,
    Color? color,
    String? actionText,
    VoidCallback? onAction,
  }) {
    return AppNotification(
      id: id ?? this.id,
      title: title ?? this.title,
      message: message ?? this.message,
      type: type ?? this.type,
      timestamp: timestamp ?? this.timestamp,
      isRead: isRead ?? this.isRead,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      actionText: actionText ?? this.actionText,
      onAction: onAction ?? this.onAction,
    );
  }

  String get timeAgo {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 1) {
      return 'الآن';
    } else if (difference.inMinutes < 60) {
      return 'منذ ${difference.inMinutes} دقيقة';
    } else if (difference.inHours < 24) {
      return 'منذ ${difference.inHours} ساعة';
    } else if (difference.inDays < 7) {
      return 'منذ ${difference.inDays} يوم';
    } else {
      return 'منذ ${(difference.inDays / 7).floor()} أسبوع';
    }
  }
}

class NotificationPanel extends StatefulWidget {
  const NotificationPanel({super.key});

  @override
  State<NotificationPanel> createState() => _NotificationPanelState();
}

class _NotificationPanelState extends State<NotificationPanel>
    with TickerProviderStateMixin {
  late AnimationController _slideController;
  late AnimationController _fadeController;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, -1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutCubic,
    ));
    
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(_fadeController);
    
    _slideController.forward();
    _fadeController.forward();
  }

  @override
  void dispose() {
    _slideController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: _slideAnimation,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: Container(
          height: MediaQuery.of(context).size.height * 0.7,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(24),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 20,
                spreadRadius: 0,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            children: [
              _buildHeader(),
              Expanded(
                child: _buildNotificationList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Theme.of(context).colorScheme.primary,
            Theme.of(context).colorScheme.secondary,
          ],
        ),
      ),
      child: SafeArea(
        child: Row(
          children: [
            Icon(
              Icons.notifications_rounded,
              color: Colors.white,
              size: 28,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'الإشعارات',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  StreamBuilder<List<AppNotification>>(
                    stream: NotificationService().notificationStream,
                    builder: (context, snapshot) {
                      final unreadCount = NotificationService().unreadCount;
                      return Text(
                        unreadCount > 0 
                            ? '$unreadCount إشعار غير مقروء'
                            : 'جميع الإشعارات مقروءة',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.mark_email_read_rounded, color: Colors.white),
              onPressed: () {
                NotificationService().markAllAsRead();
                HapticFeedback.lightImpact();
              },
              tooltip: 'تحديد الكل كمقروء',
            ),
            IconButton(
              icon: const Icon(Icons.close_rounded, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationList() {
    return StreamBuilder<List<AppNotification>>(
      stream: NotificationService().notificationStream,
      builder: (context, snapshot) {
        final notifications = snapshot.data ?? [];
        
        if (notifications.isEmpty) {
          return _buildEmptyState();
        }
        
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: notifications.length,
          itemBuilder: (context, index) {
            return _buildNotificationItem(notifications[index], index);
          },
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.notifications_none_rounded,
            size: 64,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 16),
          Text(
            'لا توجد إشعارات',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'ستظهر الإشعارات الجديدة هنا',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationItem(AppNotification notification, int index) {
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 200 + (index * 50)),
      tween: Tween(begin: 0.0, end: 1.0),
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, (1 - value) * 50),
          child: Opacity(
            opacity: value,
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: notification.isRead 
                    ? Theme.of(context).colorScheme.surface
                    : Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: notification.isRead
                      ? Theme.of(context).colorScheme.outline.withOpacity(0.2)
                      : Theme.of(context).colorScheme.primary.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.all(16),
                leading: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: (notification.color ?? _getTypeColor(notification.type))
                        .withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    notification.icon ?? _getTypeIcon(notification.type),
                    color: notification.color ?? _getTypeColor(notification.type),
                    size: 24,
                  ),
                ),
                title: Text(
                  notification.title,
                  style: TextStyle(
                    fontWeight: notification.isRead ? FontWeight.w500 : FontWeight.w600,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 4),
                    Text(
                      notification.message,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.access_time_rounded,
                          size: 14,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          notification.timeAgo,
                          style: TextStyle(
                            fontSize: 12,
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                trailing: PopupMenuButton<String>(
                  icon: Icon(
                    Icons.more_vert_rounded,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  onSelected: (value) {
                    switch (value) {
                      case 'mark_read':
                        NotificationService().markAsRead(notification.id);
                        break;
                      case 'remove':
                        NotificationService().removeNotification(notification.id);
                        break;
                    }
                  },
                  itemBuilder: (context) => [
                    if (!notification.isRead)
                      PopupMenuItem(
                        value: 'mark_read',
                        child: Row(
                          children: [
                            Icon(Icons.mark_email_read_rounded),
                            SizedBox(width: 8),
                            Text('تحديد كمقروء'),
                          ],
                        ),
                      ),
                    PopupMenuItem(
                      value: 'remove',
                      child: Row(
                        children: [
                          Icon(Icons.delete_outline_rounded),
                          SizedBox(width: 8),
                          Text('حذف'),
                        ],
                      ),
                    ),
                  ],
                ),
                onTap: () {
                  if (!notification.isRead) {
                    NotificationService().markAsRead(notification.id);
                  }
                  notification.onAction?.call();
                },
              ),
            ),
          ),
        );
      },
    );
  }

  IconData _getTypeIcon(NotificationType type) {
    switch (type) {
      case NotificationType.info:
        return Icons.info_outline_rounded;
      case NotificationType.success:
        return Icons.check_circle_outline_rounded;
      case NotificationType.warning:
        return Icons.warning_amber_rounded;
      case NotificationType.error:
        return Icons.error_outline_rounded;
      case NotificationType.reminder:
        return Icons.schedule_rounded;
      case NotificationType.achievement:
        return Icons.emoji_events_rounded;
    }
  }

  Color _getTypeColor(NotificationType type) {
    switch (type) {
      case NotificationType.info:
        return Colors.blue;
      case NotificationType.success:
        return Colors.green;
      case NotificationType.warning:
        return Colors.orange;
      case NotificationType.error:
        return Colors.red;
      case NotificationType.reminder:
        return Colors.purple;
      case NotificationType.achievement:
        return Colors.amber;
    }
  }
}



class SearchService {
  static final SearchService _instance = SearchService._internal();
  factory SearchService() => _instance;
  SearchService._internal();

  final List<String> _searchHistory = [];
  final List<SearchResult> _recentResults = [];
  final StreamController<List<String>> _suggestionsController = 
      StreamController<List<String>>.broadcast();

  Stream<List<String>> get suggestionsStream => _suggestionsController.stream;
  List<String> get searchHistory => List.unmodifiable(_searchHistory);

  // قاعدة بيانات وهمية للبحث
  final List<SearchableItem> _database = [
    SearchableItem(
      id: '1',
      title: 'دورة البرمجة المتقدمة',
      description: 'تعلم البرمجة المتقدمة مع أحدث التقنيات',
      category: 'دورات',
      tags: ['برمجة', 'تطوير', 'تقنية'],
      type: SearchItemType.course,
    ),
    SearchableItem(
      id: '2',
      title: 'أساسيات التصميم',
      description: 'تعلم أساسيات التصميم الجرافيكي',
      category: 'دورات',
      tags: ['تصميم', 'جرافيك', 'فوتوشوب'],
      type: SearchItemType.course,
    ),
    SearchableItem(
      id: '3',
      title: 'كتاب الذكاء الاصطناعي',
      description: 'دليل شامل للذكاء الاصطناعي وتطبيقاته',
      category: 'كتب',
      tags: ['ذكاء اصطناعي', 'تعلم آلة', 'تقنية'],
      type: SearchItemType.book,
    ),
    SearchableItem(
      id: '4',
      title: 'مشروع تطبيق الجوال',
      description: 'مشروع تطوير تطبيق جوال متكامل',
      category: 'مشاريع',
      tags: ['تطبيق', 'جوال', 'فلاتر'],
      type: SearchItemType.project,
    ),
    SearchableItem(
      id: '5',
      title: 'خدمة الاستشارات التقنية',
      description: 'استشارات تقنية متخصصة للشركات',
      category: 'خدمات',
      tags: ['استشارات', 'تقنية', 'شركات'],
      type: SearchItemType.service,
    ),
  ];

  Future<List<SearchResult>> search(String query, {
    SearchFilter? filter,
    int limit = 20,
  }) async {
    if (query.trim().isEmpty) return [];

    // إضافة إلى تاريخ البحث
    _addToHistory(query);

    // محاكاة تأخير الشبكة
    await Future.delayed(const Duration(milliseconds: 300));

    final results = <SearchResult>[];
    final lowerQuery = query.toLowerCase();

    for (final item in _database) {
      double score = 0;

      // البحث في العنوان (أولوية عالية)
      if (item.title.toLowerCase().contains(lowerQuery)) {
        score += 10;
        if (item.title.toLowerCase().startsWith(lowerQuery)) {
          score += 5; // أولوية إضافية للمطابقة في البداية
        }
      }

      // البحث في الوصف
      if (item.description.toLowerCase().contains(lowerQuery)) {
        score += 5;
      }

      // البحث في العلامات
      for (final tag in item.tags) {
        if (tag.toLowerCase().contains(lowerQuery)) {
          score += 3;
        }
      }

      // البحث في الفئة
      if (item.category.toLowerCase().contains(lowerQuery)) {
        score += 2;
      }

      // تطبيق الفلتر
      if (filter != null && !_matchesFilter(item, filter)) {
        score = 0;
      }

      if (score > 0) {
        results.add(SearchResult(
          item: item,
          score: score,
          highlightedTitle: _highlightText(item.title, query),
          highlightedDescription: _highlightText(item.description, query),
        ));
      }
    }

    // ترتيب النتائج حسب النقاط
    results.sort((a, b) => b.score.compareTo(a.score));

    // تحديد عدد النتائج
    final limitedResults = results.take(limit).toList();

    // حفظ النتائج الحديثة
    _recentResults.clear();
    _recentResults.addAll(limitedResults);

    return limitedResults;
  }

  List<String> getSuggestions(String query) {
    if (query.trim().isEmpty) return _getPopularSuggestions();

    final suggestions = <String>[];
    final lowerQuery = query.toLowerCase();

    // اقتراحات من تاريخ البحث
    for (final historyItem in _searchHistory.reversed) {
      if (historyItem.toLowerCase().contains(lowerQuery) && 
          !suggestions.contains(historyItem)) {
        suggestions.add(historyItem);
      }
    }

    // اقتراحات من قاعدة البيانات
    for (final item in _database) {
      // من العناوين
      if (item.title.toLowerCase().contains(lowerQuery) && 
          !suggestions.contains(item.title)) {
        suggestions.add(item.title);
      }

      // من العلامات
      for (final tag in item.tags) {
        if (tag.toLowerCase().contains(lowerQuery) && 
            !suggestions.contains(tag)) {
          suggestions.add(tag);
        }
      }
    }

    return suggestions.take(8).toList();
  }

  List<String> _getPopularSuggestions() {
    return [
      'دورات البرمجة',
      'تصميم جرافيك',
      'ذكاء اصطناعي',
      'تطوير تطبيقات',
      'استشارات تقنية',
      'مشاريع تخرج',
    ];
  }

  void _addToHistory(String query) {
    _searchHistory.remove(query); // إزالة إذا كان موجود
    _searchHistory.insert(0, query); // إضافة في المقدمة
    
    // الاحتفاظ بآخر 20 عملية بحث
    if (_searchHistory.length > 20) {
      _searchHistory.removeRange(20, _searchHistory.length);
    }
  }

  bool _matchesFilter(SearchableItem item, SearchFilter filter) {
    if (filter.types.isNotEmpty && !filter.types.contains(item.type)) {
      return false;
    }
    
    if (filter.categories.isNotEmpty && !filter.categories.contains(item.category)) {
      return false;
    }

    return true;
  }

  String _highlightText(String text, String query) {
    if (query.trim().isEmpty) return text;
    
    final lowerText = text.toLowerCase();
    final lowerQuery = query.toLowerCase();
    
    if (!lowerText.contains(lowerQuery)) return text;
    
    final index = lowerText.indexOf(lowerQuery);
    if (index == -1) return text;
    
    return text.substring(0, index) + 
           '**${text.substring(index, index + query.length)}**' +
           text.substring(index + query.length);
  }

  void clearHistory() {
    _searchHistory.clear();
  }

  void removeFromHistory(String query) {
    _searchHistory.remove(query);
  }
}

enum SearchItemType {
  course,
  book,
  project,
  service,
  article,
}

class SearchableItem {
  final String id;
  final String title;
  final String description;
  final String category;
  final List<String> tags;
  final SearchItemType type;
  final String? imageUrl;
  final DateTime? createdAt;

  const SearchableItem({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.tags,
    required this.type,
    this.imageUrl,
    this.createdAt,
  });
}

class SearchResult {
  final SearchableItem item;
  final double score;
  final String highlightedTitle;
  final String highlightedDescription;

  const SearchResult({
    required this.item,
    required this.score,
    required this.highlightedTitle,
    required this.highlightedDescription,
  });
}

class SearchFilter {
  final List<SearchItemType> types;
  final List<String> categories;
  final DateRange? dateRange;

  const SearchFilter({
    this.types = const [],
    this.categories = const [],
    this.dateRange,
  });
}

class DateRange {
  final DateTime start;
  final DateTime end;

  const DateRange({required this.start, required this.end});
}

class AdvancedSearchDialog extends StatefulWidget {
  final String initialQuery;
  final Function(String)? onSearch;

  const AdvancedSearchDialog({
    super.key,
    this.initialQuery = '',
    this.onSearch,
  });

  @override
  State<AdvancedSearchDialog> createState() => _AdvancedSearchDialogState();
}

class _AdvancedSearchDialogState extends State<AdvancedSearchDialog>
    with TickerProviderStateMixin {
  late TextEditingController _searchController;
  late AnimationController _slideController;
  late AnimationController _fadeController;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

  List<SearchResult> _results = [];
  List<String> _suggestions = [];
  bool _isLoading = false;
  bool _showSuggestions = true;
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    
    _searchController = TextEditingController(text: widget.initialQuery);
    
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutCubic,
    ));
    
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(_fadeController);
    
    _slideController.forward();
    _fadeController.forward();
    
    _searchController.addListener(_onSearchChanged);
    _loadSuggestions();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _slideController.dispose();
    _fadeController.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }

  void _onSearchChanged() {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      if (_searchController.text.trim().isEmpty) {
        _loadSuggestions();
      } else {
        _performSearch();
      }
    });
  }

  void _loadSuggestions() {
    setState(() {
      _suggestions = SearchService().getSuggestions(_searchController.text);
      _showSuggestions = true;
      _results = [];
    });
  }

  void _performSearch() async {
    if (_searchController.text.trim().isEmpty) return;

    setState(() {
      _isLoading = true;
      _showSuggestions = false;
    });

    try {
      final results = await SearchService().search(_searchController.text);
      setState(() {
        _results = results;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: _slideAnimation,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: Container(
          height: MediaQuery.of(context).size.height * 0.9,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(24),
            ),
          ),
          child: Column(
            children: [
              _buildHeader(),
              _buildSearchBar(),
              Expanded(
                child: _buildContent(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Theme.of(context).colorScheme.primary,
            Theme.of(context).colorScheme.secondary,
          ],
        ),
      ),
      child: SafeArea(
        child: Row(
          children: [
            Icon(
              Icons.search_rounded,
              color: Colors.white,
              size: 28,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'البحث المتقدم',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.close_rounded, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'ابحث عن الدورات، الكتب، المشاريع...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () {
                          _searchController.clear();
                          _loadSuggestions();
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              onSubmitted: (value) {
                _performSearch();
                widget.onSearch?.call(value);
              },
            ),
          ),
          const SizedBox(width: 12),
          IconButton(
            icon: const Icon(Icons.mic_rounded),
            onPressed: _startVoiceSearch,
            style: IconButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              foregroundColor: Theme.of(context).colorScheme.primary,
            ),
            tooltip: 'البحث الصوتي',
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return _buildLoadingState();
    }

    if (_showSuggestions) {
      return _buildSuggestions();
    }

    if (_results.isEmpty && _searchController.text.isNotEmpty) {
      return _buildEmptyState();
    }

    return _buildResults();
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text(
            'جاري البحث...',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }

  Widget _buildSuggestions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (SearchService().searchHistory.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(
                  Icons.history_rounded,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                Text(
                  'عمليات البحث الأخيرة',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () {
                    SearchService().clearHistory();
                    _loadSuggestions();
                  },
                  child: const Text('مسح الكل'),
                ),
              ],
            ),
          ),
          ...SearchService().searchHistory.take(5).map((query) =>
            ListTile(
              leading: const Icon(Icons.history_rounded),
              title: Text(query),
              trailing: IconButton(
                icon: const Icon(Icons.close_rounded),
                onPressed: () {
                  SearchService().removeFromHistory(query);
                  _loadSuggestions();
                },
              ),
              onTap: () {
                _searchController.text = query;
                _performSearch();
              },
            ),
          ),
          const Divider(),
        ],
        
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(
                Icons.lightbulb_outline_rounded,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 8),
              Text(
                'اقتراحات البحث',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        
        Expanded(
          child: ListView.builder(
            itemCount: _suggestions.length,
            itemBuilder: (context, index) {
              final suggestion = _suggestions[index];
              return ListTile(
                leading: const Icon(Icons.search_rounded),
                title: Text(suggestion),
                onTap: () {
                  _searchController.text = suggestion;
                  _performSearch();
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off_rounded,
            size: 64,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 16),
          Text(
            'لم يتم العثور على نتائج',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'جرب استخدام كلمات مختلفة أو أقل تحديداً',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildResults() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _results.length,
      itemBuilder: (context, index) {
        return _buildResultItem(_results[index], index);
      },
    );
  }

  Widget _buildResultItem(SearchResult result, int index) {
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 200 + (index * 50)),
      tween: Tween(begin: 0.0, end: 1.0),
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, (1 - value) * 50),
          child: Opacity(
            opacity: value,
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
                ),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.all(16),
                leading: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _getTypeColor(result.item.type).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    _getTypeIcon(result.item.type),
                    color: _getTypeColor(result.item.type),
                  ),
                ),
                title: Text(
                  result.item.title,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 4),
                    Text(result.item.description),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: result.item.tags.take(3).map((tag) =>
                        Chip(
                          label: Text(
                            tag,
                            style: const TextStyle(fontSize: 12),
                          ),
                          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                      ).toList(),
                    ),
                  ],
                ),
                onTap: () {
                  // التنقل إلى تفاصيل العنصر
                  Navigator.pop(context);
                  widget.onSearch?.call(_searchController.text);
                },
              ),
            ),
          ),
        );
      },
    );
  }

  IconData _getTypeIcon(SearchItemType type) {
    switch (type) {
      case SearchItemType.course:
        return Icons.school_rounded;
      case SearchItemType.book:
        return Icons.book_rounded;
      case SearchItemType.project:
        return Icons.work_rounded;
      case SearchItemType.service:
        return Icons.miscellaneous_services_rounded;
      case SearchItemType.article:
        return Icons.article_rounded;
    }
  }

  Color _getTypeColor(SearchItemType type) {
    switch (type) {
      case SearchItemType.course:
        return Colors.blue;
      case SearchItemType.book:
        return Colors.green;
      case SearchItemType.project:
        return Colors.orange;
      case SearchItemType.service:
        return Colors.purple;
      case SearchItemType.article:
        return Colors.red;
    }
  }

  void _startVoiceSearch() {
    // محاكاة البحث الصوتي
    HapticFeedback.mediumImpact();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('البحث الصوتي'),
        content: const Text('ميزة البحث الصوتي ستكون متاحة قريباً'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('موافق'),
          ),
        ],
      ),
    );
  }
}


class AnimatedCounter extends StatefulWidget {
  final int value;
  final Duration duration;
  final TextStyle? textStyle;
  final String? prefix;
  final String? suffix;

  const AnimatedCounter({
    super.key,
    required this.value,
    this.duration = const Duration(milliseconds: 1000),
    this.textStyle,
    this.prefix,
    this.suffix,
  });

  @override
  State<AnimatedCounter> createState() => _AnimatedCounterState();
}

class _AnimatedCounterState extends State<AnimatedCounter>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  int _currentValue = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: widget.duration, vsync: this);
    _animation = Tween<double>(begin: 0, end: widget.value.toDouble())
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    
    _animation.addListener(() {
      setState(() {
        _currentValue = _animation.value.round();
      });
    });
    
    _controller.forward();
  }

  @override
  void didUpdateWidget(AnimatedCounter oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _animation = Tween<double>(
        begin: _currentValue.toDouble(),
        end: widget.value.toDouble(),
      ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
      _controller.reset();
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      '${widget.prefix ?? ''}$_currentValue${widget.suffix ?? ''}',
      style: widget.textStyle,
    );
  }
}

class PulsingWidget extends StatefulWidget {
  final Widget child;
  final Duration duration;
  final double minScale;
  final double maxScale;
  final bool repeat;

  const PulsingWidget({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 1000),
    this.minScale = 0.95,
    this.maxScale = 1.05,
    this.repeat = true,
  });

  @override
  State<PulsingWidget> createState() => _PulsingWidgetState();
}

class _PulsingWidgetState extends State<PulsingWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: widget.duration, vsync: this);
    _animation = Tween<double>(begin: widget.minScale, end: widget.maxScale)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
    
    if (widget.repeat) {
      _controller.repeat(reverse: true);
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Transform.scale(
          scale: _animation.value,
          child: widget.child,
        );
      },
    );
  }
}

class ShimmerWidget extends StatefulWidget {
  final Widget child;
  final Color? baseColor;
  final Color? highlightColor;
  final Duration duration;

  const ShimmerWidget({
    super.key,
    required this.child,
    this.baseColor,
    this.highlightColor,
    this.duration = const Duration(milliseconds: 1500),
  });

  @override
  State<ShimmerWidget> createState() => _ShimmerWidgetState();
}

class _ShimmerWidgetState extends State<ShimmerWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: widget.duration, vsync: this);
    _animation = Tween<double>(begin: -1.0, end: 2.0)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
    _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final baseColor = widget.baseColor ?? Colors.grey.shade300;
    final highlightColor = widget.highlightColor ?? Colors.grey.shade100;

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return ShaderMask(
          shaderCallback: (bounds) {
            return LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [baseColor, highlightColor, baseColor],
              stops: [
                math.max(0.0, _animation.value - 0.3),
                _animation.value,
                math.min(1.0, _animation.value + 0.3),
              ],
            ).createShader(bounds);
          },
          child: widget.child,
        );
      },
    );
  }
}

class FloatingParticles extends StatefulWidget {
  final int numberOfParticles;
  final Color particleColor;
  final double minSize;
  final double maxSize;
  final Duration animationDuration;

  const FloatingParticles({
    super.key,
    this.numberOfParticles = 20,
    this.particleColor = Colors.white,
    this.minSize = 2,
    this.maxSize = 6,
    this.animationDuration = const Duration(seconds: 10),
  });

  @override
  State<FloatingParticles> createState() => _FloatingParticlesState();
}

class _FloatingParticlesState extends State<FloatingParticles>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late List<Particle> _particles;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.animationDuration,
      vsync: this,
    );
    
    _particles = List.generate(widget.numberOfParticles, (index) {
      return Particle(
        x: math.Random().nextDouble(),
        y: math.Random().nextDouble(),
        size: widget.minSize + math.Random().nextDouble() * (widget.maxSize - widget.minSize),
        speed: 0.1 + math.Random().nextDouble() * 0.3,
        opacity: 0.3 + math.Random().nextDouble() * 0.7,
      );
    });
    
    _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          painter: ParticlesPainter(_particles, _controller.value, widget.particleColor),
          size: Size.infinite,
        );
      },
    );
  }
}

class Particle {
  double x;
  double y;
  final double size;
  final double speed;
  final double opacity;

  Particle({
    required this.x,
    required this.y,
    required this.size,
    required this.speed,
    required this.opacity,
  });
}

class ParticlesPainter extends CustomPainter {
  final List<Particle> particles;
  final double animationValue;
  final Color color;

  ParticlesPainter(this.particles, this.animationValue, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;

    for (final particle in particles) {
      // تحديث موقع الجسيم
      particle.y = (particle.y - particle.speed * 0.01) % 1.0;
      if (particle.y < 0) particle.y = 1.0;

      final x = particle.x * size.width;
      final y = particle.y * size.height;

      paint.color = color.withOpacity(particle.opacity);
      canvas.drawCircle(Offset(x, y), particle.size, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class WaveAnimation extends StatefulWidget {
  final Color color;
  final double height;
  final Duration duration;

  const WaveAnimation({
    super.key,
    required this.color,
    this.height = 100,
    this.duration = const Duration(seconds: 3),
  });

  @override
  State<WaveAnimation> createState() => _WaveAnimationState();
}

class _WaveAnimationState extends State<WaveAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: widget.duration, vsync: this);
    _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          painter: WavePainter(_controller.value, widget.color),
          size: Size(double.infinity, widget.height),
        );
      },
    );
  }
}

class WavePainter extends CustomPainter {
  final double animationValue;
  final Color color;

  WavePainter(this.animationValue, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path();
    final waveHeight = size.height * 0.2;
    final waveLength = size.width / 2;

    path.moveTo(0, size.height);

    for (double x = 0; x <= size.width; x++) {
      final y = size.height - waveHeight * 
          math.sin((x / waveLength * 2 * math.pi) + (animationValue * 2 * math.pi));
      path.lineTo(x, y);
    }

    path.lineTo(size.width, size.height);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class TypewriterText extends StatefulWidget {
  final String text;
  final Duration duration;
  final TextStyle? textStyle;
  final VoidCallback? onComplete;

  const TypewriterText({
    super.key,
    required this.text,
    this.duration = const Duration(milliseconds: 50),
    this.textStyle,
    this.onComplete,
  });

  @override
  State<TypewriterText> createState() => _TypewriterTextState();
}

class _TypewriterTextState extends State<TypewriterText> {
  String _displayedText = '';
  int _currentIndex = 0;
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    _startTyping();
  }

  void _startTyping() {
    _timer = Timer.periodic(widget.duration, (timer) {
      if (_currentIndex < widget.text.length) {
        setState(() {
          _displayedText += widget.text[_currentIndex];
          _currentIndex++;
        });
      } else {
        timer.cancel();
        widget.onComplete?.call();
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      _displayedText,
      style: widget.textStyle,
    );
  }
}

class GlowingBorder extends StatefulWidget {
  final Widget child;
  final Color glowColor;
  final double glowRadius;
  final Duration duration;

  const GlowingBorder({
    super.key,
    required this.child,
    required this.glowColor,
    this.glowRadius = 10,
    this.duration = const Duration(milliseconds: 2000),
  });

  @override
  State<GlowingBorder> createState() => _GlowingBorderState();
}

class _GlowingBorderState extends State<GlowingBorder>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: widget.duration, vsync: this);
    _animation = Tween<double>(begin: 0.3, end: 1.0)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
    _controller.repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: widget.glowColor.withOpacity(_animation.value),
                blurRadius: widget.glowRadius,
                spreadRadius: widget.glowRadius / 2,
              ),
            ],
          ),
          child: widget.child,
        );
      },
    );
  }
}

class BouncingWidget extends StatefulWidget {
  final Widget child;
  final Duration duration;
  final double bounceHeight;

  const BouncingWidget({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 1000),
    this.bounceHeight = 10,
  });

  @override
  State<BouncingWidget> createState() => _BouncingWidgetState();
}

class _BouncingWidgetState extends State<BouncingWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: widget.duration, vsync: this);
    _animation = Tween<double>(begin: 0, end: widget.bounceHeight)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.bounceOut));
    _controller.repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, -_animation.value),
          child: widget.child,
        );
      },
    );
  }
}

class RotatingWidget extends StatefulWidget {
  final Widget child;
  final Duration duration;
  final bool clockwise;

  const RotatingWidget({
    super.key,
    required this.child,
    this.duration = const Duration(seconds: 2),
    this.clockwise = true,
  });

  @override
  State<RotatingWidget> createState() => _RotatingWidgetState();
}

class _RotatingWidgetState extends State<RotatingWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: widget.duration, vsync: this);
    _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.rotate(
          angle: _controller.value * 2 * math.pi * (widget.clockwise ? 1 : -1),
          child: widget.child,
        );
      },
    );
  }
}

class ModernButton extends StatefulWidget {
  final String text;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final EdgeInsetsGeometry? padding;
  final BorderRadius? borderRadius;
  final double? elevation;
  final bool isLoading;
  final bool enableRipple;
  final bool enableGlow;
  final List<Color>? gradientColors;
  final ModernButtonStyle style;

  const ModernButton({
    super.key,
    required this.text,
    this.onPressed,
    this.icon,
    this.backgroundColor,
    this.foregroundColor,
    this.padding,
    this.borderRadius,
    this.elevation,
    this.isLoading = false,
    this.enableRipple = true,
    this.enableGlow = false,
    this.gradientColors,
    this.style = ModernButtonStyle.filled,
  });

  @override
  State<ModernButton> createState() => _ModernButtonState();
}

enum ModernButtonStyle {
  filled,
  outlined,
  text,
  gradient,
  glass,
  neumorphic,
}

class _ModernButtonState extends State<ModernButton>
    with TickerProviderStateMixin {
  late AnimationController _hoverController;
  late AnimationController _pressController;
  late AnimationController _glowController;
  late AnimationController _loadingController;
  
  late Animation<double> _scaleAnimation;
  late Animation<double> _elevationAnimation;
  late Animation<double> _glowAnimation;
  late Animation<double> _rotationAnimation;
  
  bool _isHovered = false;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    
    _hoverController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    
    _pressController = AnimationController(
      duration: const Duration(milliseconds: 100),
      vsync: this,
    );
    
    _glowController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );
    
    _loadingController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.05,
    ).animate(CurvedAnimation(
      parent: _hoverController,
      curve: Curves.easeOutCubic,
    ));
    
    _elevationAnimation = Tween<double>(
      begin: widget.elevation ?? 4,
      end: (widget.elevation ?? 4) * 1.5,
    ).animate(CurvedAnimation(
      parent: _hoverController,
      curve: Curves.easeOutCubic,
    ));
    
    _glowAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _glowController,
      curve: Curves.easeInOut,
    ));
    
    _rotationAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _loadingController,
      curve: Curves.linear,
    ));
    
    if (widget.enableGlow) {
      _glowController.repeat(reverse: true);
    }
    
    if (widget.isLoading) {
      _loadingController.repeat();
    }
  }

  @override
  void didUpdateWidget(ModernButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isLoading != oldWidget.isLoading) {
      if (widget.isLoading) {
        _loadingController.repeat();
      } else {
        _loadingController.stop();
        _loadingController.reset();
      }
    }
  }

  @override
  void dispose() {
    _hoverController.dispose();
    _pressController.dispose();
    _glowController.dispose();
    _loadingController.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    setState(() => _isPressed = true);
    _pressController.forward();
    HapticFeedback.lightImpact();
  }

  void _onTapUp(TapUpDetails details) {
    setState(() => _isPressed = false);
    _pressController.reverse();
  }

  void _onTapCancel() {
    setState(() => _isPressed = false);
    _pressController.reverse();
  }

  void _onHover(bool isHovered) {
    setState(() => _isHovered = isHovered);
    if (isHovered) {
      _hoverController.forward();
    } else {
      _hoverController.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([
        _hoverController,
        _pressController,
        _glowController,
        _loadingController,
      ]),
      builder: (context, child) {
        return MouseRegion(
          onEnter: (_) => _onHover(true),
          onExit: (_) => _onHover(false),
          child: GestureDetector(
            onTapDown: widget.onPressed != null ? _onTapDown : null,
            onTapUp: widget.onPressed != null ? _onTapUp : null,
            onTapCancel: widget.onPressed != null ? _onTapCancel : null,
            onTap: widget.onPressed != null && !widget.isLoading 
                ? widget.onPressed 
                : null,
            child: Transform.scale(
              scale: _scaleAnimation.value * (1.0 - (_pressController.value * 0.05)),
              child: _buildButtonByStyle(),
            ),
          ),
        );
      },
    );
  }

  Widget _buildButtonByStyle() {
    switch (widget.style) {
      case ModernButtonStyle.filled:
        return _buildFilledButton();
      case ModernButtonStyle.outlined:
        return _buildOutlinedButton();
      case ModernButtonStyle.text:
        return _buildTextButton();
      case ModernButtonStyle.gradient:
        return _buildGradientButton();
      case ModernButtonStyle.glass:
        return _buildGlassButton();
      case ModernButtonStyle.neumorphic:
        return _buildNeumorphicButton();
    }
  }

  Widget _buildFilledButton() {
    return Container(
      padding: widget.padding ?? const EdgeInsets.symmetric(
        horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        color: widget.backgroundColor ?? Theme.of(context).colorScheme.primary,
        borderRadius: widget.borderRadius ?? BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: (widget.backgroundColor ?? Theme.of(context).colorScheme.primary)
                .withOpacity(0.3),
            blurRadius: _elevationAnimation.value * 2,
            spreadRadius: _elevationAnimation.value * 0.5,
            offset: Offset(0, _elevationAnimation.value),
          ),
          if (widget.enableGlow)
            BoxShadow(
              color: (widget.backgroundColor ?? Theme.of(context).colorScheme.primary)
                  .withOpacity(_glowAnimation.value * 0.5),
              blurRadius: 20,
              spreadRadius: 2,
            ),
        ],
      ),
      child: _buildButtonContent(),
    );
  }

  Widget _buildOutlinedButton() {
    return Container(
      padding: widget.padding ?? const EdgeInsets.symmetric(
        horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        color: _isHovered 
            ? (widget.backgroundColor ?? Theme.of(context).colorScheme.primary)
                .withOpacity(0.1)
            : Colors.transparent,
        borderRadius: widget.borderRadius ?? BorderRadius.circular(16),
        border: Border.all(
          color: widget.backgroundColor ?? Theme.of(context).colorScheme.primary,
          width: 2,
        ),
        boxShadow: _isHovered ? [
          BoxShadow(
            color: (widget.backgroundColor ?? Theme.of(context).colorScheme.primary)
                .withOpacity(0.2),
            blurRadius: 8,
            spreadRadius: 1,
          ),
        ] : null,
      ),
      child: _buildButtonContent(),
    );
  }

  Widget _buildTextButton() {
    return Container(
      padding: widget.padding ?? const EdgeInsets.symmetric(
        horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: _isHovered 
            ? (widget.backgroundColor ?? Theme.of(context).colorScheme.primary)
                .withOpacity(0.1)
            : Colors.transparent,
        borderRadius: widget.borderRadius ?? BorderRadius.circular(12),
      ),
      child: _buildButtonContent(),
    );
  }

  Widget _buildGradientButton() {
    return Container(
      padding: widget.padding ?? const EdgeInsets.symmetric(
        horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: widget.gradientColors ?? [
            Theme.of(context).colorScheme.primary,
            Theme.of(context).colorScheme.secondary,
          ],
        ),
        borderRadius: widget.borderRadius ?? BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: (widget.gradientColors?.first ?? Theme.of(context).colorScheme.primary)
                .withOpacity(0.3),
            blurRadius: _elevationAnimation.value * 2,
            spreadRadius: _elevationAnimation.value * 0.5,
            offset: Offset(0, _elevationAnimation.value),
          ),
        ],
      ),
      child: _buildButtonContent(),
    );
  }

  Widget _buildGlassButton() {
    return ClipRRect(
      borderRadius: widget.borderRadius ?? BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: widget.padding ?? const EdgeInsets.symmetric(
            horizontal: 24, vertical: 16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface.withOpacity(0.2),
            borderRadius: widget.borderRadius ?? BorderRadius.circular(16),
            border: Border.all(
              color: Theme.of(context).colorScheme.outline.withOpacity(0.3),
              width: 1,
            ),
          ),
          child: _buildButtonContent(),
        ),
      ),
    );
  }

  Widget _buildNeumorphicButton() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseColor = Theme.of(context).colorScheme.surface;
    
    return Container(
      padding: widget.padding ?? const EdgeInsets.symmetric(
        horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        color: baseColor,
        borderRadius: widget.borderRadius ?? BorderRadius.circular(16),
        boxShadow: _isPressed ? [] : [
          BoxShadow(
            color: isDark
                ? Colors.black.withOpacity(0.3)
                : Colors.grey.shade300,
            offset: const Offset(4, 4),
            blurRadius: 8,
          ),
          BoxShadow(
            color: isDark
                ? Colors.white.withOpacity(0.1)
                : Colors.white,
            offset: const Offset(-4, -4),
            blurRadius: 8,
          ),
        ],
      ),
      child: _buildButtonContent(),
    );
  }

  Widget _buildButtonContent() {
    final textColor = widget.foregroundColor ?? 
        (widget.style == ModernButtonStyle.outlined || widget.style == ModernButtonStyle.text
            ? Theme.of(context).colorScheme.primary
            : Colors.white);

    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.isLoading)
          SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(textColor),
            ),
          )
        else if (widget.icon != null)
          Icon(
            widget.icon,
            color: textColor,
            size: 20,
          ),
        
        if ((widget.icon != null || widget.isLoading) && widget.text.isNotEmpty)
          const SizedBox(width: 8),
        
        if (widget.text.isNotEmpty)
          Text(
            widget.text,
            style: TextStyle(
              color: textColor,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
      ],
    );
  }
}

class FloatingActionButtonModern extends StatefulWidget {
  final VoidCallback? onPressed;
  final IconData icon;
  final String? tooltip;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double size;
  final bool enablePulse;
  final bool enableRotation;

  const FloatingActionButtonModern({
    super.key,
    this.onPressed,
    required this.icon,
    this.tooltip,
    this.backgroundColor,
    this.foregroundColor,
    this.size = 56,
    this.enablePulse = false,
    this.enableRotation = false,
  });

  @override
  State<FloatingActionButtonModern> createState() => _FloatingActionButtonModernState();
}

class _FloatingActionButtonModernState extends State<FloatingActionButtonModern>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _rotationController;
  late AnimationController _pressController;
  
  late Animation<double> _pulseAnimation;
  late Animation<double> _rotationAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    
    _rotationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    
    _pressController = AnimationController(
      duration: const Duration(milliseconds: 100),
      vsync: this,
    );
    
    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.2,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));
    
    _rotationAnimation = Tween<double>(
      begin: 0.0,
      end: 0.25,
    ).animate(CurvedAnimation(
      parent: _rotationController,
      curve: Curves.easeInOut,
    ));
    
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(
      parent: _pressController,
      curve: Curves.easeInOut,
    ));
    
    if (widget.enablePulse) {
      _pulseController.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _rotationController.dispose();
    _pressController.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    _pressController.forward();
    if (widget.enableRotation) {
      _rotationController.forward();
    }
    HapticFeedback.mediumImpact();
  }

  void _onTapUp(TapUpDetails details) {
    _pressController.reverse();
    if (widget.enableRotation) {
      _rotationController.reverse();
    }
  }

  void _onTapCancel() {
    _pressController.reverse();
    if (widget.enableRotation) {
      _rotationController.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([
        _pulseController,
        _rotationController,
        _pressController,
      ]),
      builder: (context, child) {
        return Transform.scale(
          scale: _pulseAnimation.value * _scaleAnimation.value,
          child: Transform.rotate(
            angle: _rotationAnimation.value * 2 * math.pi,
            child: GestureDetector(
              onTapDown: widget.onPressed != null ? _onTapDown : null,
              onTapUp: widget.onPressed != null ? _onTapUp : null,
              onTapCancel: widget.onPressed != null ? _onTapCancel : null,
              onTap: widget.onPressed,
              child: Container(
                width: widget.size,
                height: widget.size,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      widget.backgroundColor ?? Theme.of(context).colorScheme.primary,
                      (widget.backgroundColor ?? Theme.of(context).colorScheme.primary)
                          .withOpacity(0.8),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(widget.size / 2),
                  boxShadow: [
                    BoxShadow(
                      color: (widget.backgroundColor ?? Theme.of(context).colorScheme.primary)
                          .withOpacity(0.3),
                      blurRadius: 12,
                      spreadRadius: 2,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Icon(
                  widget.icon,
                  color: widget.foregroundColor ?? Colors.white,
                  size: widget.size * 0.4,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}



class ModernCard extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Color? backgroundColor;
  final double? elevation;
  final BorderRadius? borderRadius;
  final VoidCallback? onTap;
  final bool enableHover;
  final bool enableGlow;
  final Duration animationDuration;
  final List<Color>? gradientColors;
  final bool enableParallax;

  const ModernCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.backgroundColor,
    this.elevation,
    this.borderRadius,
    this.onTap,
    this.enableHover = true,
    this.enableGlow = false,
    this.animationDuration = const Duration(milliseconds: 200),
    this.gradientColors,
    this.enableParallax = false,
  });

  @override
  State<ModernCard> createState() => _ModernCardState();
}

class _ModernCardState extends State<ModernCard>
    with TickerProviderStateMixin {
  late AnimationController _hoverController;
  late AnimationController _tapController;
  late AnimationController _glowController;
  
  late Animation<double> _scaleAnimation;
  late Animation<double> _elevationAnimation;
  late Animation<double> _glowAnimation;
  
  bool _isHovered = false;
  Offset _localPosition = Offset.zero;

  @override
  void initState() {
    super.initState();
    
    _hoverController = AnimationController(
      duration: widget.animationDuration,
      vsync: this,
    );
    
    _tapController = AnimationController(
      duration: const Duration(milliseconds: 100),
      vsync: this,
    );
    
    _glowController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );
    
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.02,
    ).animate(CurvedAnimation(
      parent: _hoverController,
      curve: Curves.easeOutCubic,
    ));
    
    _elevationAnimation = Tween<double>(
      begin: widget.elevation ?? 4,
      end: (widget.elevation ?? 4) * 2,
    ).animate(CurvedAnimation(
      parent: _hoverController,
      curve: Curves.easeOutCubic,
    ));
    
    _glowAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _glowController,
      curve: Curves.easeInOut,
    ));
    
    if (widget.enableGlow) {
      _glowController.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _hoverController.dispose();
    _tapController.dispose();
    _glowController.dispose();
    super.dispose();
  }

  void _onEnter(PointerEvent details) {
    if (widget.enableHover) {
      setState(() => _isHovered = true);
      _hoverController.forward();
    }
  }

  void _onExit(PointerEvent details) {
    if (widget.enableHover) {
      setState(() => _isHovered = false);
      _hoverController.reverse();
    }
  }

  void _onHover(PointerEvent details) {
    if (widget.enableParallax) {
      setState(() {
        _localPosition = details.localPosition;
      });
    }
  }

  void _onTapDown(TapDownDetails details) {
    _tapController.forward();
  }

  void _onTapUp(TapUpDetails details) {
    _tapController.reverse();
  }

  void _onTapCancel() {
    _tapController.reverse();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([
        _hoverController,
        _tapController,
        _glowController,
      ]),
      builder: (context, child) {
        return Container(
          margin: widget.margin,
          child: MouseRegion(
            onEnter: _onEnter,
            onExit: _onExit,
            onHover: _onHover,
            child: GestureDetector(
              onTapDown: _onTapDown,
              onTapUp: _onTapUp,
              onTapCancel: _onTapCancel,
              onTap: widget.onTap,
              child: Transform.scale(
                scale: _scaleAnimation.value * (1.0 - (_tapController.value * 0.02)),
                child: _buildCardContent(),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCardContent() {
    Widget cardChild = Container(
      padding: widget.padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: widget.backgroundColor,
        gradient: widget.gradientColors != null
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: widget.gradientColors!,
              )
            : null,
        borderRadius: widget.borderRadius ?? BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: _elevationAnimation.value * 2,
            spreadRadius: _elevationAnimation.value * 0.5,
            offset: Offset(0, _elevationAnimation.value),
          ),
          if (widget.enableGlow)
            BoxShadow(
              color: Theme.of(context).colorScheme.primary.withOpacity(
                _glowAnimation.value * 0.3,
              ),
              blurRadius: 20,
              spreadRadius: 2,
            ),
        ],
      ),
      child: widget.child,
    );

    if (widget.enableParallax && _isHovered) {
      final size = MediaQuery.of(context).size;
      final offsetX = (_localPosition.dx - size.width / 2) / size.width * 10;
      final offsetY = (_localPosition.dy - size.height / 2) / size.height * 10;
      
      cardChild = Transform.translate(
        offset: Offset(offsetX, offsetY),
        child: cardChild,
      );
    }

    return cardChild;
  }
}

class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double blur;
  final double opacity;
  final BorderRadius? borderRadius;
  final VoidCallback? onTap;

  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.blur = 10,
    this.opacity = 0.1,
    this.borderRadius,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      child: ClipRRect(
        borderRadius: borderRadius ?? BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: GestureDetector(
            onTap: onTap,
            child: Container(
              padding: padding ?? const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface.withOpacity(opacity),
                borderRadius: borderRadius ?? BorderRadius.circular(16),
                border: Border.all(
                  color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
                  width: 1,
                ),
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

class NeumorphicCard extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double depth;
  final BorderRadius? borderRadius;
  final VoidCallback? onTap;
  final bool isPressed;

  const NeumorphicCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.depth = 8,
    this.borderRadius,
    this.onTap,
    this.isPressed = false,
  });

  @override
  State<NeumorphicCard> createState() => _NeumorphicCardState();
}

class _NeumorphicCardState extends State<NeumorphicCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _animation = Tween<double>(begin: 1.0, end: 0.5).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    setState(() => _isPressed = true);
    _controller.forward();
  }

  void _onTapUp(TapUpDetails details) {
    setState(() => _isPressed = false);
    _controller.reverse();
    widget.onTap?.call();
  }

  void _onTapCancel() {
    setState(() => _isPressed = false);
    _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseColor = Theme.of(context).colorScheme.surface;
    
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          margin: widget.margin,
          child: GestureDetector(
            onTapDown: _onTapDown,
            onTapUp: _onTapUp,
            onTapCancel: _onTapCancel,
            child: Container(
              padding: widget.padding ?? const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: baseColor,
                borderRadius: widget.borderRadius ?? BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: isDark
                        ? Colors.black.withOpacity(0.3 * _animation.value)
                        : Colors.grey.shade300.withOpacity(_animation.value),
                    offset: Offset(
                      widget.depth * _animation.value,
                      widget.depth * _animation.value,
                    ),
                    blurRadius: widget.depth * 2 * _animation.value,
                  ),
                  BoxShadow(
                    color: isDark
                        ? Colors.white.withOpacity(0.1 * _animation.value)
                        : Colors.white.withOpacity(_animation.value),
                    offset: Offset(
                      -widget.depth * _animation.value,
                      -widget.depth * _animation.value,
                    ),
                    blurRadius: widget.depth * 2 * _animation.value,
                  ),
                ],
              ),
              child: widget.child,
            ),
          ),
        );
      },
    );
  }
}



class ModernBottomNavBar extends StatefulWidget {
  final int currentIndex;
  final Function(int) onTap;
  final List<ModernNavItem> items;
  final Color? backgroundColor;
  final Color? selectedColor;
  final Color? unselectedColor;
  final double height;
  final bool enableFloating;
  final bool enableGlow;

  const ModernBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
    this.backgroundColor,
    this.selectedColor,
    this.unselectedColor,
    this.height = 80,
    this.enableFloating = true,
    this.enableGlow = false,
  });

  @override
  State<ModernBottomNavBar> createState() => _ModernBottomNavBarState();
}

class ModernNavItem {
  final IconData icon;
  final IconData? selectedIcon;
  final String label;
  final Color? color;

  const ModernNavItem({
    required this.icon,
    this.selectedIcon,
    required this.label,
    this.color,
  });
}

class _ModernBottomNavBarState extends State<ModernBottomNavBar>
    with TickerProviderStateMixin {
  late AnimationController _slideController;
  late AnimationController _glowController;
  late List<AnimationController> _itemControllers;
  
  late Animation<Offset> _slideAnimation;
  late Animation<double> _glowAnimation;
  late List<Animation<double>> _itemAnimations;

  @override
  void initState() {
    super.initState();
    
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    
    _glowController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );
    
    _itemControllers = List.generate(
      widget.items.length,
      (index) => AnimationController(
        duration: const Duration(milliseconds: 200),
        vsync: this,
      ),
    );
    
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutCubic,
    ));
    
    _glowAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _glowController,
      curve: Curves.easeInOut,
    ));
    
    _itemAnimations = _itemControllers.map((controller) =>
      Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(
        parent: controller,
        curve: Curves.elasticOut,
      ))
    ).toList();
    
    // تأخير ظهور العناصر
    Future.delayed(const Duration(milliseconds: 100), () {
      _slideController.forward();
      for (int i = 0; i < _itemControllers.length; i++) {
        Future.delayed(Duration(milliseconds: i * 100), () {
          _itemControllers[i].forward();
        });
      }
    });
    
    if (widget.enableGlow) {
      _glowController.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _slideController.dispose();
    _glowController.dispose();
    for (final controller in _itemControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([
        _slideController,
        _glowController,
        ..._itemControllers,
      ]),
      builder: (context, child) {
        return SlideTransition(
          position: _slideAnimation,
          child: Container(
            margin: widget.enableFloating 
                ? const EdgeInsets.all(16)
                : EdgeInsets.zero,
            decoration: BoxDecoration(
              color: widget.backgroundColor ?? Theme.of(context).colorScheme.surface,
              borderRadius: widget.enableFloating 
                  ? BorderRadius.circular(25)
                  : const BorderRadius.vertical(top: Radius.circular(25)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 20,
                  spreadRadius: 0,
                  offset: const Offset(0, -5),
                ),
                if (widget.enableGlow)
                  BoxShadow(
                    color: (widget.selectedColor ?? Theme.of(context).colorScheme.primary)
                        .withOpacity(_glowAnimation.value * 0.3),
                    blurRadius: 30,
                    spreadRadius: 5,
                  ),
              ],
            ),
            child: ClipRRect(
              borderRadius: widget.enableFloating 
                  ? BorderRadius.circular(25)
                  : const BorderRadius.vertical(top: Radius.circular(25)),
              child: Container(
                height: widget.height,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: List.generate(
                    widget.items.length,
                    (index) => _buildNavItem(index),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildNavItem(int index) {
    final item = widget.items[index];
    final isSelected = index == widget.currentIndex;
    final selectedColor = widget.selectedColor ?? Theme.of(context).colorScheme.primary;
    final unselectedColor = widget.unselectedColor ?? Theme.of(context).colorScheme.onSurfaceVariant;

    return Expanded(
      child: ScaleTransition(
        scale: _itemAnimations[index],
        child: GestureDetector(
          onTap: () {
            HapticFeedback.selectionClick();
            widget.onTap(index);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isSelected 
                        ? selectedColor.withOpacity(0.15)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    isSelected 
                        ? (item.selectedIcon ?? item.icon)
                        : item.icon,
                    color: isSelected ? selectedColor : unselectedColor,
                    size: 24,
                  ),
                ),
                const SizedBox(height: 4),
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 200),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: isSelected ? selectedColor : unselectedColor,
                  ),
                  child: Text(item.label),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ModernAppBar extends StatefulWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;
  final Widget? leading;
  final bool centerTitle;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double elevation;
  final bool enableGradient;
  final List<Color>? gradientColors;
  final bool enableGlass;

  const ModernAppBar({
    super.key,
    required this.title,
    this.actions,
    this.leading,
    this.centerTitle = true,
    this.backgroundColor,
    this.foregroundColor,
    this.elevation = 0,
    this.enableGradient = false,
    this.gradientColors,
    this.enableGlass = false,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  State<ModernAppBar> createState() => _ModernAppBarState();
}

class _ModernAppBarState extends State<ModernAppBar>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    
    _controller = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.8, curve: Curves.easeOut),
    ));
    
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, -0.5),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.2, 1.0, curve: Curves.easeOutCubic),
    ));
    
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return FadeTransition(
          opacity: _fadeAnimation,
          child: SlideTransition(
            position: _slideAnimation,
            child: Container(
              decoration: BoxDecoration(
                gradient: widget.enableGradient
                    ? LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: widget.gradientColors ?? [
                          Theme.of(context).colorScheme.primary,
                          Theme.of(context).colorScheme.secondary,
                        ],
                      )
                    : null,
                color: !widget.enableGradient 
                    ? (widget.backgroundColor ?? Theme.of(context).colorScheme.surface)
                    : null,
                boxShadow: widget.elevation > 0 ? [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: widget.elevation * 2,
                    offset: Offset(0, widget.elevation),
                  ),
                ] : null,
              ),
              child: widget.enableGlass
                  ? _buildGlassAppBar()
                  : _buildRegularAppBar(),
            ),
          ),
        );
      },
    );
  }

  Widget _buildGlassAppBar() {
    return ClipRRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface.withOpacity(0.8),
            border: Border(
              bottom: BorderSide(
                color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
                width: 1,
              ),
            ),
          ),
          child: _buildAppBarContent(),
        ),
      ),
    );
  }

  Widget _buildRegularAppBar() {
    return _buildAppBarContent();
  }

  Widget _buildAppBarContent() {
    return SafeArea(
      child: Container(
        height: kToolbarHeight,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            if (widget.leading != null)
              widget.leading!
            else if (Navigator.of(context).canPop())
              IconButton(
                icon: const Icon(Icons.arrow_back_ios_rounded),
                onPressed: () => Navigator.of(context).pop(),
                style: IconButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                  foregroundColor: Theme.of(context).colorScheme.primary,
                ),
              ),
            
            if (widget.centerTitle) const Spacer(),
            
            Expanded(
              flex: widget.centerTitle ? 0 : 1,
              child: Text(
                widget.title,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: widget.foregroundColor ?? 
                      (widget.enableGradient 
                          ? Colors.white 
                          : Theme.of(context).colorScheme.onSurface),
                ),
                textAlign: widget.centerTitle ? TextAlign.center : TextAlign.start,
              ),
            ),
            
            if (widget.centerTitle) const Spacer(),
            
            if (widget.actions != null)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: widget.actions!,
              ),
          ],
        ),
      ),
    );
  }
}

class ModernDrawer extends StatefulWidget {
  final Widget header;
  final List<ModernDrawerItem> items;
  final Color? backgroundColor;
  final double width;

  const ModernDrawer({
    super.key,
    required this.header,
    required this.items,
    this.backgroundColor,
    this.width = 300,
  });

  @override
  State<ModernDrawer> createState() => _ModernDrawerState();
}

class ModernDrawerItem {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final bool isSelected;
  final Color? color;

  const ModernDrawerItem({
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
    this.isSelected = false,
    this.color,
  });
}

class _ModernDrawerState extends State<ModernDrawer>
    with TickerProviderStateMixin {
  late AnimationController _slideController;
  late List<AnimationController> _itemControllers;
  
  late Animation<Offset> _slideAnimation;
  late List<Animation<double>> _itemAnimations;

  @override
  void initState() {
    super.initState();
    
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    
    _itemControllers = List.generate(
      widget.items.length,
      (index) => AnimationController(
        duration: const Duration(milliseconds: 200),
        vsync: this,
      ),
    );
    
    _slideAnimation = Tween<Offset>(
      begin: const Offset(-1, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutCubic,
    ));
    
    _itemAnimations = _itemControllers.map((controller) =>
      Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(
        parent: controller,
        curve: Curves.easeOutBack,
      ))
    ).toList();
    
    _slideController.forward();
    
    // تأخير ظهور العناصر
    for (int i = 0; i < _itemControllers.length; i++) {
      Future.delayed(Duration(milliseconds: 200 + (i * 50)), () {
        if (mounted) _itemControllers[i].forward();
      });
    }
  }

  @override
  void dispose() {
    _slideController.dispose();
    for (final controller in _itemControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([
        _slideController,
        ..._itemControllers,
      ]),
      builder: (context, child) {
        return SlideTransition(
          position: _slideAnimation,
          child: Container(
            width: widget.width,
            decoration: BoxDecoration(
              color: widget.backgroundColor ?? Theme.of(context).colorScheme.surface,
              borderRadius: const BorderRadius.horizontal(right: Radius.circular(25)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 20,
                  spreadRadius: 0,
                  offset: const Offset(5, 0),
                ),
              ],
            ),
            child: Column(
              children: [
                widget.header,
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: widget.items.length,
                    itemBuilder: (context, index) => _buildDrawerItem(index),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDrawerItem(int index) {
    final item = widget.items[index];
    
    return ScaleTransition(
      scale: _itemAnimations[index],
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        decoration: BoxDecoration(
          color: item.isSelected 
              ? Theme.of(context).colorScheme.primaryContainer
              : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: ListTile(
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: item.isSelected
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              item.icon,
              color: item.isSelected
                  ? Colors.white
                  : Theme.of(context).colorScheme.primary,
              size: 20,
            ),
          ),
          title: Text(
            item.title,
            style: TextStyle(
              fontWeight: item.isSelected ? FontWeight.w600 : FontWeight.w500,
              color: item.isSelected 
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).colorScheme.onSurface,
            ),
          ),
          subtitle: item.subtitle != null
              ? Text(
                  item.subtitle!,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: 12,
                  ),
                )
              : null,
          onTap: () {
            HapticFeedback.lightImpact();
            item.onTap?.call();
          },
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }
}





class AnimatedGradientBackground extends StatefulWidget {
  final List<Color> colors;
  final Duration duration;
  final Widget? child;

  const AnimatedGradientBackground({
    super.key,
    required this.colors,
    this.duration = const Duration(seconds: 4),
    this.child,
  });

  @override
  State<AnimatedGradientBackground> createState() => _AnimatedGradientBackgroundState();
}

class _AnimatedGradientBackgroundState extends State<AnimatedGradientBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: widget.duration, vsync: this);
    _animation = Tween<double>(begin: 0, end: 1)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
    _controller.repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: widget.colors,
              transform: GradientRotation(_animation.value * 2 * math.pi),
            ),
          ),
          child: widget.child,
        );
      },
    );
  }
}

class ParallaxBackground extends StatefulWidget {
  final Widget child;
  final String? backgroundImage;
  final Color? backgroundColor;
  final double parallaxFactor;

  const ParallaxBackground({
    super.key,
    required this.child,
    this.backgroundImage,
    this.backgroundColor,
    this.parallaxFactor = 0.5,
  });

  @override
  State<ParallaxBackground> createState() => _ParallaxBackgroundState();
}

class _ParallaxBackgroundState extends State<ParallaxBackground> {
  final ScrollController _scrollController = ScrollController();
  double _scrollOffset = 0;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      setState(() {
        _scrollOffset = _scrollController.offset;
      });
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Background layer with parallax effect
        Positioned.fill(
          child: Transform.translate(
            offset: Offset(0, _scrollOffset * widget.parallaxFactor),
            child: Container(
              decoration: BoxDecoration(
                color: widget.backgroundColor,
                image: widget.backgroundImage != null
                    ? DecorationImage(
                        image: AssetImage(widget.backgroundImage!),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
            ),
          ),
        ),
        // Content layer
        SingleChildScrollView(
          controller: _scrollController,
          child: widget.child,
        ),
      ],
    );
  }
}

class GlassmorphismContainer extends StatelessWidget {
  final Widget child;
  final double blur;
  final double opacity;
  final Color? color;
  final BorderRadius? borderRadius;
  final Border? border;

  const GlassmorphismContainer({
    super.key,
    required this.child,
    this.blur = 10,
    this.opacity = 0.1,
    this.color,
    this.borderRadius,
    this.border,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius ?? BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          decoration: BoxDecoration(
            color: (color ?? Colors.white).withOpacity(opacity),
            borderRadius: borderRadius ?? BorderRadius.circular(16),
            border: border ?? Border.all(
              color: Colors.white.withOpacity(0.2),
              width: 1,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

class MorphingShape extends StatefulWidget {
  final Duration duration;
  final List<BorderRadius> shapes;
  final Color color;
  final double width;
  final double height;

  const MorphingShape({
    super.key,
    this.duration = const Duration(seconds: 3),
    required this.shapes,
    required this.color,
    this.width = 100,
    this.height = 100,
  });

  @override
  State<MorphingShape> createState() => _MorphingShapeState();
}

class _MorphingShapeState extends State<MorphingShape>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  int _currentShapeIndex = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: widget.duration, vsync: this);
    _animation = Tween<double>(begin: 0, end: 1)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
    
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        setState(() {
          _currentShapeIndex = (_currentShapeIndex + 1) % widget.shapes.length;
        });
        _controller.reset();
        _controller.forward();
      }
    });
    
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        final currentShape = widget.shapes[_currentShapeIndex];
        final nextShape = widget.shapes[(_currentShapeIndex + 1) % widget.shapes.length];
        
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            color: widget.color,
            borderRadius: BorderRadius.lerp(currentShape, nextShape, _animation.value),
          ),
        );
      },
    );
  }
}

class FloatingActionBubble extends StatefulWidget {
  final List<FloatingBubbleItem> items;
  final Widget mainButton;
  final Color? backgroundColor;
  final double spacing;

  const FloatingActionBubble({
    super.key,
    required this.items,
    required this.mainButton,
    this.backgroundColor,
    this.spacing = 60,
  });

  @override
  State<FloatingActionBubble> createState() => _FloatingActionBubbleState();
}

class FloatingBubbleItem {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final Color? color;

  const FloatingBubbleItem({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.color,
  });
}

class _FloatingActionBubbleState extends State<FloatingActionBubble>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late List<Animation<Offset>> _offsetAnimations;
  late Animation<double> _scaleAnimation;
  bool _isOpen = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    
    _scaleAnimation = Tween<double>(begin: 0, end: 1)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.elasticOut));
    
    _offsetAnimations = List.generate(widget.items.length, (index) {
      final angle = (index * 2 * math.pi) / widget.items.length - math.pi / 2;
      return Tween<Offset>(
        begin: Offset.zero,
        end: Offset(
          math.cos(angle) * widget.spacing,
          math.sin(angle) * widget.spacing,
        ),
      ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() {
      _isOpen = !_isOpen;
      _isOpen ? _controller.forward() : _controller.reverse();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Background overlay
        if (_isOpen)
          GestureDetector(
            onTap: _toggle,
            child: Container(
              width: double.infinity,
              height: double.infinity,
              color: Colors.black.withOpacity(0.3),
            ),
          ),
        
        // Floating action items
        ...List.generate(widget.items.length, (index) {
          return AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return Transform.translate(
                offset: _offsetAnimations[index].value,
                child: Transform.scale(
                  scale: _scaleAnimation.value,
                  child: FloatingActionButton(
                    mini: true,
                    heroTag: 'fab_$index',
                    backgroundColor: widget.items[index].color ?? 
                        Theme.of(context).colorScheme.secondary,
                    onPressed: () {
                      widget.items[index].onPressed();
                      _toggle();
                    },
                    child: Icon(widget.items[index].icon),
                  ),
                ),
              );
            },
          );
        }),
        
        // Main button
        GestureDetector(
          onTap: _toggle,
          child: AnimatedRotation(
            turns: _isOpen ? 0.125 : 0,
            duration: const Duration(milliseconds: 300),
            child: widget.mainButton,
          ),
        ),
      ],
    );
  }
}

class LiquidSwipe extends StatefulWidget {
  final List<Widget> pages;
  final Color waveColor;
  final Function(int)? onPageChanged;

  const LiquidSwipe({
    super.key,
    required this.pages,
    this.waveColor = Colors.blue,
    this.onPageChanged,
  });

  @override
  State<LiquidSwipe> createState() => _LiquidSwipeState();
}

class _LiquidSwipeState extends State<LiquidSwipe>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  int _currentPage = 0;
  double _dragOffset = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _animation = Tween<double>(begin: 0, end: 1)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onPanUpdate(DragUpdateDetails details) {
    setState(() {
      _dragOffset += details.delta.dx;
      _dragOffset = _dragOffset.clamp(-200.0, 200.0);
    });
  }

  void _onPanEnd(DragEndDetails details) {
    if (_dragOffset.abs() > 100) {
      if (_dragOffset > 0 && _currentPage > 0) {
        _previousPage();
      } else if (_dragOffset < 0 && _currentPage < widget.pages.length - 1) {
        _nextPage();
      }
    }
    setState(() {
      _dragOffset = 0;
    });
  }

  void _nextPage() {
    if (_currentPage < widget.pages.length - 1) {
      setState(() {
        _currentPage++;
      });
      widget.onPageChanged?.call(_currentPage);
      _controller.forward().then((_) => _controller.reset());
    }
  }

  void _previousPage() {
    if (_currentPage > 0) {
      setState(() {
        _currentPage--;
      });
      widget.onPageChanged?.call(_currentPage);
      _controller.forward().then((_) => _controller.reset());
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanUpdate: _onPanUpdate,
      onPanEnd: _onPanEnd,
      child: Stack(
        children: [
          // Current page
          widget.pages[_currentPage],
          
          // Liquid wave effect
          AnimatedBuilder(
            animation: _animation,
            builder: (context, child) {
              return CustomPaint(
                painter: LiquidWavePainter(
                  _animation.value,
                  _dragOffset,
                  widget.waveColor,
                ),
                size: Size.infinite,
              );
            },
          ),
        ],
      ),
    );
  }
}

class LiquidWavePainter extends CustomPainter {
  final double animationValue;
  final double dragOffset;
  final Color color;

  LiquidWavePainter(this.animationValue, this.dragOffset, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    if (dragOffset == 0) return;

    final paint = Paint()
      ..color = color.withOpacity(0.8)
      ..style = PaintingStyle.fill;

    final path = Path();
    final waveHeight = size.height * 0.1;
    final waveWidth = dragOffset.abs() * 2;

    if (dragOffset > 0) {
      // Wave from left
      path.moveTo(0, 0);
      path.lineTo(waveWidth, 0);
      
      for (double y = 0; y <= size.height; y += 10) {
        final x = waveWidth * math.sin((y / size.height) * 2 * math.pi) * 0.3;
        path.lineTo(waveWidth + x, y);
      }
      
      path.lineTo(0, size.height);
      path.close();
    } else {
      // Wave from right
      path.moveTo(size.width, 0);
      path.lineTo(size.width - waveWidth, 0);
      
      for (double y = 0; y <= size.height; y += 10) {
        final x = waveWidth * math.sin((y / size.height) * 2 * math.pi) * 0.3;
        path.lineTo(size.width - waveWidth - x, y);
      }
      
      path.lineTo(size.width, size.height);
      path.close();
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class NeonGlow extends StatefulWidget {
  final Widget child;
  final Color glowColor;
  final double glowRadius;
  final Duration duration;

  const NeonGlow({
    super.key,
    required this.child,
    required this.glowColor,
    this.glowRadius = 20,
    this.duration = const Duration(milliseconds: 2000),
  });

  @override
  State<NeonGlow> createState() => _NeonGlowState();
}

class _NeonGlowState extends State<NeonGlow>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: widget.duration, vsync: this);
    _animation = Tween<double>(begin: 0.5, end: 1.0)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
    _controller.repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            boxShadow: [
              BoxShadow(
                color: widget.glowColor.withOpacity(_animation.value * 0.8),
                blurRadius: widget.glowRadius * _animation.value,
                spreadRadius: widget.glowRadius * 0.3 * _animation.value,
              ),
              BoxShadow(
                color: widget.glowColor.withOpacity(_animation.value * 0.4),
                blurRadius: widget.glowRadius * 2 * _animation.value,
                spreadRadius: widget.glowRadius * 0.6 * _animation.value,
              ),
            ],
          ),
          child: widget.child,
        );
      },
    );
  }
}










