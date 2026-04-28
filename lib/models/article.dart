class Article {
  const Article({
    required this.id,
    required this.title,
    required this.description,
    this.subtitle,
    this.body = const [],
    this.readingTime = '3 min read',
    this.publishedAt,
    this.relatedIds = const [],
    required this.source,
    required this.url,
    required this.imageUrl,
    required this.category,
    required this.isPdf,
  });

  final String id;
  final String title;
  final String description;
  final String? subtitle;
  final List<String> body;
  final String readingTime;
  final DateTime? publishedAt;
  final List<String> relatedIds;
  final String source;
  final String url;
  final String imageUrl;
  final String category;
  final bool isPdf;

  factory Article.fromFeedPostMap(Map<String, dynamic> map) {
    final url = (map['source_url'] as String?) ?? '';
    return Article(
      id: map['id'] as String,
      title: (map['title'] as String?) ?? 'Untitled article',
      description: (map['description'] as String?) ?? '',
      subtitle: map['subtitle'] as String?,
      body: (map['body'] as List<dynamic>?)
              ?.map((item) => item.toString())
              .toList() ??
          const [],
      readingTime: (map['reading_time'] as String?) ?? '3 min read',
      publishedAt: map['created_at'] == null
          ? null
          : DateTime.parse(map['created_at'] as String),
      source:
          Uri.tryParse(url)?.host.replaceFirst('www.', '') ?? 'PSYCHAM Feed',
      url: url,
      imageUrl: (map['image_url'] as String?) ?? '',
      category: (map['category'] as String?) ?? 'Awareness',
      isPdf: url.toLowerCase().contains('.pdf'),
    );
  }
}
