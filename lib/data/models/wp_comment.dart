class WpComment {
  final int id;
  final int post;
  final String authorName;
  final String content;
  final String date;

  WpComment({
    required this.id,
    required this.post,
    required this.authorName,
    required this.content,
    required this.date,
  });

  factory WpComment.fromJson(Map<String, dynamic> json) {
    return WpComment(
      id: json['id'],
      post: json['post'],
      authorName: json['author_name'],
      content: json['content']['rendered'],
      date: json['date'],
    );
  }
}
