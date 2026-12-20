class Article {
  final String id;
  final String title;
  final String subtitle;
  final String section;
  final String sectionId;
  final String author;
  final String publishedAt;
  final String? thumbnailUrl;
  final String bodyText;
  final String webUrl;

  const Article({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.section,
    required this.sectionId,
    required this.author,
    required this.publishedAt,
    required this.thumbnailUrl,
    required this.bodyText,
    required this.webUrl,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'webTitle': title,
    'sectionName': section,
    'sectionId': sectionId,
    'webPublicationDate': publishedAt,
    'webUrl': webUrl,
    'fields': {
      'byline': author,
      'trailText': subtitle,
      'thumbnail': thumbnailUrl,
      'bodyText': bodyText,
    },
  };

  factory Article.fromJson(Map<String, dynamic> json) {
    final fields = (json['fields'] as Map<String, dynamic>?) ?? {};
    final rawTrail = (fields['trailText'] as String?) ?? '';
    final cleanSubtitle = rawTrail.replaceAll(RegExp(r'<[^>]*>'), '');

    return Article(
      id: (json['id'] as String?) ?? '',
      title: (json['webTitle'] as String?) ?? 'Untitled',
      subtitle: cleanSubtitle,
      section: (json['sectionName'] as String?) ?? 'News',
      sectionId: (json['sectionId'] as String?) ?? '',
      author: (fields['byline'] as String?) ?? 'The Guardian',
      publishedAt: (json['webPublicationDate'] as String?) ?? '',
      thumbnailUrl: fields['thumbnail'] as String?,
      bodyText: (fields['bodyText'] as String?) ?? '',
      webUrl: (json['webUrl'] as String?) ?? '',
    );
  }
}
