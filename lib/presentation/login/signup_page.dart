import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import '../widgets/custom_textfield.dart';
import '../../data/repositories/auth_repository_impl.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});
  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  bool _isPasswordHidden = true;
  bool _isConfirmPasswordHidden = true;
  bool _isLoading = false;

  // --- Add a controller for the name field ---
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final AuthRepositoryImpl _authRepository = AuthRepositoryImpl();

  void _handleSignUp() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    // ---Add validation for the name field ---
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please enter your name.")));
      return;
    }
    
    
    if (password.length < 8) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Password must be at least 8 characters long.")));
      return;
    }
    if (!password.contains(RegExp(r'[A-Z]'))) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Password must contain an uppercase letter.")));
      return;
    }
    if (!password.contains(RegExp(r'[a-z]'))) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Password must contain a lowercase letter.")));
      return;
    }
    if (!password.contains(RegExp(r'[0-9]'))) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Password must contain a number.")));
      return;
    }
    if (!password.contains(RegExp(r'[!@#$%^&*]'))) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Password must contain a special character.")));
      return;
    }
    if (password != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Passwords do not match.")));
      return;
    }

    setState(() { _isLoading = true; });

    try {
      // --- Pass the name to the repository ---
      await _authRepository.signUpWithEmail(name, email, password);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Sign up successful! Please log in.")));
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString().replaceAll('Exception: ', ''))));
      }
    } finally {
      if (mounted) setState(() { _isLoading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F1F1),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Column(
              children: [
                const SizedBox(height: 60),
                const Text('Sign up', style: TextStyle(fontFamily: 'Clash Display', fontWeight: FontWeight.bold, fontSize: 40, color: Color(0xFF087E8B))),
                const SizedBox(height: 12),
                const Text('Enter your details to Sign up', style: TextStyle(fontFamily: 'Montserrat', fontSize: 18, color: Color(0xFF6E6E6E))),
                const SizedBox(height: 50),

                // --- Add the text field for the user's name ---
                CustomTextField(controller: _nameController, hintText: 'Enter your name', prefixIcon: Icons.person_outline),
                const SizedBox(height: 20),
                
                CustomTextField(controller: _emailController, hintText: 'Enter your email', prefixIcon: Icons.email_outlined),
                const SizedBox(height: 20),
                CustomTextField(
                  controller: _passwordController,
                  hintText: 'Enter your password',
                  prefixIcon: Icons.lock_outline,
                  isPassword: true,
                  isVisible: !_isPasswordHidden,
                  onVisibilityToggle: () => setState(() { _isPasswordHidden = !_isPasswordHidden; }),
                ),
                const SizedBox(height: 20),
                CustomTextField(
                  controller: _confirmPasswordController,
                  hintText: 'Confirm your password',
                  prefixIcon: Icons.lock_outline,
                  isPassword: true,
                  isVisible: !_isConfirmPasswordHidden,
                  onVisibilityToggle: () => setState(() { _isConfirmPasswordHidden = !_isConfirmPasswordHidden; }),
                ),
                const SizedBox(height: 30),
                GestureDetector(
                  onTap: _isLoading ? null : _handleSignUp,
                  child: Container(
                    width: double.infinity,
                    height: 50,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [Color(0xFF087E8B), Color(0xFF0B3954)], begin: Alignment.centerLeft, end: Alignment.centerRight),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Center(
                      child: _isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text('Sign Up', style: TextStyle(fontFamily: 'Montserrat', fontSize: 16, fontWeight: FontWeight.w500, color: Colors.white)),
                    ),
                  ),
                ),
                const SizedBox(height: 140),
                RichText(
                  text: TextSpan(
                    style: const TextStyle(fontFamily: 'Montserrat', fontSize: 16, color: Color(0xFF6E6E6E)),
                    children: [
                      const TextSpan(text: "Joined us before? "),
                      TextSpan(
                        text: 'Login',
                        style: const TextStyle(color: Color(0xFF087E8B), fontWeight: FontWeight.bold),
                        recognizer: TapGestureRecognizer()..onTap = () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
