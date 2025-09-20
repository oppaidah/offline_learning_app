import 'package:flutter/material.dart';
import '../../data/repositories/auth_repository_impl.dart';

class SettingsPage extends StatefulWidget {
  final String token;
  final Map<String, dynamic> userData;

  const SettingsPage({
    super.key,
    required this.token,
    required this.userData,
  });

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final AuthRepositoryImpl _repo = AuthRepositoryImpl();
  late final TextEditingController _nameController;
  late String _selectedPfp;
  bool _isLoading = false;

  // A list of available profile pictures from your assets
  final List<String> _availablePfps = [
    'assets/profile_pic.png',
    'assets/pfp_2.png', // Add more asset paths here
    'assets/pfp_3.png',
    'assets/pfp_4.png',
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.userData['name']);
    _selectedPfp = widget.userData['profile_picture_url'] ?? 'assets/profile_pic.png';
  }

  Future<void> _handleSaveChanges() async {
    setState(() { _isLoading = true; });
    try {
      final updatedUser = await _repo.updateProfile(
        widget.token,
        name: _nameController.text.trim(),
        profilePictureUrl: _selectedPfp,
      );
      if (mounted) {
        // Pop the page and send the updated user data back to the profile page
        Navigator.of(context).pop(updatedUser);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceAll('Exception: ', ''))),
        );
      }
    } finally {
      if (mounted) {
        setState(() { _isLoading = false; });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F1F1),
      appBar: AppBar(
        title: const Text('Settings', style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            controller: _nameController,
            decoration: InputDecoration(
              labelText: 'Username',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          const SizedBox(height: 30),
          const Text('Choose Profile Picture', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
            ),
            itemCount: _availablePfps.length,
            itemBuilder: (context, index) {
              final pfp = _availablePfps[index];
              final isSelected = _selectedPfp == pfp;
              return GestureDetector(
                onTap: () => setState(() => _selectedPfp = pfp),
                child: CircleAvatar(
                  radius: 40,
                  backgroundImage: AssetImage(pfp),
                  child: isSelected
                      ? CircleAvatar(
                          radius: 40,
                          backgroundColor: Colors.black.withOpacity(0.5),
                          child: const Icon(Icons.check, color: Colors.white, size: 40),
                        )
                      : null,
                ),
              );
            },
          ),
          const SizedBox(height: 40),
          ElevatedButton(
            onPressed: _isLoading ? null : _handleSaveChanges,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0B3954),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
            ),
            child: _isLoading
                ? const CircularProgressIndicator(color: Colors.white)
                : const Text('Save Changes', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
          ),
        ],
      ),
    );
  }
}