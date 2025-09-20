import 'dart:async';
import 'package:flutter/material.dart';
import 'package:offline_learning_app/presentation/onboarding/welcome_page.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Navigate to the WelcomePage after a 3-second delay.
    Timer(const Duration(seconds: 3), () {
      if (mounted) { // Check if the widget is still in the tree
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const WelcomePage()),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        alignment: Alignment.center,
        children: [
          // Background decorative circles are moved into a helper widget for clarity.
          _buildBackgroundCircles(),
          
          // The logo is now centered declaratively without complex calculations.
          SizedBox(
            width: 289,
            height: 251,
            child: Image.asset('assets/logo.png', fit: BoxFit.contain),
          ),
        ],
      ),
    );
  }

  /// Builds the three decorative circles in the background.
  Widget _buildBackgroundCircles() {
    return Stack(
      children: [
        Positioned(
          top: 601,
          left: (MediaQuery.of(context).size.width - 482) / 2,
          child: _buildCircle(
            size: 482,
            color: const Color.fromRGBO(8, 126, 139, 0.7),
          ),
        ),
        Positioned(
          top: 641,
          left: (MediaQuery.of(context).size.width - 402) / 2,
          child: _buildCircle(
            size: 402,
            color: const Color.fromRGBO(8, 126, 139, 0.8),
          ),
        ),
        Positioned(
          top: 691,
          left: (MediaQuery.of(context).size.width - 302) / 2,
          child: _buildCircle(
            size: 302,
            color: const Color(0xFF087E8B),
          ),
        ),
      ],
    );
  }

  /// Helper widget to create a circle with a specific size and color.
  Widget _buildCircle({required double size, required Color color}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
      ),
    );
  }
}