import '../models/wc_product.dart';
import '../services/wc_api_service.dart';

class WcRepository {
  final WcApiService apiService;

  WcRepository(this.apiService);

  Future<List<WcProduct>> getProducts({
    int? categoryId,
    String? orderBy,
    String? order,
    int? perPage,
    bool? onSale,
  }) async {
    return await apiService.fetchProducts(
      categoryId: categoryId,
      orderBy: orderBy,
      order: order,
      perPage: perPage,
      onSale: onSale,
    );
  }

  Future<WcProduct> getProduct(int id) async {
    return await apiService.fetchProduct(id);
  }

  Future<List<WcProductCategory>> getCategories() async {
    return await apiService.fetchCategories();
  }
}
