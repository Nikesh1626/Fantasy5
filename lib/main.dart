import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart'; // 1. Add this import
import 'firebase_options.dart'; // 2. Add this import for the generated file
import 'onboarding/onboarding_screen.dart';

// 3. Make the main function async
void main() async {
  // 4. Ensure Flutter is ready before initializing Firebase
  WidgetsFlutterBinding.ensureInitialized();
  // 5. Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: Colors.black,
        textTheme: const TextTheme(
          bodyLarge: TextStyle(fontFamily: 'Inter'),
          bodyMedium: TextStyle(fontFamily: 'Inter'),
        ),
        // You can also define your color scheme here for consistency
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF00A3FF),
          secondary: Color(0xFF334155),
          surface: Color(0xFF0A192F),
          onSurface: Colors.white,
          background: Colors.black,
        ),
      ),
      home: const OnboardingScreen(),
    );
  }
}