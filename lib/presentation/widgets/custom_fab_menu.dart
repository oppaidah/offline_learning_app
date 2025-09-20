import 'dart:ui';
import 'package:flutter/material.dart';
import '../home/home_page.dart';
import '../profile/profile_page.dart';
import '../search/search_page.dart';
import '../my_courses/my_courses_page.dart';
import '../settings/settings_page.dart';

class CustomFabMenu extends StatefulWidget {
  final String currentPage;
  final Map<String, dynamic> userData;
  final String token;

  const CustomFabMenu({
    super.key,
    required this.currentPage,
    required this.userData,
    required this.token,
  });

  @override
  State<CustomFabMenu> createState() => _CustomFabMenuState();
}

class _CustomFabMenuState extends State<CustomFabMenu> {
  bool _isMenuOpen = false;

  void _onMenuButtonTap(int index) {
    // 0=Home, 1=Search, 2=My Courses, 3=Profile, 4=Settings
    if (index == 0 && widget.currentPage != 'home') {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => HomePage(userData: widget.userData, token: widget.token)),
        (route) => false,
      );
    } else if (index == 1 && widget.currentPage != 'search') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => SearchPage(
            token: widget.token,
            userData: widget.userData,
          ),
        ),
      );
    } else if (index == 2 && widget.currentPage != 'my_courses') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => MyCoursesPage(userData: widget.userData, token: widget.token)),
      );
    } else if (index == 3 && widget.currentPage != 'profile') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => ProfilePage(userData: widget.userData, token: widget.token)),
      );
    } else if (index == 4) { 
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => SettingsPage(userData: widget.userData, token: widget.token)),
      );
    } else {
      // If on the same page, just close the menu
      setState(() {
        _isMenuOpen = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        _buildMenuBackground(),
        ..._buildMenuButtons(),
        _buildFloatingActionButton(),
      ],
    );
  }
  
  Widget _buildMenuBackground() {
    final screenWidth = MediaQuery.of(context).size.width;
    final backgroundBottom = 56.0 - (254 / 2);
    final backgroundLeft = (screenWidth / 2) - (254 / 2);

    return Positioned(
      bottom: backgroundBottom,
      left: backgroundLeft,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 250),
        opacity: _isMenuOpen ? 1.0 : 0.0,
        child: IgnorePointer(
          ignoring: !_isMenuOpen,
          child: ClipOval(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
              child: Container(
                width: 254,
                height: 254,
                decoration: BoxDecoration(
                  color: const Color.fromRGBO(195, 195, 195, 0.3),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildMenuButtons() {
    final screenWidth = MediaQuery.of(context).size.width;
    final centerLeft = (screenWidth / 2) - 42;
    const centerBottom = 40.0 + 36.0;

    final positions = [
      {'bottom': centerBottom - 60, 'left': centerLeft - 70},
      {'bottom': centerBottom + 5, 'left': centerLeft - 55},
      {'bottom': centerBottom + 35, 'left': centerLeft + 10},
      {'bottom': centerBottom + 5, 'left': centerLeft + 75},
      {'bottom': centerBottom - 60, 'left': centerLeft + 90},
    ];

    final icons = [
      Icons.home,
      Icons.grid_view_outlined,
      Icons.bookmark_border,
      Icons.person_outline,
      Icons.settings_outlined,
    ];

    return List.generate(5, (index) {
      final bool isSelected = 
          (widget.currentPage == 'home' && index == 0) || 
          (widget.currentPage == 'search' && index == 1) || 
          (widget.currentPage == 'my_courses' && index == 2) ||
          (widget.currentPage == 'profile' && index == 3);
      
      return AnimatedPositioned(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        bottom: _isMenuOpen ? positions[index]['bottom']! : 40.0,
        left: _isMenuOpen ? positions[index]['left']! : (screenWidth / 2) - 36,
        child: GestureDetector(
          onTap: () => _onMenuButtonTap(index),
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 200),
            opacity: _isMenuOpen ? 1.0 : 0.0,
            child: Container(
              width: 62,
              height: 62,
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFF0B3954) : Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10)
                ],
              ),
              child: Icon(icons[index],
                  color: isSelected ? Colors.white : const Color(0xFF303030)),
            ),
          ),
        ),
      );
    });
  }
  
  Widget _buildFloatingActionButton() {
    final screenWidth = MediaQuery.of(context).size.width;

    const closedSize = 72.0;
    const openSize = 84.0;

    const closedBottom = 40.0;
    const wheelCenterBottom = 56.0;
    final openBottom = wheelCenterBottom - (openSize / 2);

    final closedLeft = (screenWidth / 2) - (closedSize / 2);
    final openLeft = (screenWidth / 2) - (openSize / 2);

    return AnimatedPositioned(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      bottom: _isMenuOpen ? openBottom : closedBottom,
      left: _isMenuOpen ? openLeft : closedLeft,
      child: GestureDetector(
        onTap: () {
          setState(() {
            _isMenuOpen = !_isMenuOpen;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          width: _isMenuOpen ? openSize : closedSize,
          height: _isMenuOpen ? openSize : closedSize,
          decoration: BoxDecoration(
            color: _isMenuOpen ? Colors.white : const Color(0xFF087E8B),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10)
            ],
          ),
          child: AnimatedRotation(
            turns: _isMenuOpen ? 0.125 : 0,
            duration: const Duration(milliseconds: 200),
            child: Icon(
              Icons.add,
              color: _isMenuOpen ? const Color(0xFF1C1C1C) : Colors.white,
              size: 34,
            ),
          ),
        ),
      ),
    );
  }
}