import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/wp_post.dart';
import '../models/wp_category.dart';
import '../models/wp_comment.dart';

class WpApiService {
  final String baseUrl;

  WpApiService(this.baseUrl);

  Future<List<WpPost>> fetchPosts({int? categoryId, int? perPage = 10}) async {
    String url = '$baseUrl/wp-json/wp/v2/posts?_embed';
    if (categoryId != null) {
      url += '&categories=$categoryId';
    }
    if (perPage != null) {
      url += '&per_page=$perPage';
    }

    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      List<dynamic> data = json.decode(response.body);
      return data.map((json) => WpPost.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load posts');
    }
  }

  Future<List<WpCategory>> fetchCategories() async {
    final response = await http.get(
      Uri.parse('$baseUrl/wp-json/wp/v2/categories'),
    );
    if (response.statusCode == 200) {
      List<dynamic> data = json.decode(response.body);
      return data.map((json) => WpCategory.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load categories');
    }
  }

  Future<WpPost> fetchPost(int id) async {
    final response = await http.get(
      Uri.parse('$baseUrl/wp-json/wp/v2/posts/$id?_embed'),
    );
    if (response.statusCode == 200) {
      return WpPost.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to load post');
    }
  }

  Future<List<WpComment>> fetchComments(int postId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/wp-json/wp/v2/comments?post=$postId'),
    );
    if (response.statusCode == 200) {
      List<dynamic> data = json.decode(response.body);
      return data.map((json) => WpComment.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load comments');
    }
  }

  Future<void> postComment({
    required int postId,
    required String authorName,
    required String authorEmail,
    required String content,
    String? authorUrl,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/wp-json/wp/v2/comments'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'post': postId,
        'author_name': authorName,
        'author_email': authorEmail,
        'content': content,
        'author_url': authorUrl,
      }),
    );
    if (response.statusCode != 201) {
      throw Exception('Failed to post comment: ${response.body}');
    }
  }
}
