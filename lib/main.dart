import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lottie/lottie.dart';
import 'package:confetti/confetti.dart';
import 'package:shimmer/shimmer.dart';
import 'dart:ui' as ui;
import 'dart:html' as html;
import 'dart:async';
import 'dart:js' as js;
import 'dart:math';
import 'package:flutter/services.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // إضافة تأخير لمحاكاة عملية التهيئة
  await Future.delayed(const Duration(milliseconds: 800));
  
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

class _AcademicProAppState extends State<AcademicProApp> 
    with TickerProviderStateMixin, WidgetsBindingObserver {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  late bool _hasInternet;
  bool _isDarkMode = false;
  bool _showSplash = true;
  late AnimationController _themeAnimationController;
  late AnimationController _splashAnimationController;
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _hasInternet = widget.hasInternet;
    _loadThemePreference();
    
    _themeAnimationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _splashAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    );
    
    _confettiController = ConfettiController(duration: const Duration(seconds: 2));
    
    Connectivity().onConnectivityChanged.listen((result) {
      setState(() => _hasInternet = result != ConnectivityResult.none);
    });

    // تشغيل انيميشن الشاشة الافتتاحية
    _splashAnimationController.forward().then((_) {
      setState(() => _showSplash = false);
      _confettiController.play();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // إعادة تشغيل الكونفيتي عند العودة للتطبيق
      _confettiController.play();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _themeAnimationController.dispose();
    _splashAnimationController.dispose();
    _confettiController.dispose();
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
          initialRoute: widget.initialRoute,
          onGenerateRoute: _generateRoute,
          debugShowCheckedModeBanner: false,
          builder: (context, child) {
            return Stack(
              children: [
                _hasInternet 
                    ? child! 
                    : _buildNoInternetOverlay(context, child!),
                
                // شاشة البداية مع تأثيرات ثلاثية الأبعاد
                if (_showSplash) 
                  SplashScreen(
                    animationController: _splashAnimationController,
                    confettiController: _confettiController,
                  ),
              ],
            );
          },
        );
      },
    );
  }

  Route<dynamic>? _generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/home':
        return _buildPageRoute(const MainProScreen(), settings);
      case '/profile':
        return _buildPageRoute(const ProfileProScreen(), settings);
      case '/courses':
        return _buildPageRoute(const CoursesProScreen(), settings);
      case '/portfolio':
        return _buildPageRoute(const PortfolioProScreen(), settings);
      case '/products':
        return _buildPageRoute(WebViewProScreen(
          initialUrl: 'http://localhost:8000/Academic/products',
          title: 'المنتجات',
          route: '/products',
          key: const ValueKey('products-screen'),
        ), settings);
      case '/services':
        return _buildPageRoute(WebViewProScreen(
          initialUrl: 'http://localhost:8000/Academic/services',
          title: 'الخدمات',
          route: '/services',
          key: const ValueKey('services-screen'),
        ), settings);
      case '/privacy':
        return _buildPageRoute(WebViewProScreen(
          initialUrl: 'http://localhost:8000/Academic/privacy',
          title: 'سياسة الخصوصية',
          route: '/privacy',
          key: const ValueKey('privacy-screen'),
        ), settings);
      case '/about':
        return _buildPageRoute(WebViewProScreen(
          initialUrl: 'http://localhost:8000/Academic/about',
          title: 'عن التطبيق',
          route: '/about',
          key: const ValueKey('about-screen'),
        ), settings);
      case '/settings':
        return _buildPageRoute(SettingsScreen(
          isDarkMode: _isDarkMode,
          onThemeChanged: _toggleTheme,
        ), settings);
      default:
        return _buildPageRoute(const MainProScreen(), settings);
    }
  }

  PageRouteBuilder _buildPageRoute(Widget page, RouteSettings settings) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        // تحسين الرسوم المتحركة للانتقال بين الصفحات
        const begin = Offset(0.0, 0.05);
        const end = Offset.zero;
        const curve = Curves.easeOutCubic;
        
        var slideAnimation = Tween(begin: begin, end: end)
            .chain(CurveTween(curve: curve))
            .animate(animation);
        
        var fadeAnimation = Tween(begin: 0.0, end: 1.0)
            .chain(CurveTween(curve: curve))
            .animate(animation);
        
        var scaleAnimation = Tween(begin: 0.95, end: 1.0)
            .chain(CurveTween(curve: curve))
            .animate(animation);
        
        return SlideTransition(
          position: slideAnimation,
          child: FadeTransition(
            opacity: fadeAnimation,
            child: ScaleTransition(
              scale: scaleAnimation,
              child: child,
            ),
          ),
        );
      },
      transitionDuration: const Duration(milliseconds: 400),
      reverseTransitionDuration: const Duration(milliseconds: 300),
      settings: settings,
    );
  }

  Widget _buildNoInternetOverlay(BuildContext context, Widget child) {
    return Stack(
      children: [
        child,
        Positioned.fill(
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: 8, sigmaY: 8),
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.3),
                    Colors.black.withOpacity(0.6),
                  ],
                ),
              ),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.all(32),
                  margin: const EdgeInsets.symmetric(horizontal: 24),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 30,
                        spreadRadius: 5,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.errorContainer,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.wifi_off_rounded,
                          size: 48,
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'اتصال الإنترنت غير متاح',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'يحتاج التطبيق إلى اتصال بالإنترنت للعمل بشكل صحيح',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 32),
                      FilledButton.icon(
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text('إعادة المحاولة'),
                        style: FilledButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 32, vertical: 16),
                          elevation: 2,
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
        scrolledUnderElevation: 1,
        backgroundColor: surfaceColor,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: const TextStyle(
          color: Color(0xFF1F2937),
          fontSize: 20,
          fontWeight: FontWeight.w700,
          fontFamily: 'Tajawal',
        ),
        iconTheme: const IconThemeData(color: primaryColor, size: 24),
        actionsIconTheme: const IconThemeData(color: primaryColor, size: 24),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        elevation: 8,
        height: 80,
        backgroundColor: surfaceColor,
        surfaceTintColor: Colors.transparent,
        indicatorColor: primaryColor.withOpacity(0.15),
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        labelTextStyle: MaterialStateProperty.resolveWith<TextStyle>(
          (Set<MaterialState> states) {
            if (states.contains(MaterialState.selected)) {
              return const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 12,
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
              return const IconThemeData(color: primaryColor, size: 24);
            }
            return const IconThemeData(color: Color(0xFF64748B), size: 22);
          },
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 8,
        focusElevation: 12,
        hoverElevation: 12,
        highlightElevation: 16,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      cardTheme: CardTheme(
        elevation: 2,
        shadowColor: Colors.black.withOpacity(0.1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        color: surfaceColor,
        surfaceTintColor: Colors.transparent,
        margin: const EdgeInsets.all(8),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: primaryColor, width: 2),
        ),
        filled: true,
        fillColor: surfaceColor,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        hintStyle: const TextStyle(color: Color(0xFF64748B)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        elevation: 8,
        backgroundColor: surfaceColor,
        contentTextStyle: const TextStyle(color: Color(0xFF1F2937), fontSize: 14),
        actionTextColor: primaryColor,
      ),
      dividerTheme: const DividerThemeData(
        color: Color(0xFFE2E8F0),
        thickness: 1,
        space: 1,
      ),
      listTileTheme: ListTileThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.w700, color: Color(0xFF1F2937)),
        displayMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.w600, color: Color(0xFF1F2937)),
        displaySmall: TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: Color(0xFF1F2937)),
        headlineLarge: TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: Color(0xFF1F2937)),
        headlineMedium: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Color(0xFF1F2937)),
        headlineSmall: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Color(0xFF1F2937)),
        titleLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF1F2937)),
        titleMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Color(0xFF1F2937)),
        titleSmall: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Color(0xFF1F2937)),
        bodyLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w400, color: Color(0xFF374151)),
        bodyMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: Color(0xFF374151)),
        bodySmall: TextStyle(fontSize: 12, fontWeight: FontWeight.w400, color: Color(0xFF374151)),
        labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Color(0xFF1F2937)),
        labelMedium: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Color(0xFF1F2937)),
        labelSmall: TextStyle(fontSize: 10, fontWeight: FontWeight.w500, color: Color(0xFF1F2937)),
      ),
    );
  }

  ThemeData _buildDarkTheme() {
    const primaryColor = Color(0xFF6366F1); // Indigo modern
    const secondaryColor = Color(0xFFF59E0B); // Amber modern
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
      scaffoldBackgroundColor: backgroundColor,
      fontFamily: 'Tajawal',
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: true,
        backgroundColor: surfaceColor,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: const TextStyle(
          color: Color(0xFFF1F5F9),
          fontSize: 20,
          fontWeight: FontWeight.w700,
          fontFamily: 'Tajawal',
        ),
        iconTheme: const IconThemeData(color: primaryColor, size: 24),
        actionsIconTheme: const IconThemeData(color: primaryColor, size: 24),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        elevation: 8,
        height: 80,
        backgroundColor: surfaceColor,
        surfaceTintColor: Colors.transparent,
        indicatorColor: primaryColor.withOpacity(0.25),
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        labelTextStyle: MaterialStateProperty.resolveWith<TextStyle>(
          (Set<MaterialState> states) {
            if (states.contains(MaterialState.selected)) {
              return const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 12,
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
              return const IconThemeData(color: primaryColor, size: 24);
            }
            return const IconThemeData(color: Color(0xFF94A3B8), size: 22);
          },
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primaryColor,
        foregroundColor: const Color(0xFF0F172A),
        elevation: 8,
        focusElevation: 12,
        hoverElevation: 12,
        highlightElevation: 16,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      cardTheme: CardTheme(
        elevation: 4,
        shadowColor: Colors.black.withOpacity(0.3),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        color: surfaceColor,
        surfaceTintColor: Colors.transparent,
        margin: const EdgeInsets.all(8),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFF475569)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFF475569)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: primaryColor, width: 2),
        ),
        filled: true,
        fillColor: const Color(0xFF334155),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        hintStyle: const TextStyle(color: Color(0xFF64748B)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        elevation: 8,
        backgroundColor: const Color(0xFF334155),
        contentTextStyle: const TextStyle(color: Color(0xFFF1F5F9), fontSize: 14),
        actionTextColor: primaryColor,
      ),
      dividerTheme: const DividerThemeData(
        color: Color(0xFF475569),
        thickness: 1,
        space: 1,
      ),
      listTileTheme: ListTileThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.w700, color: Color(0xFFF1F5F9)),
        displayMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.w600, color: Color(0xFFF1F5F9)),
        displaySmall: TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: Color(0xFFF1F5F9)),
        headlineLarge: TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: Color(0xFFF1F5F9)),
        headlineMedium: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Color(0xFFF1F5F9)),
        headlineSmall: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Color(0xFFF1F5F9)),
        titleLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFFF1F5F9)),
        titleMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Color(0xFFF1F5F9)),
        titleSmall: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Color(0xFFF1F5F9)),
        bodyLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w400, color: Color(0xFFE2E8F0)),
        bodyMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: Color(0xFFE2E8F0)),
        bodySmall: TextStyle(fontSize: 12, fontWeight: FontWeight.w400, color: Color(0xFFE2E8F0)),
        labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Color(0xFFF1F5F9)),
        labelMedium: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Color(0xFFF1F5F9)),
        labelSmall: TextStyle(fontSize: 10, fontWeight: FontWeight.w500, color: Color(0xFFF1F5F9)),
      ),
    );
  }
}

