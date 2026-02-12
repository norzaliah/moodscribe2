import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/auth_cubit.dart';
import '../services/theme_service.dart';
import 'login_screen.dart';
import 'edit_profile_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // --- COLOR PALETTE ---
  bool get _isSystemDark => Theme.of(context).brightness == Brightness.dark;

  Color get _bgColor =>
      _isSystemDark ? const Color(0xFF0B0C15) : const Color(0xFFF4F6F9);
  Color get _surfaceColor =>
      _isSystemDark ? const Color(0xFF1F2235) : const Color(0xFFFFFFFF);
  Color get _primaryColor => const Color(0xFFF72585);
  Color get _secondaryColor =>
      _isSystemDark ? const Color(0xFF4CC9F0) : const Color(0xFF3A0CA3);
  Color get _headingColor =>
      _isSystemDark ? const Color(0xFFFFFFFF) : const Color(0xFF0B0C15);
  Color get _bodyColor =>
      _isSystemDark ? const Color(0xFFA0A0C0) : const Color(0xFF5C5E70);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              Text(
                "Settings",
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: _headingColor,
                ),
              ),
              const SizedBox(height: 30),
              _buildProfileHeader(),
              const SizedBox(height: 30),

              // ACCOUNT SECTION
              _buildSectionHeader("Account"),
              _buildSettingsTile(
                icon: Icons.person_outline,
                title: "Profile",
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const EditProfileScreen(),
                    ),
                  );
                },
              ),
              _buildSettingsTile(
                icon: Icons.lock_outline,
                title: "Privacy & Security",
                onTap: () {},
              ),

              const SizedBox(height: 30),

              // PREFERENCES SECTION
              _buildSectionHeader("Preferences"),
              AnimatedBuilder(
                animation: ThemeService(),
                builder: (context, child) {
                  final themeService = ThemeService();
                  return Column(
                    children: [
                      _buildSwitchTile(
                        title: "Auto Theme (Light Sensor)",
                        icon: Icons.brightness_auto,
                        value: themeService.useSensor,
                        onChanged: (val) => themeService.setUseSensor(val),
                      ),
                      const SizedBox(height: 12),
                      Opacity(
                        opacity: themeService.useSensor ? 0.5 : 1.0,
                        child: IgnorePointer(
                          ignoring: themeService.useSensor,
                          child: _buildSwitchTile(
                            title: "Dark Mode",
                            icon: Icons.dark_mode_outlined,
                            value: _isSystemDark,
                            onChanged: (val) => themeService.setDarkMode(val),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),

              const SizedBox(height: 30),

              // DANGER ZONE
              _buildSectionHeader("Session"),
              _buildSettingsTile(
                icon: Icons.logout,
                title: "Log Out",
                textColor: const Color(0xFFFF453A),
                iconColor: const Color(0xFFFF453A),
                onTap: () async {
                  await context.read<AuthCubit>().logout();
                  if (mounted) {
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                      (route) => false,
                    );
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        String username = "User";
        String? email;
        String? imagePath;

        if (state is AuthLoaded) {
          username = state.username;
          email = state.email;
          imagePath = state.imagePath;
        }

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _surfaceColor,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: _primaryColor.withOpacity(0.1),
                backgroundImage: imagePath != null && imagePath.isNotEmpty
                    ? FileImage(File(imagePath))
                    : null,
                child: (imagePath == null || imagePath.isEmpty)
                    ? Icon(Icons.person, size: 30, color: _primaryColor)
                    : null,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      username,
                      style: TextStyle(
                        color: _headingColor,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (email != null)
                      Text(
                        email,
                        style: TextStyle(color: _bodyColor, fontSize: 14),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSwitchTile({
    required String title,
    required IconData icon,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: _surfaceColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: SwitchListTile(
        title: Text(
          title,
          style: TextStyle(color: _headingColor, fontWeight: FontWeight.w600),
        ),
        secondary: Icon(icon, color: _secondaryColor),
        value: value,
        activeColor: _primaryColor,
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, left: 4),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          color: _bodyColor,
          fontSize: 12,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? textColor,
    Color? iconColor,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: _surfaceColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: (iconColor ?? _secondaryColor).withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: iconColor ?? _secondaryColor, size: 20),
        ),
        title: Text(
          title,
          style: TextStyle(
            color: textColor ?? _headingColor,
            fontWeight: FontWeight.w600,
          ),
        ),
        trailing: Icon(Icons.chevron_right, color: _bodyColor),
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}
