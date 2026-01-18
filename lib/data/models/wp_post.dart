class WpPost {
  final int id;
  final String title;
  final String content;
  final String excerpt;
  final String featuredImageUrl;
  final List<String> categories;
  final List<String> tags;
  final String link;

  WpPost({
    required this.id,
    required this.title,
    required this.content,
    required this.excerpt,
    required this.featuredImageUrl,
    required this.categories,
    required this.tags,
    required this.link,
  });

  factory WpPost.fromJson(Map<String, dynamic> json) {
    return WpPost(
      id: json['id'],
      title: json['title']['rendered'],
      content: json['content']['rendered'],
      excerpt: json['excerpt']['rendered'],
      featuredImageUrl:
          json['_embedded']?['wp:featuredmedia']?[0]?['source_url'] ?? '',
      categories:
          (json['categories'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      tags:
          (json['tags'] as List<dynamic>?)?.map((e) => e.toString()).toList() ??
          [],
      link: json['link'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': {'rendered': title},
      'content': {'rendered': content},
      'excerpt': {'rendered': excerpt},
      'featuredImageUrl': featuredImageUrl,
      'categories': categories,
      'tags': tags,
      'link': link,
    };
  }
}