// شاشة البداية الجديدة مع تأثيرات ثلاثية الأبعاد
class SplashScreen extends StatefulWidget {
  final AnimationController animationController;
  final ConfettiController confettiController;

  const SplashScreen({
    super.key,
    required this.animationController,
    required this.confettiController,
  });

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> 
    with SingleTickerProviderStateMixin {
  late Animation<double> _opacityAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<double> _rotateAnimation;
  late Animation<Offset> _slideAnimation;
  late AnimationController _particleController;

  @override
  void initState() {
    super.initState();
    
    _opacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: widget.animationController,
        curve: const Interval(0.0, 0.5, curve: Curves.easeInOut),
      ),
    );
    
    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(
        parent: widget.animationController,
        curve: const Interval(0.3, 0.8, curve: Curves.elasticOut),
      ),
    );
    
    _rotateAnimation = Tween<double>(begin: 0.0, end: 2 * pi).animate(
      CurvedAnimation(
        parent: widget.animationController,
        curve: const Interval(0.5, 1.0, curve: Curves.easeInOut),
      ),
    );
    
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 1.5),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: widget.animationController,
        curve: const Interval(0.6, 1.0, curve: Curves.easeOutBack),
      ),
    );

    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
  }

  @override
  void dispose() {
    _particleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.background,
      child: Stack(
        children: [
          // خلفية متحركة
          _buildAnimatedBackground(),
          
          // تأثيرات الجسيمات
          _buildParticles(),
          
          // الكونفيتي
          _buildConfetti(),
          
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // الشعار مع تأثيرات ثلاثية الأبعاد
                _buildLogo(),
                
                const SizedBox(height: 30),
                
                // النص مع تأثيرات
                _buildText(),
                
                const SizedBox(height: 20),
                
                // مؤشر التحميل
                _buildProgressIndicator(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnimatedBackground() {
    return AnimatedBuilder(
      animation: widget.animationController,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment.center,
              radius: 1.0 + (widget.animationController.value * 0.5),
              colors: [
                Theme.of(context).colorScheme.primary.withOpacity(0.1),
                Theme.of(context).colorScheme.background,
              ],
              stops: const [0.1, 0.9],
            ),
          ),
        );
      },
    );
  }

  Widget _buildParticles() {
    return AnimatedBuilder(
      animation: _particleController,
      builder: (context, child) {
        return CustomPaint(
          painter: ParticlePainter(_particleController.value),
          size: Size.infinite,
        );
      },
    );
  }

  Widget _buildConfetti() {
    return Align(
      alignment: Alignment.topCenter,
      child: ConfettiWidget(
        confettiController: widget.confettiController,
        blastDirectionality: BlastDirectionality.explosive,
        shouldLoop: false,
        colors: const [
          Colors.green,
          Colors.blue,
          Colors.pink,
          Colors.orange,
          Colors.purple
        ],
        createParticlePath: (size) {
          final path = Path();
          path.addOval(Rect.fromCircle(
            center: Offset.zero,
            radius: size.width / 2,
          ));
          return path;
        },
      ),
    );
  }

  Widget _buildLogo() {
    return AnimatedBuilder(
      animation: widget.animationController,
      builder: (context, child) {
        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..scale(_scaleAnimation.value)
            ..rotateZ(_rotateAnimation.value * 0.1),
          child: Container(
            width: 150,
            height: 150,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Theme.of(context).colorScheme.primary,
                  Theme.of(context).colorScheme.secondary,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.5),
                  blurRadius: 20,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // تأثير إشعاعي
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        Colors.white.withOpacity(0.3),
                        Colors.transparent,
                      ],
                      stops: const [0.1, 0.9],
                    ),
                  ),
                ),
                
                // أيقونة مركزية
                const Icon(
                  Icons.school_rounded,
                  size: 70,
                  color: Colors.white,
                ),
                
                // تأثير دائري متحرك
                AnimatedBuilder(
                  animation: _particleController,
                  builder: (context, child) {
                    return Container(
                      width: 180 + (_particleController.value * 30),
                      height: 180 + (_particleController.value * 30),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Theme.of(context)
                              .colorScheme
                              .primary
                              .withOpacity(0.3 - (_particleController.value * 0.2)),
                          width: 2,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildText() {
    return AnimatedBuilder(
      animation: widget.animationController,
      builder: (context, child) {
        return SlideTransition(
          position: _slideAnimation,
          child: FadeTransition(
            opacity: _opacityAnimation,
            child: Column(
              children: [
                Text(
                  'أكاديميك برو',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                    fontFamily: 'Tajawal',
                    shadows: [
                      Shadow(
                        blurRadius: 10,
                        color: Theme.of(context).colorScheme.primary.withOpacity(0.5),
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'بوابة المعرفة الذكية',
                  style: TextStyle(
                    fontSize: 18,
                    color: Theme.of(context).colorScheme.onBackground.withOpacity(0.8),
                    fontFamily: 'Tajawal',
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildProgressIndicator() {
    return AnimatedBuilder(
      animation: widget.animationController,
      builder: (context, child) {
        return SizedBox(
          width: 200,
          child: LinearProgressIndicator(
            value: widget.animationController.value,
            backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
            valueColor: AlwaysStoppedAnimation<Color>(
              Theme.of(context).colorScheme.primary,
            ),
            borderRadius: BorderRadius.circular(10),
            minHeight: 8,
          ),
        );
      },
    );
  }
}

// رسام الجسيمات للخلفية
class ParticlePainter extends CustomPainter {
  final double time;

  ParticlePainter(this.time);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.1)
      ..style = PaintingStyle.fill;

    final rng = Random(42); // بذرة ثابتة لتوليد متسق

    for (int i = 0; i < 50; i++) {
      final x = (rng.nextDouble() * size.width);
      final y = (rng.nextDouble() * size.height);
      final radius = 1 + rng.nextDouble() * 3;
      final offset = Offset(
        x + sin(time * 2 + i) * 10,
        y + cos(time * 1.5 + i) * 10,
      );
      canvas.drawCircle(offset, radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// الشاشة الرئيسية المحسنة
class MainProScreen extends StatefulWidget {
  const MainProScreen({super.key});

  @override
  State<MainProScreen> createState() => _MainProScreenState();
}

class _MainProScreenState extends State<MainProScreen> 
    with TickerProviderStateMixin, WidgetsBindingObserver {
  int _currentIndex = 0;
  late List<WebViewProScreen> _webViewScreens;
  late AnimationController _fabAnimationController;
  late AnimationController _pageAnimationController;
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
      duration: const Duration(milliseconds: 400),
    );
    
    _pageAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    
    // إصلاح مشكلة الاتصال
    _connectivitySubscription = Connectivity().onConnectivityChanged.listen((ConnectivityResult result) {
      if (result == ConnectivityResult.none) {
        _showConnectivitySnackBar(
          'تم فقدان الاتصال بالإنترنت',
          Icons.wifi_off_rounded,
          Theme.of(context).colorScheme.error,
        );
      } else {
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
    Future.delayed(const Duration(milliseconds: 800), () {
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
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.waving_hand_rounded,
                size: 20,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'مرحباً بك في أكاديميك برو!',
                style: TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
        duration: const Duration(seconds: 4),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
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
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        backgroundColor: Theme.of(context).colorScheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _fabAnimationController.dispose();
    _pageAnimationController.dispose();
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
        initialUrl: 'http://localhost:8000/Academic/',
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
    HapticFeedback.lightImpact();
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
        duration: const Duration(milliseconds: 300),
        child: Text(
          _webViewScreens[_currentIndex].title,
          key: ValueKey(_currentIndex),
        ),
      ),
      actions: [
        _buildNotificationButton(),
        _buildSearchButton(),
        _buildProfileAvatar(),
        const SizedBox(width: 8),
      ],
      flexibleSpace: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Theme.of(context).colorScheme.surface,
              Theme.of(context).colorScheme.surface.withOpacity(0.8),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationButton() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => _navigateTo('student-notifications'),
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Stack(
              children: [
                Icon(
                  Icons.notifications_none_rounded,
                  color: Theme.of(context).colorScheme.primary,
                ),
                Positioned(
                  right: 0,
                  top: 0,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.error,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 12,
                      minHeight: 12,
                    ),
                    child: const Text(
                      '3',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 8,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchButton() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: _showSearchDialog,
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.search_rounded,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileAvatar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => _navigateTo('studentprofile'),
          child: Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Theme.of(context).colorScheme.primary,
                  Theme.of(context).colorScheme.secondary,
                ],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: CircleAvatar(
              radius: 18,
              backgroundColor: Theme.of(context).colorScheme.surface,
              child: Text(
                "أ",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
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
          scale: 1.0 - (_pageAnimationController.value * 0.02),
          child: Opacity(
            opacity: 1.0 - (_pageAnimationController.value * 0.3),
            child: IndexedStack(
              index: _currentIndex,
              children: _webViewScreens,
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
        borderRadius: BorderRadius.horizontal(right: Radius.circular(24)),
      ),
      child: Column(
        children: [
          _buildDrawerHeader(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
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
                      title: 'الملف الشخصي',
                      isSelected: _currentIndex == 2,
                      onTap: () {
                        _onTabChange(2);
                        Navigator.pop(context);
                      },
                    ),
                    _buildMenuListTile(
                      icon: Icons.shopping_basket_rounded,
                      title: 'المنتجات',
                      isSelected: _currentIndex == 3,
                      onTap: () {
                        _onTabChange(3);
                        Navigator.pop(context);
                      },
                    ),
                    _buildMenuListTile(
                      icon: Icons.work_rounded,
                      title: 'الخدمات',
                      isSelected: _currentIndex == 4,
                      onTap: () {
                        _onTabChange(4);
                        Navigator.pop(context);
                      },
                    ),
                  ]),
                  const SizedBox(height: 16),
                  _buildMenuSection('أدوات إضافية', [
                    _buildMenuListTile(
                      icon: Icons.work_outline_rounded,
                      title: 'معرض الأعمال',
                      onTap: () {
                        _navigateTo('portfolio');
                        Navigator.pop(context);
                      },
                    ),
                    _buildMenuListTile(
                      icon: Icons.quiz_rounded,
                      title: 'إضافة سؤال',
                      onTap: () {
                        _navigateTo('add-question');
                        Navigator.pop(context);
                      },
                    ),
                    _buildMenuListTile(
                      icon: Icons.bookmark_rounded,
                      title: 'المحفوظات',
                      onTap: () {
                        _navigateTo('bookmarks');
                        Navigator.pop(context);
                      },
                    ),
                  ]),
                  const SizedBox(height: 16),
                  _buildMenuSection('التواصل', [
                    _buildMenuListTile(
                      icon: Icons.notifications_rounded,
                      title: 'الإشعارات',
                      badge: '3',
                      onTap: () {
                        _navigateTo('student-notifications');
                        Navigator.pop(context);
                      },
                    ),
                    _buildMenuListTile(
                      icon: Icons.message_rounded,
                      title: 'الرسائل',
                      onTap: () {
                        _navigateTo('student-messages');
                        Navigator.pop(context);
                      },
                    ),
                  ]),
                  const SizedBox(height: 16),
                  _buildMenuSection('الإعدادات', [
                    _buildMenuListTile(
                      icon: Icons.settings_rounded,
                      title: 'الإعدادات',
                      onTap: () {
                        Navigator.pushNamed(context, '/settings');
                      },
                    ),
                    _buildMenuListTile(
                      icon: Icons.privacy_tip_rounded,
                      title: 'سياسة الخصوصية',
                      onTap: () {
                        Navigator.pushNamed(context, '/privacy');
                      },
                    ),
                    _buildMenuListTile(
                      icon: Icons.info_rounded,
                      title: 'عن التطبيق',
                      onTap: () {
                        Navigator.pushNamed(context, '/about');
                      },
                    ),
                  ]),
                  const SizedBox(height: 32),
                ],
              ),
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
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24)),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: CircleAvatar(
                      radius: 25,
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      child: const Text(
                        "أ",
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        child: const Icon(Icons.close_rounded, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text(
                "أحمد محمد",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                "ahmed@example.com",
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white.withOpacity(0.8),
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  "طالب متميز",
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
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
              color: Theme.of(context).colorScheme.onSurfaceVariant,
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
    String? badge,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 2),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isSelected 
                  ? Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3)
                  : null,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isSelected 
                        ? Theme.of(context).colorScheme.primary.withOpacity(0.15)
                        : Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    icon,
                    color: isSelected 
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context).colorScheme.onSurfaceVariant,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                      color: isSelected 
                          ? Theme.of(context).colorScheme.primary
                          : Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ),
                if (badge != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.error,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      badge,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  )
                else
                  Icon(
                    Icons.chevron_left_rounded,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    size: 20,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNavBar() {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            spreadRadius: 0,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: _onTabChange,
          backgroundColor: Theme.of(context).colorScheme.surface,
          elevation: 0,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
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
              icon: Icon(Icons.person_outlined),
              selectedIcon: Icon(Icons.person_rounded),
              label: 'البروفايل',
            ),
            NavigationDestination(
              icon: Icon(Icons.shopping_basket_outlined),
              selectedIcon: Icon(Icons.shopping_basket_rounded),
              label: 'المنتجات',
            ),
            NavigationDestination(
              icon: Icon(Icons.work_outlined),
              selectedIcon: Icon(Icons.work_rounded),
              label: 'الخدمات',
            ),
          ],
        ),
      ),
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
            backgroundColor: Theme.of(context).colorScheme.primary,
            child: AnimatedIcon(
              icon: AnimatedIcons.menu_close,
              progress: _fabAnimationController,
              color: Colors.white,
            ),
          ),
        );
      },
    );
  }

  Future<void> _showSearchDialog() async {
    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: Row(
            children: [
              Icon(
                Icons.search_rounded,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 12),
              const Text('بحث'),
            ],
          ),
          content: TextField(
            autofocus: true,
            decoration: InputDecoration(
              hintText: 'ابحث عن الدورات أو المحتوى...',
              prefixIcon: Icon(
                Icons.search,
                color: Theme.of(context).colorScheme.primary,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            onSubmitted: (query) {
              Navigator.pop(context);
              _navigateTo('search?query=$query');
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(context);
                _navigateTo('search');
              },
              child: const Text('بحث'),
            ),
          ],
        );
      },
    );
  }

  void _navigateTo(String route) async {
    final fullUrl = 'http://localhost:8000/Academic/$route';
    await _prefs.setString('lastRoute', '/$route');
    
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => WebViewProScreen(
          initialUrl: fullUrl,
          key: ValueKey('$route-screen'),
          title: _getTitleFromRoute(route),
          route: '/$route',
        ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(1.0, 0.0);
          const end = Offset.zero;
          const curve = Curves.easeOutCubic;
          
          var slideAnimation = Tween(begin: begin, end: end)
              .chain(CurveTween(curve: curve))
              .animate(animation);
          
          var fadeAnimation = Tween(begin: 0.0, end: 1.0)
              .chain(CurveTween(curve: curve))
              .animate(animation);
          
          return SlideTransition(
            position: slideAnimation,
            child: FadeTransition(
              opacity: fadeAnimation,
              child: child,
            ),
          );
        },
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  String _getTitleFromRoute(String route) {
    final routeTitles = {
      'portfolio': 'معرض الأعمال',
      'add-question': 'إضافة سؤال',
      'student-notifications': 'الإشعارات',
      'student-messages': 'الرسائل',
      'settings': 'الإعدادات',
      'bookmarks': 'المحفوظات',
      'studentprofile': 'الملف الشخصي',
      'search': 'البحث',
    };
    return routeTitles[route.split('?')[0]] ?? 'أكاديميك برو';
  }
}

// شاشة WebView محسنة
class WebViewProScreen extends StatefulWidget {
  final String initialUrl;
  final String title;
  final String route;

  const WebViewProScreen({
    required this.initialUrl,
    required this.title,
    required this.route,
    super.key,
  });

  @override
  State<WebViewProScreen> createState() => _WebViewProScreenState();
}

class _WebViewProScreenState extends State<WebViewProScreen> 
    with TickerProviderStateMixin {
  late TextEditingController _urlController;
  late WebViewController _webViewController;
  late AnimationController _loadingAnimationController;
  late AnimationController _urlBarAnimationController;
  bool _isLoading = true;
  String _currentUrl = '';
  double _progress = 0;
  late SharedPreferences _prefs;
  final storage = const FlutterSecureStorage();
  bool _isWebViewInitialized = false;
  bool _showUrlBar = false;

  @override
  void initState() {
    super.initState();
    _initPrefs();
    _currentUrl = widget.initialUrl;
    _urlController = TextEditingController(text: _currentUrl);

    _loadingAnimationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat();
    
    _urlBarAnimationController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );

    if (kIsWeb) {
      _registerIframe(_currentUrl);
    } else {
      _initWebViewController();
    }
  }

  @override
  void dispose() {
    _urlController.dispose();
    _loadingAnimationController.dispose();
    _urlBarAnimationController.dispose();
    super.dispose();
  }

  Future<void> _initPrefs() async {
    _prefs = await SharedPreferences.getInstance();
    final lastUrl = _prefs.getString('lastUrl_${widget.route}');
    if (lastUrl != null && lastUrl.isNotEmpty) {
      _currentUrl = lastUrl;
      _urlController.text = lastUrl;
    }
  }

  void _initWebViewController() {
    _webViewController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Theme.of(context).scaffoldBackgroundColor)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (progress) {
            setState(() {
              _progress = progress / 100;
              _isLoading = progress < 100;
            });
            
            if (progress == 100) {
              _loadingAnimationController.stop();
            }
          },
          onPageStarted: (_) {
            setState(() => _isLoading = true);
            _loadingAnimationController.repeat();
          },
          onPageFinished: (_) {
            setState(() {
              _isLoading = false;
              _isWebViewInitialized = true;
            });
            _loadingAnimationController.stop();
            
            _webViewController.currentUrl().then((url) {
              if (url != null) {
                setState(() => _currentUrl = url);
                _urlController.text = url;
                _saveLastUrl(url);
              }
            });
          },
          onWebResourceError: (error) {
            setState(() => _isLoading = false);
            _loadingAnimationController.stop();
            _showErrorSnackBar('خطأ في التحميل: ${error.description}');
          },
          onUrlChange: (urlChange) {
            if (urlChange.url != null) {
              _saveLastUrl(urlChange.url!);
            }
          },
        ),
      )
      ..loadRequest(Uri.parse(_currentUrl));
  }

  void _registerIframe(String url) {
    ui.platformViewRegistry.registerViewFactory(
      'iframe-webview-${widget.key}',
      (int viewId) => html.IFrameElement()
        ..src = url
        ..style.border = 'none'
        ..style.height = '100%'
        ..style.width = '100%',
    );
  }

  void _loadUrl() {
    String url = _urlController.text.trim();
    if (!url.startsWith('http')) {
      url = 'https://$url';
    }
    setState(() => _currentUrl = url);
    _saveLastUrl(url);

    if (kIsWeb) {
      _registerIframe(url);
      setState(() {});
    } else {
      _webViewController.loadRequest(Uri.parse(url));
    }
    
    _toggleUrlBar();
  }

  void _reload() {
    if (kIsWeb) {
      _registerIframe(_currentUrl);
      setState(() {});
    } else {
      _webViewController.reload();
    }
  }

  void _goBack() async {
    if (kIsWeb) {
      _showInfoSnackBar('زر الرجوع غير مدعوم على نسخة الويب');
    } else {
      if (await _webViewController.canGoBack()) {
        await _webViewController.goBack();
      } else {
        _showInfoSnackBar('لا يوجد صفحة للرجوع إليها');
      }
    }
  }

  void _goForward() async {
    if (!kIsWeb) {
      if (await _webViewController.canGoForward()) {
        await _webViewController.goForward();
      } else {
        _showInfoSnackBar('لا يوجد صفحة للتقدم إليها');
      }
    }
  }

  void _goHome() {
    setState(() => _currentUrl = widget.initialUrl);
    _urlController.text = widget.initialUrl;
    _saveLastUrl(widget.initialUrl);
    
    if (kIsWeb) {
      _registerIframe(widget.initialUrl);
    } else {
      _webViewController.loadRequest(Uri.parse(widget.initialUrl));
    }
  }

  void _toggleUrlBar() {
    setState(() => _showUrlBar = !_showUrlBar);
    _showUrlBar 
        ? _urlBarAnimationController.forward()
        : _urlBarAnimationController.reverse();
  }

  Future<void> _saveLastUrl(String url) async {
    await _prefs.setString('lastUrl_${widget.route}', url);
  }

  void _showErrorSnackBar(String message) {
    if (!mounted) return;
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              Icons.error_outline_rounded,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Theme.of(context).colorScheme.errorContainer,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }

  void _showInfoSnackBar(String message) {
    if (!mounted) return;
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              Icons.info_outline_rounded,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }

  Widget _buildWebView() {
    return Stack(
      children: [
        WebViewWidget(controller: _webViewController),
        if (!_isWebViewInitialized)
          _buildLoadingIndicator(),
      ],
    );
  }

  Widget _buildWebAlternative() {
    return HtmlElementView(
      viewType: 'iframe-webview-${widget.key}',
      key: widget.key,
    );
  }

  Widget _buildLoadingIndicator() {
    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedBuilder(
              animation: _loadingAnimationController,
              builder: (context, child) {
                return Transform.rotate(
                  angle: _loadingAnimationController.value * 2 * 3.14159,
                  child: Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Theme.of(context).colorScheme.primary,
                          Theme.of(context).colorScheme.secondary,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: const Icon(
                      Icons.school_rounded,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
            Text(
              'جاري التحميل...',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              width: 200,
              height: 4,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceVariant,
                borderRadius: BorderRadius.circular(2),
              ),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: _progress,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Theme.of(context).colorScheme.primary,
                        Theme.of(context).colorScheme.secondary,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUrlBar() {
    return AnimatedBuilder(
      animation: _urlBarAnimationController,
      builder: (context, child) {
        return Container(
          height: 70 * _urlBarAnimationController.value,
          child: SingleChildScrollView(
            physics: const NeverScrollableScrollPhysics(),
            child: Container(
              height: 70,
              padding: const EdgeInsets.all(12.0),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _urlController,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                          borderSide: BorderSide.none,
                        ),
                        labelText: 'أدخل الرابط',
                        suffixIcon: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(20),
                            onTap: _loadUrl,
                            child: Icon(
                              Icons.search,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        ),
                        filled: true,
                        fillColor: Theme.of(context).colorScheme.surfaceVariant,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      ),
                      onSubmitted: (_) => _loadUrl(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: _toggleUrlBar,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.close,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildNavigationControls() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            spreadRadius: 0,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavButton(Icons.arrow_back_rounded, _goBack, 'رجوع'),
          _buildNavButton(Icons.arrow_forward_rounded, _goForward, 'تقدم'),
          _buildNavButton(Icons.refresh_rounded, _reload, 'تحديث'),
          _buildNavButton(Icons.home_rounded, _goHome, 'الرئيسية'),
          _buildNavButton(Icons.link_rounded, _toggleUrlBar, 'الرابط'),
        ],
      ),
    );
  }

  Widget _buildNavButton(IconData icon, VoidCallback onPressed, String tooltip) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onPressed,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Column(
            children: [
              if (!kIsWeb) _buildUrlBar(),
              Expanded(
                child: kIsWeb ? _buildWebAlternative() : _buildWebView(),
              ),
              if (!kIsWeb) _buildNavigationControls(),
            ],
          ),
          if (_isLoading && !kIsWeb)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                height: 4,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Theme.of(context).colorScheme.primary,
                      Theme.of(context).colorScheme.secondary,
                    ],
                  ),
                ),
                child: LinearProgressIndicator(
                  value: _progress,
                  backgroundColor: Colors.transparent,
                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.transparent),
                  minHeight: 4,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class ProfileProScreen extends StatelessWidget {
  const ProfileProScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const WebViewProScreen(
      initialUrl: 'http://localhost:8000/Academic/studentprofile',
      title: 'الملف الشخصي',
      route: '/profile',
      key: ValueKey('profile-screen'),
    );
  }
}

class CoursesProScreen extends StatelessWidget {
  const CoursesProScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const WebViewProScreen(
      initialUrl: 'http://localhost:8000/Academic/courses',
      title: 'الدورات التعليمية',
      route: '/courses',
      key: ValueKey('courses-screen'),
    );
  }
}

class PortfolioProScreen extends StatelessWidget {
  const PortfolioProScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const WebViewProScreen(
      initialUrl: 'http://localhost:8000/Academic/portfolio',
      title: 'معرض الأعمال',
      route: '/portfolio',
      key: ValueKey('portfolio-screen'),
    );
  }
}

class SettingsScreen extends StatefulWidget {
  final bool isDarkMode;
  final ValueChanged<bool> onThemeChanged;

  const SettingsScreen({
    super.key,
    required this.isDarkMode,
    required this.onThemeChanged,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> 
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('الإعدادات'),
        leading: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => Navigator.pop(context),
            child: const Icon(Icons.arrow_back_rounded),
          ),
        ),
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionHeader('المظهر'),
              _buildThemeCard(),
              const SizedBox(height: 24),
              _buildSectionHeader('عام'),
              _buildGeneralCard(),
              const SizedBox(height: 24),
              _buildSectionHeader('حول التطبيق'),
              _buildAboutCard(),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, right: 4),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.bold,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }

  Widget _buildThemeCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                widget.isDarkMode ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'الوضع المظلم',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    'تفعيل المظهر المظلم للتطبيق',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Switch(
              value: widget.isDarkMode,
              onChanged: widget.onThemeChanged,
              activeColor: Theme.of(context).colorScheme.primary,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGeneralCard() {
    return Card(
      child: Column(
        children: [
          _buildSettingsTile(
            icon: Icons.privacy_tip_rounded,
            title: 'سياسة الخصوصية',
            subtitle: 'اطلع على سياسة الخصوصية',
            onTap: () => Navigator.pushNamed(context, '/privacy'),
          ),
          const Divider(height: 1),
          _buildSettingsTile(
            icon: Icons.info_rounded,
            title: 'عن التطبيق',
            subtitle: 'معلومات حول التطبيق',
            onTap: () => Navigator.pushNamed(context, '/about'),
          ),
          const Divider(height: 1),
          _buildSettingsTile(
            icon: Icons.share_rounded,
            title: 'مشاركة التطبيق',
            subtitle: 'شارك التطبيق مع الأصدقاء',
            onTap: () => _shareApp(context),
          ),
          const Divider(height: 1),
          _buildSettingsTile(
            icon: Icons.star_rounded,
            title: 'تقييم التطبيق',
            subtitle: 'قيم التطبيق في المتجر',
            onTap: () => _rateApp(context),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  icon,
                  color: Theme.of(context).colorScheme.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_left_rounded,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAboutCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Theme.of(context).colorScheme.primary,
                    Theme.of(context).colorScheme.secondary,
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.school_rounded,
                size: 40,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'أكاديميك برو',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'الإصدار 2.0.0',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w500,
                  fontSize: 12,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'بوابة المعرفة الذكية للتعلم الإلكتروني',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _shareApp(BuildContext context) async {
    final url = Uri.parse('https://example.com/app-download');
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('تعذر فتح رابط المشاركة'),
          backgroundColor: Theme.of(context).colorScheme.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      );
    }
  }

  Future<void> _rateApp(BuildContext context) async {
    final url = Uri.parse('https://example.com/app-rating');
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('تعذر فتح صفحة التقييم'),
          backgroundColor: Theme.of(context).colorScheme.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      );
    }
  }
}

