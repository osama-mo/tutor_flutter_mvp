import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'features/mushaf/mushaf_test_page.dart';

/// Entry point for the Mushaf Layout Test application
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Configure system UI
  await _configureSystemUI();
  
  // Run the Flutter application
  runApp(const MushafLayoutTestApp());
}

/// Configures system UI elements for better user experience
Future<void> _configureSystemUI() async {
  // Set preferred orientations (portrait only for this MVP)
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  
  // Configure status bar appearance
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF1E1E2E),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
}

/// Root widget for the Mushaf Layout Test application
class MushafLayoutTestApp extends StatelessWidget {
  const MushafLayoutTestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mushaf Layout Test',
      debugShowCheckedModeBanner: false,
      
      // App theme configuration
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.brown,
          brightness: Brightness.light,
        ),
      ),
      
      // Home screen - Mushaf test page
      home: const MushafTestPage(),
    );
  }
}
