import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/data_provider.dart';
import '../../data/models/wp_post.dart';

class DealsOffersPage extends StatefulWidget {
  const DealsOffersPage({super.key});

  @override
  State<DealsOffersPage> createState() => _DealsOffersPageState();
}

class _DealsOffersPageState extends State<DealsOffersPage> {
  List<WpPost> _offers = [];
  bool _isLoading = true;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _fetchOffers();
  }

  Future<void> _fetchOffers() async {
    setState(() {
      _isLoading = true;
      _error = '';
    });
    try {
      final dataProvider = Provider.of<DataProvider>(context, listen: false);
      final categories = await dataProvider.fetchWpCategories();
      final offersCategory = categories.firstWhere(
        (cat) =>
            cat.name.toLowerCase() == 'offers' ||
            cat.slug.toLowerCase() == 'offers',
        orElse: () => throw Exception('Offers category not found'),
      );
      final offers = await dataProvider.fetchPosts(
        categoryId: offersCategory.id,
      );
      setState(() {
        _offers = offers;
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
      appBar: AppBar(title: const Text('Deals & Offers')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error.isNotEmpty
          ? Center(child: Text('Error: $_error'))
          : ListView.builder(
              itemCount: _offers.length,
              itemBuilder: (context, index) {
                final offer = _offers[index];
                return Card(
                  margin: const EdgeInsets.all(8.0),
                  child: ListTile(
                    leading: offer.featuredImageUrl.isNotEmpty
                        ? Image.network(
                            offer.featuredImageUrl,
                            width: 50,
                            height: 50,
                            fit: BoxFit.cover,
                          )
                        : const Icon(Icons.image),
                    title: Text(offer.title),
                    subtitle: Text(offer.excerpt),
                    onTap: () {
                      // Navigate to detailed view or products
                    },
                  ),
                );
              },
            ),
    );
  }
}
