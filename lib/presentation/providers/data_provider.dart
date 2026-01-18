import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../../data/models/wp_post.dart';
import '../../data/models/wp_category.dart';
import '../../data/models/wp_comment.dart';
import '../../data/models/wc_product.dart';
import '../../data/services/wp_api_service.dart';
import '../../data/services/wc_api_service.dart';
import '../../data/repositories/wp_repository.dart';
import '../../data/repositories/wc_repository.dart';

class DataProvider with ChangeNotifier {
  late WpRepository wpRepository;
  late WcRepository wcRepository;
  late SharedPreferences _prefs;
  bool _isPrefsInit = false;

  // Hardcoded for demo, in real app use config
  final String wpBaseUrl = 'https://careandcure.co.uk/';
  final String wcBaseUrl = 'https://careandcure.co.uk/';
  final String consumerKey = 'ck_f216e3f57ea497ec2df0f8fde40578dd3a4a46a7';
  final String consumerSecret = 'cs_c7a77740c7f9b9b3863eeb20a03a0ad06ee0f815';

  DataProvider() {
    final wpApiService = WpApiService(wpBaseUrl);
    final wcApiService = WcApiService(wcBaseUrl, consumerKey, consumerSecret);
    wpRepository = WpRepository(wpApiService);
    wcRepository = WcRepository(wcApiService);
  }

  Future<void> _initPrefs() async {
    if (!_isPrefsInit) {
      _prefs = await SharedPreferences.getInstance();
      _isPrefsInit = true;
    }
  }

  Future<List<WpPost>> fetchPosts({int? categoryId, int? perPage}) async {
    await _initPrefs();
    String cacheKey = 'posts_${categoryId ?? 'all'}_${perPage ?? 'all'}';
    String? cached = _prefs.getString(cacheKey);
    if (cached != null) {
      List<dynamic> jsonList = json.decode(cached);
      List<WpPost> posts = jsonList.map((e) => WpPost.fromJson(e)).toList();
      // Update cache in background
      _updatePostsCache(categoryId, perPage, cacheKey);
      return posts;
    } else {
      List<WpPost> posts = await wpRepository.getPosts(
        categoryId: categoryId,
        perPage: perPage,
      );
      _savePostsCache(posts, cacheKey);
      return posts;
    }
  }

  void _savePostsCache(List<WpPost> posts, String cacheKey) {
    String jsonStr = json.encode(posts.map((e) => e.toJson()).toList());
    _prefs.setString(cacheKey, jsonStr);
  }

  Future<void> _updatePostsCache(
    int? categoryId,
    int? perPage,
    String cacheKey,
  ) async {
    try {
      List<WpPost> fresh = await wpRepository.getPosts(
        categoryId: categoryId,
        perPage: perPage,
      );
      _savePostsCache(fresh, cacheKey);
      notifyListeners();
    } catch (e) {
      // ignore
    }
  }

  Future<List<WpCategory>> fetchWpCategories() async {
    try {
      return await wpRepository.getCategories();
    } catch (e) {
      rethrow;
    }
  }

  Future<WpPost> fetchPost(int id) async {
    try {
      return await wpRepository.getPost(id);
    } catch (e) {
      rethrow;
    }
  }

  Future<List<WpComment>> fetchComments(int postId) async {
    try {
      return await wpRepository.getComments(postId);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> postComment({
    required int postId,
    required String authorName,
    required String authorEmail,
    required String content,
    String? authorUrl,
  }) async {
    try {
      return await wpRepository.postComment(
        postId: postId,
        authorName: authorName,
        authorEmail: authorEmail,
        content: content,
        authorUrl: authorUrl,
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<List<WcProduct>> fetchProducts({
    int? categoryId,
    String? orderBy,
    String? order,
    int? perPage,
    bool? onSale,
  }) async {
    await _initPrefs();
    String cacheKey =
        'products_${categoryId ?? 'all'}_${orderBy ?? 'default'}_${order ?? 'default'}_${perPage ?? 'all'}_${onSale ?? 'all'}';
    String? cached = _prefs.getString(cacheKey);
    if (cached != null) {
      List<dynamic> jsonList = json.decode(cached);
      List<WcProduct> products = jsonList
          .map((e) => WcProduct.fromJson(e))
          .toList();
      // Update cache in background
      _updateProductsCache(
        categoryId,
        orderBy,
        order,
        perPage,
        onSale,
        cacheKey,
      );
      return products;
    } else {
      List<WcProduct> products = await wcRepository.getProducts(
        categoryId: categoryId,
        orderBy: orderBy,
        order: order,
        perPage: perPage,
        onSale: onSale,
      );
      _saveProductsCache(products, cacheKey);
      return products;
    }
  }

  void _saveProductsCache(List<WcProduct> products, String cacheKey) {
    String jsonStr = json.encode(products.map((e) => e.toJson()).toList());
    _prefs.setString(cacheKey, jsonStr);
  }

  Future<void> _updateProductsCache(
    int? categoryId,
    String? orderBy,
    String? order,
    int? perPage,
    bool? onSale,
    String cacheKey,
  ) async {
    try {
      List<WcProduct> fresh = await wcRepository.getProducts(
        categoryId: categoryId,
        orderBy: orderBy,
        order: order,
        perPage: perPage,
        onSale: onSale,
      );
      _saveProductsCache(fresh, cacheKey);
      notifyListeners();
    } catch (e) {
      // ignore
    }
  }

  Future<WcProduct> fetchProduct(int id) async {
    try {
      return await wcRepository.getProduct(id);
    } catch (e) {
      rethrow;
    }
  }

  Future<List<WcProductCategory>> fetchWcCategories() async {
    try {
      return await wcRepository.getCategories();
    } catch (e) {
      rethrow;
    }
  }
}
