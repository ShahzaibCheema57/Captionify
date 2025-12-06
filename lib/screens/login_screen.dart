import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:animate_do/animate_do.dart';
import 'dart:ui'; // For the blur effect

// IMPORT YOUR HOME SCREEN
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Controllers
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  // State
  bool isSignup = false;
  bool showInputs = false;
  bool isLoading = false;

  final FirebaseAuth _auth = FirebaseAuth.instance;

  // --- LOGIC: Navigate to Home ---
  void _navigateToHome() {
    // This looks for the HomeScreen class in home_screen.dart
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => const HomeScreen()),
    );
  }

  // --- LOGIC: Handle Email/Password Auth ---
  Future<void> _handleAuth() async {
    setState(() => isLoading = true);
    try {
      if (isSignup) {
        // Create User
        UserCredential userCred = await _auth.createUserWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );

        // Send Welcome Email
        await userCred.user?.sendEmailVerification();
        _showSuccessNotification("Welcome! Verification email sent.");

      } else {
        // Login Logic
        await _auth.signInWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );
        _showSuccessNotification("Welcome back!");
      }

      // Check if login was successful, then navigate
      if (_auth.currentUser != null) {
        _navigateToHome();
      }

    } on FirebaseAuthException catch (e) {
      _showErrorNotification(e.message ?? "An error occurred");
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  // --- LOGIC: Handle Google Sign-In ---
  Future<void> _handleGoogleSignIn() async {
    setState(() => isLoading = true);
    try {
      // 1. Trigger Google Sign In flow
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();

      if (googleUser == null) {
        // User canceled the sign-in
        setState(() => isLoading = false);
        return;
      }

      // 2. Obtain the auth details
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      // 3. Create a new credential
      final OAuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // 4. Sign in to Firebase
      UserCredential userCred = await _auth.signInWithCredential(credential);

      // 5. Success Notification
      if (userCred.additionalUserInfo?.isNewUser == true) {
        _showSuccessNotification("Welcome to Captionify! Account Created.");
      } else {
        _showSuccessNotification("Welcome back, ${userCred.user?.displayName ?? 'User'}!");
      }

      // 6. Navigate to Home
      if (mounted) {
        _navigateToHome();
      }

    } catch (e) {
      _showErrorNotification("Google Sign-In Failed: $e");
      //print("Google Sign-In Error: $e");
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  // --- UI Helpers ---
  void _showSuccessNotification(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.cyanAccent),
            const SizedBox(width: 10),
            Expanded(child: Text(message, style: const TextStyle(color: Colors.white))),
          ],
        ),
        backgroundColor: const Color(0xFF3F51B5).withOpacity(0.9),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(20),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  void _showErrorNotification(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.redAccent),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1A237E), Color(0xFF006064)],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 60),
                  FadeInDown(
                    child: Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.auto_awesome, size: 50, color: Colors.white),
                    ),
                  ),
                  const SizedBox(height: 20),
                  FadeInDown(
                    delay: const Duration(milliseconds: 200),
                    child: const Text(
                      "Captionify",
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  FadeInDown(
                    delay: const Duration(milliseconds: 400),
                    child: Text(
                      "Craft viral captions with AI.",
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.white.withOpacity(0.7),
                      ),
                    ),
                  ),

                  const SizedBox(height: 60),

                  if (showInputs)
                    FadeInUp(
                      child: Column(
                        children: [
                          _buildGlassTextField(_emailController, "Email", Icons.email),
                          const SizedBox(height: 15),
                          _buildGlassTextField(_passwordController, "Password", Icons.lock, isPassword: true),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),

                  FadeInUp(
                    delay: const Duration(milliseconds: 600),
                    child: Column(
                      children: [
                        if (showInputs)
                          _buildButton(
                            text: isSignup ? "CREATE ACCOUNT" : "LOG IN",
                            color: const Color(0xFF00BCD4),
                            textColor: Colors.white,
                            onTap: _handleAuth,
                            isLoading: isLoading,
                          ),

                        if (showInputs) const SizedBox(height: 15),

                        if (!showInputs || !isSignup)
                          _buildButton(
                            text: "Signup",
                            color: Colors.white.withOpacity(0.1),
                            textColor: Colors.white,
                            onTap: () => setState(() { showInputs = true; isSignup = true; }),
                          ),

                        const SizedBox(height: 15),

                        if (!showInputs || isSignup)
                          _buildButton(
                            text: "Login",
                            color: Colors.transparent,
                            textColor: Colors.white,
                            isOutlined: true,
                            onTap: () => setState(() { showInputs = true; isSignup = false; }),
                          ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),

                  Row(
                    children: [
                      Expanded(child: Divider(color: Colors.white.withOpacity(0.2))),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Text("OR", style: TextStyle(color: Colors.white.withOpacity(0.5))),
                      ),
                      Expanded(child: Divider(color: Colors.white.withOpacity(0.2))),
                    ],
                  ),

                  const SizedBox(height: 30),

                  FadeInUp(
                    delay: const Duration(milliseconds: 800),
                    child: _buildGoogleButton(),
                  ),

                  const SizedBox(height: 40),

                  Text(
                    "By continuing, you agree to our Terms of Service\nand have read our Privacy Policy.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withOpacity(0.5),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGlassTextField(TextEditingController controller, String hint, IconData icon, {bool isPassword = false}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: TextField(
        controller: controller,
        obscureText: isPassword,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: Colors.white70),
          hintText: hint,
          hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        ),
      ),
    );
  }

  Widget _buildButton({
    required String text,
    required Color color,
    required Color textColor,
    required VoidCallback onTap,
    bool isOutlined = false,
    bool isLoading = false,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: isOutlined
          ? OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: Colors.white30),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        ),
        child: Text(text, style: TextStyle(color: textColor, fontSize: 16)),
      )
          : ElevatedButton(
        onPressed: isLoading ? null : onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
          elevation: 0,
        ),
        child: isLoading
            ? const CircularProgressIndicator(color: Colors.white)
            : Text(text, style: TextStyle(color: textColor, fontSize: 16, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildGoogleButton() {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        onPressed: _handleGoogleSignIn,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white.withOpacity(0.1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
            side: BorderSide(color: Colors.white.withOpacity(0.2)),
          ),
          elevation: 0,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.g_mobiledata, color: Colors.white, size: 32),
            const SizedBox(width: 15),
            const Text(
              "Continue with Google",
              style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}