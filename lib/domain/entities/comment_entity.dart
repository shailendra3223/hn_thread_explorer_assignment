class CommentEntity {
  final int id;
  final String? author;
  final String? text;
  final DateTime? createdAt;
  final int? points;
  final List<CommentEntity> children;
  final bool isDeleted;
  final bool isDead;

  const CommentEntity({
    required this.id,
    this.author,
    this.text,
    this.createdAt,
    this.points,
    required this.children,
    this.isDeleted = false,
    this.isDead = false,
  });

  bool get isVisible => !isDeleted && !isDead;

  int get totalDescendants {
    int count = children.length;
    for (final child in children) {
      count += child.totalDescendants;
    }
    return count;
  }
}
