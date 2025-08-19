class AppConstants {
  // App Information
  static const String appName = 'Academic Pro Enhanced';
  static const String appVersion = '2.0.0+1';

  // API Endpoints (customize as needed)
  static const String baseUrl = 'https://your-api.com/api';

  // Default URLs for WebView tabs
  static const List<String> defaultUrls = [
    'https://your-website.com',
    'https://library.your-website.com',
    'https://courses.your-website.com',
    'https://exams.your-website.com',
    'https://profile.your-website.com',
  ];

  // Tab Labels
  static const List<String> tabLabels = [
    'الرئيسية',
    'المكتبة', 
    'الدروس',
    'الامتحانات',
    'الملف الشخصي',
  ];

  // Animation Durations
  static const Duration shortAnimation = Duration(milliseconds: 300);
  static const Duration mediumAnimation = Duration(milliseconds: 600);
  static const Duration longAnimation = Duration(milliseconds: 1000);

  // Responsive Breakpoints
  static const double mobileBreakpoint = 640;
  static const double tabletBreakpoint = 1024;
  static const double desktopBreakpoint = 1280;

  // Spacing
  static const double smallSpacing = 8.0;
  static const double mediumSpacing = 16.0;
  static const double largeSpacing = 24.0;
  static const double extraLargeSpacing = 32.0;

  // Border Radius
  static const double smallRadius = 8.0;
  static const double mediumRadius = 12.0;
  static const double largeRadius = 16.0;
  static const double extraLargeRadius = 20.0;

  // Elevation
  static const double lowElevation = 1.0;
  static const double mediumElevation = 4.0;
  static const double highElevation = 8.0;
}
