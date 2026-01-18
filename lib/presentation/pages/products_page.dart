import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../providers/data_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/wishlist_provider.dart';
import '../../data/models/wc_product.dart';

class ProductsPage extends StatefulWidget {
  const ProductsPage({super.key});

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  List<WcProduct> _products = [];
  List<WcProductCategory> _categories = [];
  bool _isLoading = true;
  String _error = '';
  int? _selectedCategoryId;
  String _sortBy = 'date';
  bool _onSale = false;

  @override
  void initState() {
    super.initState();
    _fetchCategories();
  }

  Future<void> _fetchCategories() async {
    try {
      final dataProvider = Provider.of<DataProvider>(context, listen: false);
      final categories = await dataProvider.fetchWcCategories();
      setState(() {
        _categories = categories;
      });
      _fetchProducts();
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _fetchProducts() async {
    setState(() {
      _isLoading = true;
      _error = '';
    });
    try {
      final dataProvider = Provider.of<DataProvider>(context, listen: false);
      final products = await dataProvider.fetchProducts(
        categoryId: _selectedCategoryId,
        orderBy: _sortBy,
        onSale: _onSale,
        perPage: 100,
      );
      setState(() {
        _products = products;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Products')),
      body: Column(
        children: [
          // Filters
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: DropdownButton<int?>(
                    value: _selectedCategoryId,
                    items: [
                      const DropdownMenuItem<int?>(
                        value: null,
                        child: Text('All'),
                      ),
                      ..._categories.map((category) {
                        return DropdownMenuItem<int?>(
                          value: category.id,
                          child: Text(category.name),
                        );
                      }),
                    ],
                    onChanged: (value) {
                      setState(() {
                        _selectedCategoryId = value;
                      });
                      _fetchProducts();
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButton<String>(
                    value: _sortBy,
                    items: ['date', 'price', 'popularity'].map((String value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Text(value),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _sortBy = value!;
                      });
                      _fetchProducts();
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Checkbox(
                  value: _onSale,
                  onChanged: (value) {
                    setState(() {
                      _onSale = value!;
                    });
                    _fetchProducts();
                  },
                ),
                const Text('On Sale'),
              ],
            ),
          ),
          // Products Grid
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _error.isNotEmpty
                ? Center(child: Text('Error: $_error'))
                : GridView.builder(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.75,
                        ),
                    itemCount: _products.length,
                    itemBuilder: (context, index) {
                      final product = _products[index];
                      return Card(
                        child: Stack(
                          children: [
                            Column(
                              children: [
                                Expanded(
                                  child: CachedNetworkImage(
                                    imageUrl: product.images.isNotEmpty
                                        ? product.images[0].src
                                        : '',
                                    fit: BoxFit.cover,
                                    placeholder: (context, url) =>
                                        const CircularProgressIndicator(),
                                    errorWidget: (context, url, error) =>
                                        const Icon(Icons.image),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Column(
                                    children: [
                                      Text(
                                        product.name,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      Text('\$${product.price}'),
                                      ElevatedButton(
                                        onPressed: () {
                                          Provider.of<CartProvider>(
                                            context,
                                            listen: false,
                                          ).addToCart(product);
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            const SnackBar(
                                              content: Text('Added to cart'),
                                            ),
                                          );
                                        },
                                        child: const Text('Add to Cart'),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            Positioned(
                              top: 8,
                              right: 8,
                              child: Consumer<WishlistProvider>(
                                builder: (context, wishlist, child) {
                                  final isInWishlist = wishlist.isInWishlist(
                                    product.id,
                                  );
                                  return IconButton(
                                    icon: Icon(
                                      isInWishlist
                                          ? Icons.favorite
                                          : Icons.favorite_border,
                                      color: isInWishlist
                                          ? Colors.red
                                          : Colors.grey,
                                    ),
                                    onPressed: () {
                                      if (isInWishlist) {
                                        wishlist.removeFromWishlist(product.id);
                                      } else {
                                        wishlist.addToWishlist(product);
                                      }
                                    },
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
