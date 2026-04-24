import 'comment_entity.dart';

class StoryEntity {
  final int id;
  final String title;
  final String? url;
  final String? author;
  final int? points;
  final DateTime? createdAt;
  final List<CommentEntity> comments;
  final int numComments;

  const StoryEntity({
    required this.id,
    required this.title,
    this.url,
    this.author,
    this.points,
    this.createdAt,
    required this.comments,
    required this.numComments,
  });
}
