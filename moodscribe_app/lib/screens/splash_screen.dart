// lib/screens/splash_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:lottie/lottie.dart';
import 'login_screen.dart';
import 'lock_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final storage = const FlutterSecureStorage();

  // --- COLOR PALETTE ---
  bool get _isDark => Theme.of(context).brightness == Brightness.dark;
  Color get _bgColor =>
      _isDark ? const Color(0xFF0B0C15) : const Color(0xFFF4F6F9);
  Color get _primaryColor => const Color(0xFFF72585);
  Color get _headingColor =>
      _isDark ? const Color(0xFFFFFFFF) : const Color(0xFF0B0C15);
  Color get _bodyColor =>
      _isDark ? const Color(0xFFA0A0C0) : const Color(0xFF5C5E70);

  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  void _checkLoginStatus() async {
    // Wait for animation
    await Future.delayed(const Duration(seconds: 3));

    String? token = await storage.read(key: 'token');

    if (!mounted) return;

    if (token != null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LockScreen()),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // --- UPDATED: LOCAL ASSET ---
            Lottie.asset(
              'assets/animations/splash.json',
              height: 250,
              errorBuilder: (context, error, stackTrace) {
                return Icon(Icons.book, size: 100, color: _primaryColor);
              },
            ),
            const SizedBox(height: 20),

            Text(
              "MoodScribe",
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: _primaryColor,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              "Your Personal AI Diary",
              style: TextStyle(fontSize: 16, color: _bodyColor),
            ),
          ],
        ),
      ),
    );
  }
}
