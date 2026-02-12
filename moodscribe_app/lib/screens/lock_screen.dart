import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../services/biometric_service.dart';
import 'home_screen.dart';

class LockScreen extends StatefulWidget {
  const LockScreen({super.key});

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  final BiometricService _bioService = BiometricService();
  final storage = const FlutterSecureStorage();
  bool _canCheckBiometrics = false;

  // --- COLOR PALETTE ---
  bool get _isDark => Theme.of(context).brightness == Brightness.dark;
  Color get _bgColor =>
      _isDark ? const Color(0xFF0B0C15) : const Color(0xFFF4F6F9);
  Color get _surfaceColor =>
      _isDark ? const Color(0xFF1F2235) : const Color(0xFFFFFFFF);
  Color get _primaryColor => const Color(0xFFF72585);
  Color get _secondaryColor =>
      _isDark ? const Color(0xFF4CC9F0) : const Color(0xFF3A0CA3);
  Color get _headingColor =>
      _isDark ? const Color(0xFFFFFFFF) : const Color(0xFF0B0C15);
  Color get _bodyColor =>
      _isDark ? const Color(0xFFA0A0C0) : const Color(0xFF5C5E70);

  @override
  void initState() {
    super.initState();
    _checkLogic();
  }

  Future<void> _checkLogic() async {
    String? enabled = await storage.read(key: 'biometric_enabled');
    bool isEnabled = enabled == null || enabled == 'true'; // Default true

    if (!isEnabled) {
      _navigateToHome();
      return;
    }

    bool supported = await _bioService.isDeviceSupported();

    if (supported) {
      setState(() => _canCheckBiometrics = true);
      _authenticate(); // Auto-trigger
    } else {
      _navigateToHome();
    }
  }

  Future<void> _authenticate() async {
    bool authenticated = await _bioService.authenticate();
    if (authenticated) {
      _navigateToHome();
    }
  }

  void _navigateToHome() {
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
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
            Icon(Icons.lock, size: 80, color: _primaryColor),
            const SizedBox(height: 20),
            Text(
              "Diary Locked",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: _headingColor,
              ),
            ),
            const SizedBox(height: 20),

            if (_canCheckBiometrics)
              ElevatedButton.icon(
                onPressed: _authenticate,
                icon: const Icon(Icons.face),
                label: const Text(
                  "Unlock with Face ID",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 16,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              )
            else
              CircularProgressIndicator(color: _primaryColor),
          ],
        ),
      ),
    );
  }
}
