import 'package:flutter/material.dart';
// Assurez-vous de modifier ces imports selon le nom réel de vos fichiers
import 'package:mobile/features/onboarding/screens/onboarding_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Application Mobile',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF6750A4), // Couleur principale
      ),
      // L'application démarre directement sur l'onboarding
      home: const OnboardingScreen(),
    );
  }
}