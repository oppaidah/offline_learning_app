import 'package:flutter/material.dart';
import 'package:offline_learning_app/presentation/onboarding/onboarding_screen.dart'; 

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              flex: 6,
              child: _buildIllustration(),
            ),
            Expanded(
              flex: 4,
              child: _buildContent(context),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds the illustration section at the top of the page.
  Widget _buildIllustration() {
    return Container(
      alignment: Alignment.bottomCenter,
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Image.asset(
        'assets/welcome_illustration.png',
        fit: BoxFit.contain,
      ),
    );
  }

  /// Builds the content section with the title, subtitle, and "Get Started" button.
  Widget _buildContent(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 30.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Welcome to SALFORD',
            style: TextStyle(
              fontFamily: 'Clash Display',
              fontSize: 28,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1C1C1C),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Unlock the best IT courses for\nyour career growth.',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w500,
              color: Color(0xFF6E6E6E),
              height: 1.3,
            ),
          ),
          const Spacer(), 
          GestureDetector(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const OnboardingScreen(),
                ),
              );
            },
            child: Container(
              width: 157,
              height: 50,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF087E8B), Color(0xFF0B3954)],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                borderRadius: BorderRadius.circular(30),
              ),
              child: const Center(
                child: Text(
                  'Get Started',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}