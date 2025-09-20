import 'package:flutter/material.dart';
import 'package:offline_learning_app/presentation/login/login_page.dart';

// A simple data model for the content of each onboarding page.
class OnboardingItem {
  final String imagePath;
  final String title;
  final String subtitle;

  const OnboardingItem({
    required this.imagePath,
    required this.title,
    required this.subtitle,
  });
}

/// A stateful widget that manages the entire onboarding flow using a PageView.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  // Controller to manage page transitions.
  final PageController _pageController = PageController();
  
  // The current page index, starting from 0.
  int _currentPage = 0;

  // List of content for all onboarding pages. Adding/removing pages here.
  static final List<OnboardingItem> _onboardingData = [
    const OnboardingItem(
      imagePath: 'assets/ob1_illustration.png',
      title: 'Explore a wide range of IT Courses',
      subtitle: 'From coding to cybersecurity, we have it all!',
    ),
    const OnboardingItem(
      imagePath: 'assets/ob2_illustration.png',
      title: 'Learn on your own Schedule',
      subtitle: 'Access courses on the go, anytime, from anywhere.',
    ),
    const OnboardingItem(
      imagePath: 'assets/ob3_illustration.png',
      title: 'Ready to dive into Learning?',
      subtitle: 'Create an account to save your progress and start your journey!',
    ),
  ];

  @override
  void initState() {
    super.initState();
    // Listen for page scrolls to update the current page index.
    _pageController.addListener(() {
      setState(() {
        _currentPage = _pageController.page?.round() ?? 0;
      });
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  // Navigates to the LoginPage, removing the onboarding flow from the back stack.
  void _navigateToLogin() {
    if (mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const LoginPage()),
        (Route<dynamic> route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _onboardingData.length,
                itemBuilder: (context, index) {
                  // Builds each page using a reusable layout widget.
                  return OnboardingPageLayout(item: _onboardingData[index]);
                },
              ),
            ),
            // The bottom navigation bar (Skip, Dots, Next).
            _buildBottomNavBar(),
          ],
        ),
      ),
    );
  }

  /// Builds the navigation bar at the bottom of the screen.
  Widget _buildBottomNavBar() {
    // Determine if the current page is the last page.
    bool isLastPage = _currentPage == _onboardingData.length - 1;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 30.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Skip Button
          TextButton(
            onPressed: _navigateToLogin,
            child: const Text(
              'Skip',
              style: TextStyle(
                fontFamily: 'Montserrat',
                fontSize: 18,
                color: Color(0xFF303030),
              ),
            ),
          ),
          
          // Page Indicator Dots
          Row(
            children: List.generate(
              _onboardingData.length,
              (index) => _buildDot(isActive: index == _currentPage),
            ),
          ),
          
          // Next / Get Started Button
          TextButton(
            onPressed: () {
              if (isLastPage) {
                _navigateToLogin();
              } else {
                _pageController.nextPage(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                );
              }
            },
            child: Text(
              isLastPage ? 'Get Started' : 'Next',
              style: const TextStyle(
                fontFamily: 'DM Sans',
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1B1B1B),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Builds a single dot for the page indicator.
  Widget _buildDot({required bool isActive}) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      margin: const EdgeInsets.symmetric(horizontal: 4.0),
      width: isActive ? 12 : 8,
      height: isActive ? 12 : 8,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isActive
            ? const Color(0xFF087E8B)
            : const Color.fromRGBO(8, 126, 139, 0.2),
      ),
    );
  }
}


/// A reusable widget to display the content of a single onboarding page.
class OnboardingPageLayout extends StatelessWidget {
  final OnboardingItem item;
  
  const OnboardingPageLayout({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Spacer(flex: 2),
        Image.asset(
          item.imagePath,
          height: MediaQuery.of(context).size.height * 0.4,
          fit: BoxFit.contain,
        ),
        const Spacer(flex: 1),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.title,
                textAlign: TextAlign.start,
                style: const TextStyle(
                  fontFamily: 'Clash Display',
                  fontSize: 28,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1C1C1C),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                item.subtitle,
                textAlign: TextAlign.start,
                style: const TextStyle(
                  fontFamily: 'Montserrat',
                  fontSize: 20,
                  color: Color(0xFF6E6E6E),
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
        const Spacer(flex: 2),
      ],
    );
  }
}