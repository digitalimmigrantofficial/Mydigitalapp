import 'package:flutter/material.dart';

class Breakpoints {
  static const double mobile = 640;
  static const double tablet = 1024;
  static const double desktop = 1280;
  static const double largeDesktop = 1536;
}

class ResponsiveBuilder extends StatelessWidget {
  final Widget mobile;
  final Widget? tablet;
  final Widget? desktop;
  final Widget? largeDesktop;

  const ResponsiveBuilder({
    Key? key,
    required this.mobile,
    this.tablet,
    this.desktop,
    this.largeDesktop,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;

        if (width >= Breakpoints.largeDesktop && largeDesktop != null) {
          return largeDesktop!;
        } else if (width >= Breakpoints.desktop && desktop != null) {
          return desktop!;
        } else if (width >= Breakpoints.tablet && tablet != null) {
          return tablet!;
        } else {
          return mobile;
        }
      },
    );
  }
}

extension ContextExtensions on BuildContext {
  bool get isMobile => MediaQuery.of(this).size.width < Breakpoints.tablet;
  bool get isTablet => MediaQuery.of(this).size.width >= Breakpoints.tablet && 
                      MediaQuery.of(this).size.width < Breakpoints.desktop;
  bool get isDesktop => MediaQuery.of(this).size.width >= Breakpoints.desktop;
  bool get isLargeDesktop => MediaQuery.of(this).size.width >= Breakpoints.largeDesktop;

  double get screenWidth => MediaQuery.of(this).size.width;
  double get screenHeight => MediaQuery.of(this).size.height;

  // Responsive padding
  double get responsivePadding {
    if (isMobile) return 16.0;
    if (isTablet) return 24.0;
    return 32.0;
  }

  // Responsive font size multiplier
  double get fontSizeMultiplier {
    if (isMobile) return 1.0;
    if (isTablet) return 1.1;
    return 1.2;
  }

  // Safe area with responsive minimum
  EdgeInsets get responsiveSafeArea {
    final safePadding = MediaQuery.of(this).padding;
    return EdgeInsets.only(
      top: safePadding.top + (isMobile ? 8 : 16),
      bottom: safePadding.bottom + (isMobile ? 8 : 16),
      left: responsivePadding,
      right: responsivePadding,
    );
  }
}

class ResponsiveGrid extends StatelessWidget {
  final List<Widget> children;
  final double spacing;
  final double runSpacing;
  final int mobileColumns;
  final int tabletColumns;
  final int desktopColumns;

  const ResponsiveGrid({
    Key? key,
    required this.children,
    this.spacing = 16.0,
    this.runSpacing = 16.0,
    this.mobileColumns = 1,
    this.tabletColumns = 2,
    this.desktopColumns = 3,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        int columns;
        if (context.isMobile) {
          columns = mobileColumns;
        } else if (context.isTablet) {
          columns = tabletColumns;
        } else {
          columns = desktopColumns;
        }

        final itemWidth = (constraints.maxWidth - (spacing * (columns - 1))) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: runSpacing,
          children: children.map((child) => 
            SizedBox(
              width: itemWidth,
              child: child,
            ),
          ).toList(),
        );
      },
    );
  }
}
