// lib/services/auth_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../config.dart';
import '../models/user.dart';

class AuthService {
  final storage = const FlutterSecureStorage();

  // REGISTER
  Future<bool> register(String username, String email, String password) async {
    final url = Uri.parse('${Config.baseUrl}/auth/register');

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "username": username,
          "email": email,
          "password": password,
        }),
      );

      if (response.statusCode == 201) {
        return true; // Success
      } else {
        print('Register Error: ${response.body}');
        return false;
      }
    } catch (e) {
      print('Connection Error: $e');
      return false;
    }
  }

  // LOGIN
  Future<User?> login(String email, String password) async {
    final url = Uri.parse('${Config.baseUrl}/auth/login');

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"email": email, "password": password}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        // Convert JSON to User object
        final user = User.fromJson(data);

        // Save Token securely on device
        await storage.write(key: 'token', value: user.token);
        await storage.write(key: 'userId', value: user.id);
        await storage.write(key: 'email', value: email);

        // Save Username from MongoDB data
        if (data.containsKey('username')) {
          await storage.write(key: 'name', value: data['username']);
        }
        // Save Profile Image if provided by backend
        if (data.containsKey('profile_image')) {
          await storage.write(
            key: 'profile_image',
            value: data['profile_image'],
          );
        }

        return user;
      } else {
        print('Login Error: ${response.body}');
        return null;
      }
    } catch (e) {
      print('Connection Error: $e');
      return null;
    }
  }

  // LOGOUT
  Future<void> logout() async {
    await storage.delete(key: 'token');
    await storage.delete(key: 'userId');
  }

  // GET USER DETAILS
  Future<Map<String, String>?> getUserDetails() async {
    final username = await storage.read(key: 'name');
    final email = await storage.read(key: 'email');
    final imagePath = await storage.read(key: 'profile_image');

    return {
      'username': username ?? '',
      'email': email ?? '',
      'imagePath': imagePath ?? '',
    };
  }

  // UPDATE PROFILE
  Future<bool> updateProfile(
    String username,
    String email, {
    String? imagePath,
  }) async {
    final token = await storage.read(key: 'token');
    final userId = await storage.read(key: 'userId');
    if (userId == null) return false;
    final url = Uri.parse('${Config.baseUrl}/auth/update/$userId');

    try {
      var request = http.MultipartRequest('PUT', url);
      request.headers['auth-token'] = token ?? '';

      request.fields['userId'] = userId;
      request.fields['username'] = username;
      request.fields['email'] = email;

      if (imagePath != null) {
        request.files.add(
          await http.MultipartFile.fromPath('profile_image', imagePath),
        );
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        // Parse the response to ensure we have the latest data from the server
        final data = jsonDecode(response.body);

        if (data.containsKey('username')) {
          await storage.write(key: 'name', value: data['username']);
        } else {
          // Fallback: If server says OK but doesn't return name, use the input
          await storage.write(key: 'name', value: username);
        }

        if (data.containsKey('email')) {
          await storage.write(key: 'email', value: data['email']);
        } else {
          await storage.write(key: 'email', value: email);
        }

        if (data.containsKey('profile_image')) {
          await storage.write(
            key: 'profile_image',
            value: data['profile_image'],
          );
        } else if (imagePath != null) {
          await storage.write(key: 'profile_image', value: imagePath);
        }

        return true;
      } else {
        print('Update failed: ${response.body}');
        return false;
      }
    } catch (e) {
      print('Error updating profile: $e');
      return false;
    }
  }
}
