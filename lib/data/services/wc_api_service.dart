import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/wc_product.dart';

class WcApiService {
  final String baseUrl;
  final String consumerKey;
  final String consumerSecret;

  WcApiService(this.baseUrl, this.consumerKey, this.consumerSecret);

  Future<List<WcProduct>> fetchProducts({
    int? categoryId,
    String? orderBy = 'date',
    String? order = 'desc',
    int? perPage = 10,
    bool? onSale,
  }) async {
    String url =
        '$baseUrl/wp-json/wc/v3/products?consumer_key=$consumerKey&consumer_secret=$consumerSecret';
    if (categoryId != null) {
      url += '&category=$categoryId';
    }
    if (orderBy != null) {
      url += '&orderby=$orderBy';
    }
    if (order != null) {
      url += '&order=$order';
    }
    if (perPage != null) {
      url += '&per_page=$perPage';
    }
    if (onSale != null && onSale) {
      url += '&on_sale=true';
    }

    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      List<dynamic> data = json.decode(response.body);
      return data.map((json) => WcProduct.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load products');
    }
  }

  Future<WcProduct> fetchProduct(int id) async {
    final response = await http.get(
      Uri.parse(
        '$baseUrl/wp-json/wc/v3/products/$id?consumer_key=$consumerKey&consumer_secret=$consumerSecret',
      ),
    );
    if (response.statusCode == 200) {
      return WcProduct.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to load product');
    }
  }

  Future<List<WcProductCategory>> fetchCategories() async {
    final response = await http.get(
      Uri.parse(
        '$baseUrl/wp-json/wc/v3/products/categories?consumer_key=$consumerKey&consumer_secret=$consumerSecret',
      ),
    );
    if (response.statusCode == 200) {
      List<dynamic> data = json.decode(response.body);
      return data.map((json) => WcProductCategory.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load categories');
    }
  }
}
