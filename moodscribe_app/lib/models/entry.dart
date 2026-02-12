// lib/models/entry.dart
import '../config.dart';

class Entry {
  final String id;
  final String title;
  final String content;
  final String mood;
  final DateTime date;
  final List<String> images;
  final String location;

  Entry({
    required this.id,
    required this.title,
    required this.content,
    required this.mood,
    required this.date,
    required this.images,
    required this.location,
  });

  factory Entry.fromJson(Map<String, dynamic> json) {
    var list = json['images'] as List? ?? [];
    List<String> imageList = list.map((i) {
      String path = i.toString();

      path = path.replaceAll('\\', '/');

      // If it's already a full http link, keep it
      if (path.startsWith('http')) {
        return path;
      }

      String baseUrl = Config.imageBaseUrl;
      if (!baseUrl.endsWith('/') && !path.startsWith('/')) {
        return "$baseUrl/$path"; // Add missing slash
      }

      return "$baseUrl$path";
    }).toList();

    return Entry(
      id: json['_id'],
      title: json['title'] ?? 'No Title',
      content: json['content'] ?? '',
      mood: json['mood'] ?? 'neutral',
      date: DateTime.parse(json['date']).toLocal(),
      images: imageList,
      location: json['location'] ?? '',
    );
  }
}
