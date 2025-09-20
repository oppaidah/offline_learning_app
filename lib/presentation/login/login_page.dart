import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:offline_learning_app/presentation/home/home_page.dart';
import 'package:offline_learning_app/presentation/login/signup_page.dart';
import 'package:offline_learning_app/presentation/widgets/custom_textfield.dart';
import 'package:offline_learning_app/data/repositories/auth_repository_impl.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  bool _isPasswordHidden = true;
  bool _rememberMe = false;
  bool _isLoading = false;

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final AuthRepositoryImpl _authRepository = AuthRepositoryImpl();

  // --- Load saved credentials when the page opens ---
  @override
  void initState() {
    super.initState();
    _loadUserCredentials();
  }

  void _loadUserCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    // Get the saved data, if it exists
    final rememberMe = prefs.getBool('rememberMe') ?? false;

    if (rememberMe) {
      final email = prefs.getString('email') ?? '';
      final password = prefs.getString('password') ?? '';
      setState(() {
        _emailController.text = email;
        _passwordController.text = password;
        _rememberMe = rememberMe;
      });
    }
  }

  // --- Functions to save or clear the credentials ---
  void _handleRememberMe() async {
    final prefs = await SharedPreferences.getInstance();
    if (_rememberMe) {
      // Save credentials if 'Remember Me' is checked
      prefs.setBool('rememberMe', true);
      prefs.setString('email', _emailController.text.trim());
      prefs.setString('password', _passwordController.text);
    } else {
      // Clear credentials if it's not checked
      prefs.setBool('rememberMe', false);
      prefs.remove('email');
      prefs.remove('password');
    }
  }

  void _handleLogin() async {
    setState(() { _isLoading = true; });
    try {
      final Map<String, dynamic> loginData = await _authRepository.loginWithEmail(
        _emailController.text.trim(),
        _passwordController.text.trim(),
      );
      
      // --- Handle saving/clearing credentials on successful login ---
      _handleRememberMe();

      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text("Login Successful!")));

        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (context) => HomePage(userData: loginData['user'], token: loginData['token']),
          ),
          (route) => false,
        );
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

  void _handleForgotPassword() async {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Forgot Password is not available yet.")),
    );
  }

  Future<void> _handleGoogleSignIn() async {
     ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Google Sign-In is not available yet.")),
    );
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
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 60),
                const Text('Login',
                    style: TextStyle(
                        fontFamily: 'Clash Display',
                        fontWeight: FontWeight.bold,
                        fontSize: 40,
                        color: Color(0xFF087E8B))),
                const SizedBox(height: 12),
                const Text('Enter your details to log in',
                    style: TextStyle(
                        fontFamily: 'Montserrat',
                        fontSize: 18,
                        color: Color(0xFF6E6E6E))),
                const SizedBox(height: 50),
                CustomTextField(
                    controller: _emailController,
                    hintText: "Enter your email",
                    prefixIcon: Icons.email_outlined),
                const SizedBox(height: 20),
                CustomTextField(
                  controller: _passwordController,
                  hintText: "Enter your password",
                  prefixIcon: Icons.lock_outline,
                  isPassword: true,
                  isVisible: !_isPasswordHidden,
                  onVisibilityToggle: () {
                    setState(() {
                      _isPasswordHidden = !_isPasswordHidden;
                    });
                  },
                ),
                const SizedBox(height: 20),
                GestureDetector(
                  onTap: _isLoading ? null : _handleLogin,
                  child: Container(
                    width: double.infinity,
                    height: 50,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                          colors: [Color(0xFF087E8B), Color(0xFF0B3954)],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Center(
                      child: _isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text('Login',
                              style: TextStyle(
                                  fontFamily: 'Montserrat',
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white)),
                    ),
                  ),
                ),
                const SizedBox(height: 15),
                Row(
                  children: [
                    Transform.scale(
                      scale: 0.8,
                      child: Switch(
                        value: _rememberMe,
                        onChanged: (value) {
                          setState(() {
                            _rememberMe = value;
                          });
                        },
                        activeTrackColor: const Color(0xFF087E8B),
                        inactiveTrackColor: Colors.grey.shade300,
                        thumbColor: MaterialStateProperty.all(Colors.white),
                      ),
                    ),
                    const Text(
                      'Remember Me',
                      style: TextStyle(
                        fontFamily: 'Montserrat',
                        fontSize: 12,
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: _handleForgotPassword,
                      child: const Text(
                        'Forgot Password?',
                        style: TextStyle(
                          fontFamily: 'Montserrat',
                          fontSize: 12,
                          color: Color(0xFF1C1C1C),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 30),
                const Text('Or',
                    style: TextStyle(
                        fontFamily: 'Montserrat',
                        fontSize: 20,
                        color: Color(0xFF6E6E6E))),
                const SizedBox(height: 30),
                GestureDetector(
                  onTap: _handleGoogleSignIn,
                  child: _socialButton(
                      iconPath: 'assets/google_logo.png',
                      label: 'Sign in with Google'),
                ),
                const SizedBox(height: 16),
                _socialButton(
                    iconPath: 'assets/apple_logo.png',
                    label: 'Sign in with Apple'),
                const SizedBox(height: 40),
                RichText(
                  text: TextSpan(
                    style: const TextStyle(
                        fontFamily: 'Montserrat',
                        fontSize: 16,
                        color: Color(0xFF6E6E6E)),
                    children: [
                      const TextSpan(text: "Don't have an account? "),
                      TextSpan(
                        text: 'Sign Up',
                        style: const TextStyle(
                            color: Color(0xFF087E8B),
                            fontWeight: FontWeight.bold),
                        recognizer: TapGestureRecognizer()
                          ..onTap = () {
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => const SignUpPage()));
                          },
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

  Widget _socialButton({required String iconPath, required String label}) {
    return Container(
      height: 58,
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(30)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(iconPath, height: 28, width: 28),
          const SizedBox(width: 16),
          Text(label,
              style: const TextStyle(
                  fontFamily: 'Montserrat',
                  fontSize: 16,
                  color: Color(0xFF34312F))),
        ],
      ),
    );
  }
}