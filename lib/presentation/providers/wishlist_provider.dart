import 'package:flutter/material.dart';
import '../../data/models/wc_product.dart';

class WishlistProvider with ChangeNotifier {
  final List<WcProduct> _items = [];

  List<WcProduct> get items => _items;

  int get itemCount => _items.length;

  bool isInWishlist(int productId) {
    return _items.any((product) => product.id == productId);
  }

  void addToWishlist(WcProduct product) {
    if (!isInWishlist(product.id)) {
      _items.add(product);
      notifyListeners();
    }
  }

  void removeFromWishlist(int productId) {
    _items.removeWhere((product) => product.id == productId);
    notifyListeners();
  }

  void clearWishlist() {
    _items.clear();
    notifyListeners();
  }
}
