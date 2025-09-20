import 'package:flutter/material.dart';
import '../widgets/custom_fab_menu.dart';
import '../certifications/certifications_page.dart';
import '../my_courses/my_courses_page.dart';
import '../settings/settings_page.dart';

class ProfilePage extends StatefulWidget {
  final Map<String, dynamic> userData;
  final String token;

  const ProfilePage({
    super.key,
    required this.userData,
    required this.token,
  });

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> { 
  
  // --- Hold user data in the state so it can be updated ---
  late Map<String, dynamic> _userData;

  @override
  void initState() {
    super.initState();
    _userData = widget.userData;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F1F1),
      appBar: AppBar(
        title: const Text('Profile', style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
            children: [
              _buildProfileHeader(_userData), // Use state variable
              const SizedBox(height: 30),
              _buildProfileMenuItem(
                title: 'Your Current Courses',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => MyCoursesPage(token: widget.token, userData: _userData)),
                  );
                },
              ),
              const SizedBox(height: 15),
              _buildProfileMenuItem(
                title: 'Your History',
                onTap: () { /* TODO */ },
              ),
              const SizedBox(height: 15),
              _buildProfileMenuItem(
                title: 'Certifications Earned',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => CertificationsPage(token: widget.token)),
                  );
                },
              ),
              const SizedBox(height: 15),
              _buildProfileMenuItem(
                title: 'Settings',
                onTap: () async {
                  // --- Navigate and wait for a result ---
                  final updatedUserData = await Navigator.push<Map<String, dynamic>>(
                    context,
                    MaterialPageRoute(builder: (context) => SettingsPage(token: widget.token, userData: _userData)),
                  );
                  // If the settings page returned new data, update the UI
                  if (updatedUserData != null && mounted) {
                    setState(() {
                      _userData = updatedUserData;
                    });
                  }
                },
              ),
            ],
          ),
          CustomFabMenu(
            currentPage: 'profile',
            userData: _userData, // Use state variable
            token: widget.token,
          ),
        ],
      ),
    );
  }

  Widget _buildProfileHeader(Map<String, dynamic> userData) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 33,
            backgroundImage: AssetImage(userData['profile_picture_url'] ?? 'assets/profile_pic.png'),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  userData['name'] ?? 'User',
                  style: const TextStyle(fontFamily: 'Clash Display', fontSize: 18, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                Text(
                  userData['email'] ?? 'No email',
                  style: const TextStyle(fontSize: 14, color: Color(0xFF087E8B)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileMenuItem({required String title, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 20),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(30)),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: const TextStyle(fontFamily: 'Clash Display', fontSize: 16, fontWeight: FontWeight.w500)),
            const Icon(Icons.arrow_forward_ios, size: 16, color: Color(0xFF087E8B)),
          ],
        ),
      ),
    );
  }
}