import 'package:flutter/material.dart';

import '../../app.dart';
import '../../models/product.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/filter_pill_bar.dart';
import '../../widgets/product_card.dart';
import '../../widgets/search_field.dart';
import '../product/product_details_screen.dart';
import '../../routes.dart';

/// One screen behind both "filter by brand" and "filter by category". The
/// design draws them twice; here they differ only by the list they receive.
class FilterScreen extends StatefulWidget {
  const FilterScreen({required this.title, required this.products, super.key});

  final String title;
  final List<Product> products;

  @override
  State<FilterScreen> createState() => _FilterScreenState();
}

class _FilterScreenState extends State<FilterScreen> {
  static const List<String> _sorts = <String>['Relevance', 'Price ↑', 'Price ↓', 'A – Z'];

  int _sortIndex = 0;
  String _query = '';

  List<Product> get _results {
    final String query = _query.trim().toLowerCase();
    final List<Product> filtered = widget.products
        .where((Product product) =>
            query.isEmpty ||
            product.name.toLowerCase().contains(query) ||
            product.brand.toLowerCase().contains(query))
        .toList();

    switch (_sortIndex) {
      case 1:
        filtered.sort((Product a, Product b) => a.price.compareTo(b.price));
      case 2:
        filtered.sort((Product a, Product b) => b.price.compareTo(a.price));
      case 3:
        filtered.sort((Product a, Product b) => a.name.compareTo(b.name));
      default:
        break;
    }
    return filtered;
  }

  void _addToCart(Product product) {
    CartScope.of(context).add(product);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('${product.name} added to cart')));
  }

  @override
  Widget build(BuildContext context) {
    final List<Product> results = _results;

    return Scaffold(
      backgroundColor: AppColors.surfaceAlt,
      appBar: AppBar(
        title: Text(widget.title),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          tooltip: 'Back',
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 6, 20, 26),
        children: <Widget>[
          SearchField(
            hint: 'Search products...',
            badgeCount: _sortIndex == 0 ? 0 : 1,
            onChanged: (String value) => setState(() => _query = value),
          ),
          const SizedBox(height: 14),
          FilterPillBar(
            options: _sorts,
            selectedIndex: _sortIndex,
            scrollable: true,
            onSelected: (int index) => setState(() => _sortIndex = index),
          ),
          const SizedBox(height: 16),
          Text(
            '${results.length} ${results.length == 1 ? 'item' : 'items'}',
            style: AppTextStyles.meta.copyWith(color: AppColors.inkSoft, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          if (results.isEmpty)
            EmptyState(
              icon: Icons.search_off_rounded,
              title: 'No products found',
              message: 'Nothing in ${widget.title} matches your search. Try a different word.',
              actionLabel: 'Clear search',
              onAction: () => setState(() => _query = ''),
            )
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: results.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.78,
              ),
              itemBuilder: (BuildContext context, int index) {
                final Product product = results[index];
                return ProductCard(
                  product: product,
                  onTap: () => Navigator.of(context).push(
                    fadeThroughRoute<void>(
                      builder: (BuildContext context) => ProductDetailsScreen(product: product),
                    ),
                  ),
                  onAdd: () => _addToCart(product),
                );
              },
            ),
        ],
      ),
    );
  }
}
