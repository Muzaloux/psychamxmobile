class FeedPost {
  const FeedPost({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.category,
    required this.createdAt,
    this.sourceUrl,
  });

  final String id;
  final String title;
  final String description;
  final String imageUrl;
  final String category;
  final DateTime createdAt;
  final String? sourceUrl;

  factory FeedPost.fromMap(Map<String, dynamic> map) {
    return FeedPost(
      id: map['id'] as String,
      title: (map['title'] as String?) ?? 'Untitled reflection',
      description: (map['description'] as String?) ?? '',
      imageUrl: (map['image_url'] as String?) ?? '',
      sourceUrl: map['source_url'] as String?,
      category: (map['category'] as String?) ?? 'Awareness',
      createdAt: map['created_at'] == null
          ? DateTime.now()
          : DateTime.parse(map['created_at'] as String),
    );
  }
}
