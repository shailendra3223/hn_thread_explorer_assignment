import '../../domain/entities/comment_entity.dart';

class CommentModel extends CommentEntity {
  const CommentModel({
    required super.id,
    super.author,
    super.text,
    super.createdAt,
    super.points,
    required super.children,
    super.isDeleted,
    super.isDead,
  });

  factory CommentModel.fromJson(Map<String, dynamic> json) {
    final bool deleted = json['author'] == null && json['text'] == null;
    final bool dead = json['options'] != null &&
        (json['options'] as List).any((o) => o == 'dead');

    final List<CommentModel> children = [];
    if (json['children'] != null) {
      for (final child in json['children'] as List<dynamic>) {
        if (child is Map<String, dynamic>) {
          children.add(CommentModel.fromJson(child));
        }
      }
    }

    DateTime? createdAt;
    if (json['created_at'] != null) {
      try {
        createdAt = DateTime.parse(json['created_at'] as String);
      } catch (_) {}
    }

    return CommentModel(
      id: json['id'] as int,
      author: json['author'] as String?,
      text: json['text'] as String?,
      createdAt: createdAt,
      points: json['points'] as int?,
      children: children,
      isDeleted: deleted,
      isDead: dead,
    );
  }
}
