import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import '../cubits/auth_cubit.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  bool _isLoading = false;
  File? _imageFile;
  String? _currentImagePath;

  // --- COLOR PALETTE (Matching SettingsScreen) ---
  bool get _isSystemDark => Theme.of(context).brightness == Brightness.dark;
  Color get _bgColor =>
      _isSystemDark ? const Color(0xFF0B0C15) : const Color(0xFFF4F6F9);
  Color get _surfaceColor =>
      _isSystemDark ? const Color(0xFF1F2235) : const Color(0xFFFFFFFF);
  Color get _primaryColor => const Color(0xFFF72585);
  Color get _headingColor =>
      _isSystemDark ? const Color(0xFFFFFFFF) : const Color(0xFF0B0C15);
  Color get _bodyColor =>
      _isSystemDark ? const Color(0xFFA0A0C0) : const Color(0xFF5C5E70);

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _emailController = TextEditingController();

    // Initialize with data from Cubit state
    final state = context.read<AuthCubit>().state;
    if (state is AuthLoaded) {
      _nameController.text = state.username;
      _emailController.text = state.email;
      _currentImagePath = state.imagePath;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
    }
  }

  Future<void> _saveProfile() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      String? finalImagePath;
      if (_imageFile != null) {
        // 1. Get permanent directory
        final appDir = await getApplicationDocumentsDirectory();
        // 2. Create a new filename
        final fileName = path.basename(_imageFile!.path);
        // 3. Copy the file to the permanent directory
        final savedImage = await _imageFile!.copy('${appDir.path}/$fileName');
        finalImagePath = savedImage.path;
      }

      final success = await context.read<AuthCubit>().updateProfile(
        _nameController.text.trim(),
        _emailController.text.trim(),
        imagePath: finalImagePath,
      );
      setState(() => _isLoading = false);

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile updated successfully')),
        );
        Navigator.pop(context);
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to update profile. Please try again.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: _headingColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Edit Profile",
          style: TextStyle(color: _headingColor, fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Profile Picture Section
              Center(
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundColor: _surfaceColor,
                      backgroundImage: _imageFile != null
                          ? FileImage(_imageFile!)
                          : (_currentImagePath != null &&
                                    _currentImagePath!.isNotEmpty
                                ? FileImage(File(_currentImagePath!))
                                : null),
                      child:
                          (_imageFile == null &&
                              (_currentImagePath == null ||
                                  _currentImagePath!.isEmpty))
                          ? Icon(Icons.person, size: 50, color: _bodyColor)
                          : null,
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: GestureDetector(
                        onTap: _pickImage,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: _primaryColor,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.camera_alt,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),
              _buildTextField(
                "Full Name",
                _nameController,
                Icons.person_outline,
              ),
              const SizedBox(height: 20),
              _buildTextField("Email", _emailController, Icons.email_outlined),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveProfile,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primaryColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          "Save Changes",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller,
    IconData icon,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: _bodyColor,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: _surfaceColor,
            borderRadius: BorderRadius.circular(16),
          ),
          child: TextFormField(
            controller: controller,
            style: TextStyle(color: _headingColor),
            decoration: InputDecoration(
              prefixIcon: Icon(icon, color: _bodyColor),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 15,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
