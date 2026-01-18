import '../models/wp_post.dart';
import '../models/wp_category.dart';
import '../models/wp_comment.dart';
import '../services/wp_api_service.dart';

class WpRepository {
  final WpApiService apiService;

  WpRepository(this.apiService);

  Future<List<WpPost>> getPosts({int? categoryId, int? perPage}) async {
    return await apiService.fetchPosts(
      categoryId: categoryId,
      perPage: perPage,
    );
  }

  Future<List<WpCategory>> getCategories() async {
    return await apiService.fetchCategories();
  }

  Future<WpPost> getPost(int id) async {
    return await apiService.fetchPost(id);
  }

  Future<List<WpComment>> getComments(int postId) async {
    return await apiService.fetchComments(postId);
  }

  Future<void> postComment({
    required int postId,
    required String authorName,
    required String authorEmail,
    required String content,
    String? authorUrl,
  }) async {
    return await apiService.postComment(
      postId: postId,
      authorName: authorName,
      authorEmail: authorEmail,
      content: content,
      authorUrl: authorUrl,
    );
  }
}
