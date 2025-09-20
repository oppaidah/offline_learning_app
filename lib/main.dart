import 'package:flutter/material.dart';
import 'package:offline_learning_app/presentation/splash/splash_screen.dart';


const Color _primaryColor = Color(0xFF087E8B);
const Color _backgroundColor = Color(0xFFF8F1F1);

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Learning App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: _primaryColor),
        fontFamily: 'Montserrat',
        scaffoldBackgroundColor: _backgroundColor,
        visualDensity: VisualDensity.adaptivePlatformDensity,
        useMaterial3: true,
      ),
      home: const SplashScreen(),
    );
  }
}