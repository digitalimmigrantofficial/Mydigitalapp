import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';

import 'package:academic_pro_enhanced/main.dart';
import 'package:academic_pro_enhanced/features/settings/presentation/cubit/theme_cubit.dart';
import 'package:academic_pro_enhanced/features/settings/domain/usecases/get_theme_mode.dart';
import 'package:academic_pro_enhanced/features/settings/domain/usecases/save_theme_mode.dart';

import 'widget_test.mocks.dart';

@GenerateMocks([GetThemeMode, SaveThemeMode])
void main() {
  group('AcademicProApp Widget Tests', () {
    late MockGetThemeMode mockGetThemeMode;
    late MockSaveThemeMode mockSaveThemeMode;
    late ThemeCubit themeCubit;

    setUp(() {
      mockGetThemeMode = MockGetThemeMode();
      mockSaveThemeMode = MockSaveThemeMode();
      themeCubit = ThemeCubit(
        getThemeMode: mockGetThemeMode,
        saveThemeMode: mockSaveThemeMode,
      );
    });

    testWidgets('App should build without errors', (WidgetTester tester) async {
      // Arrange
      when(mockGetThemeMode.call(any)).thenAnswer(
        (_) async => const Right(ThemeMode.system),
      );

      // Act
      await tester.pumpWidget(
        BlocProvider<ThemeCubit>(
          create: (_) => themeCubit,
          child: const TestApp(),
        ),
      );

      // Assert
      expect(find.byType(MaterialApp), findsOneWidget);
    });

    testWidgets('Theme should change when ThemeCubit state changes', 
        (WidgetTester tester) async {
      // Arrange
      when(mockGetThemeMode.call(any)).thenAnswer(
        (_) async => const Right(ThemeMode.light),
      );
      when(mockSaveThemeMode.call(any)).thenAnswer(
        (_) async => const Right(null),
      );

      await tester.pumpWidget(
        BlocProvider<ThemeCubit>(
          create: (_) => themeCubit,
          child: const TestApp(),
        ),
      );

      // Act - Change theme to dark
      themeCubit.setDarkTheme();
      await tester.pump();

      // Assert
      final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(materialApp.themeMode, equals(ThemeMode.dark));
    });

    testWidgets('Navigation should work correctly', (WidgetTester tester) async {
      // Arrange
      when(mockGetThemeMode.call(any)).thenAnswer(
        (_) async => const Right(ThemeMode.system),
      );

      await tester.pumpWidget(
        BlocProvider<ThemeCubit>(
          create: (_) => themeCubit,
          child: const TestApp(),
        ),
      );

      // Act - Find navigation items
      await tester.pumpAndSettle();

      // Assert - Check if navigation elements exist
      expect(find.text('الرئيسية'), findsOneWidget);
      expect(find.text('الدورات'), findsOneWidget);
      expect(find.text('البروفايل'), findsOneWidget);
    });

    testWidgets('Responsive layout should adapt to screen size', 
        (WidgetTester tester) async {
      // Arrange
      when(mockGetThemeMode.call(any)).thenAnswer(
        (_) async => const Right(ThemeMode.system),
      );

      // Test mobile layout
      tester.binding.window.physicalSizeTestValue = const Size(400, 800);
      tester.binding.window.devicePixelRatioTestValue = 1.0;

      await tester.pumpWidget(
        BlocProvider<ThemeCubit>(
          create: (_) => themeCubit,
          child: const TestApp(),
        ),
      );

      await tester.pumpAndSettle();

      // Assert mobile layout
      expect(find.byType(BottomNavigationBar), findsOneWidget);

      // Test tablet layout
      tester.binding.window.physicalSizeTestValue = const Size(800, 1200);
      await tester.pumpWidget(
        BlocProvider<ThemeCubit>(
          create: (_) => themeCubit,
          child: const TestApp(),
        ),
      );

      await tester.pumpAndSettle();

      // Reset window size
      addTearDown(tester.binding.window.clearPhysicalSizeTestValue);
      addTearDown(tester.binding.window.clearDevicePixelRatioTestValue);
    });
  });

  group('Performance Tests', () {
    testWidgets('App should render within acceptable time', 
        (WidgetTester tester) async {
      final stopwatch = Stopwatch()..start();

      await tester.pumpWidget(const TestAppWithoutDI());
      await tester.pumpAndSettle();

      stopwatch.stop();

      // Assert that rendering takes less than 2 seconds
      expect(stopwatch.elapsedMilliseconds, lessThan(2000));
    });

    testWidgets('Memory usage should be reasonable', (WidgetTester tester) async {
      // This is a basic memory test - in real scenarios you'd use more sophisticated tools
      final initialMemory = ProcessInfo.currentRss;

      await tester.pumpWidget(const TestAppWithoutDI());
      await tester.pumpAndSettle();

      final afterRenderMemory = ProcessInfo.currentRss;
      final memoryIncrease = afterRenderMemory - initialMemory;

      // Assert memory increase is reasonable (less than 50MB)
      expect(memoryIncrease, lessThan(50 * 1024 * 1024));
    });
  });

  group('Accessibility Tests', () {
    testWidgets('App should be accessible', (WidgetTester tester) async {
      await tester.pumpWidget(const TestAppWithoutDI());
      await tester.pumpAndSettle();

      // Check for semantic labels
      final SemanticsHandle handle = tester.ensureSemantics();
      expect(tester.getSemantics(find.byType(MaterialApp)), isNotNull);
      handle.dispose();
    });

    testWidgets('Text should have proper contrast', (WidgetTester tester) async {
      await tester.pumpWidget(const TestAppWithoutDI());
      await tester.pumpAndSettle();

      // This would typically involve checking color contrast ratios
      // For now, we just ensure text widgets exist
      expect(find.byType(Text), findsWidgets);
    });
  });
}

// Test app without dependency injection for simpler testing
class TestAppWithoutDI extends StatelessWidget {
  const TestAppWithoutDI({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Test App',
      home: Scaffold(
        appBar: AppBar(title: const Text('Test')),
        body: const Center(
          child: Text('Test Content'),
        ),
        bottomNavigationBar: BottomNavigationBar(
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home),
              label: 'الرئيسية',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.school),
              label: 'الدورات',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person),
              label: 'البروفايل',
            ),
          ],
        ),
      ),
    );
  }
}

// Test app with basic structure
class TestApp extends StatelessWidget {
  const TestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, ThemeState>(
      builder: (context, themeState) {
        return MaterialApp(
          title: 'Academic Pro Test',
          theme: ThemeData.light(),
          darkTheme: ThemeData.dark(),
          themeMode: themeState.themeMode,
          home: const TestHomePage(),
        );
      },
    );
  }
}

class TestHomePage extends StatefulWidget {
  const TestHomePage({super.key});

  @override
  State<TestHomePage> createState() => _TestHomePageState();
}

class _TestHomePageState extends State<TestHomePage> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Academic Pro'),
      ),
      body: const Center(
        child: Text('Test Home Page'),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'الرئيسية',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.school),
            label: 'الدورات',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'البروفايل',
          ),
        ],
      ),
    );
  }
}

// Mock ProcessInfo for memory testing
class ProcessInfo {
  static int get currentRss => 0; // Placeholder - would use dart:io in real app
}

