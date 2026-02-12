import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../config.dart';
import '../models/entry.dart';

class DiaryService {
  final storage = const FlutterSecureStorage();

  // GET ALL ENTRIES
  Future<List<Entry>> getEntries() async {
    final token = await storage.read(key: 'token');
    final userId = await storage.read(key: 'userId');
    if (token == null || userId == null) return [];
    final url = Uri.parse('${Config.baseUrl}/diary/$userId');
    try {
      final response = await http.get(
        url,
        headers: {"Content-Type": "application/json", "auth-token": token},
      );
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => Entry.fromJson(json)).toList();
      } else {
        return [];
      }
    } catch (e) {
      return [];
    }
  }

  Future<String> getUserName() async {
    final name = await storage.read(key: 'name');
    return name ?? 'Friend';
  }

  Future<bool> createEntry(
    String title,
    String content,
    String mood,
    List<String> imagePaths,
    String location,
  ) async {
    final userId = await storage.read(key: 'userId');
    final token = await storage.read(key: 'token');
    final url = Uri.parse('${Config.baseUrl}/diary/add');

    try {
      var request = http.MultipartRequest('POST', url);
      request.headers['auth-token'] = token ?? '';
      request.fields['title'] = title;
      request.fields['content'] = content;
      request.fields['mood'] = mood;
      request.fields['user'] = userId ?? '';
      request.fields['date'] = DateTime.now().toIso8601String();
      request.fields['location'] = location;

      for (String path in imagePaths) {
        request.files.add(await http.MultipartFile.fromPath('images', path));
      }

      final streamedResponse = await request.send();
      return streamedResponse.statusCode == 201;
    } catch (e) {
      print('Error creating entry: $e');
      return false;
    }
  }

  Future<bool> updateEntry(
    String id,
    String title,
    String content,
    String mood,
    List<String> newImagePaths,
    String location,
  ) async {
    final token = await storage.read(key: 'token');
    final url = Uri.parse('${Config.baseUrl}/diary/update/$id');

    try {
      var request = http.MultipartRequest('PUT', url);
      request.headers['auth-token'] = token ?? '';
      request.fields['title'] = title;
      request.fields['content'] = content;
      request.fields['mood'] = mood;
      request.fields['location'] = location;

      for (String path in newImagePaths) {
        request.files.add(await http.MultipartFile.fromPath('images', path));
      }

      final streamedResponse = await request.send();
      return streamedResponse.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  Future<bool> deleteEntry(String id) async {
    final token = await storage.read(key: 'token');
    final url = Uri.parse('${Config.baseUrl}/diary/$id');
    try {
      final response = await http.delete(
        url,
        headers: {'auth-token': token ?? ''},
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}
