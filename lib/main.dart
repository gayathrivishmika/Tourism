import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/tour_provider.dart';
import 'screens/welcome_screen.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => TourProvider(),
      child: const LankaExplorerApp(),
    ),
  );
}

class LankaExplorerApp extends StatelessWidget {
  const LankaExplorerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lanka Explorer',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFF00796B),
        useMaterial3: true,
      ),
      home: WelcomeScreen(),
    );
  }
}