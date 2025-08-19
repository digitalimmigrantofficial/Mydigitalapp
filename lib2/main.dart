import 'package:flutter/material.dart';
import 'enhanced_main_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'أكاديميك برو المحسن',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          primary: Colors.blue,
          secondary: Colors.green,
          tertiary: Colors.purple,
        ),
        useMaterial3: true,
      ),
      home: const EnhancedMainScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}