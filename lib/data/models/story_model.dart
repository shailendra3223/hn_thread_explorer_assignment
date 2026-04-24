import '../../domain/entities/story_entity.dart';
import 'comment_model.dart';

class StoryModel extends StoryEntity {
  const StoryModel({
    required super.id,
    required super.title,
    super.url,
    super.author,
    super.points,
    super.createdAt,
    required super.comments,
    required super.numComments,
  });

  factory StoryModel.fromJson(Map<String, dynamic> json) {
    final List<CommentModel> comments = [];
    if (json['children'] != null) {
      for (final child in json['children'] as List<dynamic>) {
        if (child is Map<String, dynamic>) {
          comments.add(CommentModel.fromJson(child));
        }
      }
    }

    DateTime? createdAt;
    if (json['created_at'] != null) {
      try {
        createdAt = DateTime.parse(json['created_at'] as String);
      } catch (_) {}
    }

    return StoryModel(
      id: json['id'] as int,
      title: json['title'] as String? ?? 'Untitled',
      url: json['url'] as String?,
      author: json['author'] as String?,
      points: json['points'] as int?,
      createdAt: createdAt,
      comments: comments,
      numComments: json['children'] != null
          ? (json['children'] as List).length
          : 0,
    );
  }
}
