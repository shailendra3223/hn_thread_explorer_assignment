import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../domain/entities/story_entity.dart';
import '../models/story_model.dart';

abstract class ThreadRepository {
  Future<StoryEntity> fetchThread(int storyId);
}

class HnThreadRepository implements ThreadRepository {
  final http.Client _client;
  static const String _baseUrl = 'https://hn.algolia.com/api/v1/items';

  HnThreadRepository({http.Client? client})
      : _client = client ?? http.Client();

  @override
  Future<StoryEntity> fetchThread(int storyId) async {
    final uri = Uri.parse('$_baseUrl/$storyId');

    final response = await _client.get(uri).timeout(
      const Duration(seconds: 15),
      onTimeout: () => throw Exception(
          'Request timed out. Please check your connection.'),
    );
    if (response.statusCode == 200) {
      final Map<String, dynamic> json =
          jsonDecode(response.body) as Map<String, dynamic>;
      return StoryModel.fromJson(json);
    } else if (response.statusCode == 404) {
      throw Exception('Story ID not found. Please try a different ID.');
    } else {
      throw Exception(
          'API error: ${response.statusCode}. Please try again.');
    }
  }
}
