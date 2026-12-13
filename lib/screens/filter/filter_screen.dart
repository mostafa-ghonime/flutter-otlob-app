import 'package:flutter/material.dart';

import '../../app.dart';
import '../../models/product.dart';
import '../../dev/state_harness.dart';
import '../../motion/app_motion.dart';
import '../../widgets/fade_slide_in.dart';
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
  static const List<String> _sorts = <String>[
    'Relevance',
    'Price',
    'Price',
    'A – Z',
  ];

  /// The two price pills carry their direction as an icon: the text face has no
  /// arrow glyph, so the character drew as a stub.
  static const List<IconData?> _sortIcons = <IconData?>[
    null,
    Icons.arrow_upward_rounded,
    Icons.arrow_downward_rounded,
    null,
  ];

  int _sortIndex = 0;
  String _query = '';

  @override
  void initState() {
    super.initState();
    // A search with no match, for the state captures. Row 148.
    if (forcedState('filter') == 'noresults') {
      _query = 'saffron tonic';
    }
  }

  List<Product> get _results {
    final String query = _query.trim().toLowerCase();
    final List<Product> filtered = widget.products
        .where(
          (Product product) =>
              query.isEmpty ||
              product.name.toLowerCase().contains(query) ||
              product.brand.toLowerCase().contains(query),
        )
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
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(64),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
            child: Row(
              children: <Widget>[
                Semantics(
                  button: true,
                  label: 'Back',
                  child: GestureDetector(
                    onTap: () => Navigator.of(context).maybePop(),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.line),
                      ),
                      child: const Icon(
                        Icons.chevron_left_rounded,
                        size: 24,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Text(
                  widget.title,
                  style: AppTextStyles.section.copyWith(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(10, 6, 10, 26),
        children: <Widget>[
          SearchField(
            // The filter frame crops do not reach this field, so it follows the
            // home field: radius 16, no hairline. Row 142.
            radius: 16,
            showBorder: false,
            hint: 'Search products...',
            badgeCount: _sortIndex == 0 ? 0 : 1,
            onChanged: (String value) => setState(() => _query = value),
          ),
          const SizedBox(height: 14),
          FilterPillBar(
            options: _sorts,
            icons: _sortIcons,
            selectedIndex: _sortIndex,
            scrollable: true,
            onSelected: (int index) => setState(() => _sortIndex = index),
          ),
          const SizedBox(height: 16),
          Text(
            '${results.length} ${results.length == 1 ? 'item' : 'items'}',
            style: AppTextStyles.meta.copyWith(color: AppColors.muted),
          ),
          const SizedBox(height: 12),
          if (results.isEmpty)
            EmptyState(
              icon: Icons.search_off_rounded,
              title: 'No products found',
              message:
                  'Nothing in ${widget.title} matches your search. Try a different word.',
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
                mainAxisSpacing: 17,
                crossAxisSpacing: 18,
                childAspectRatio: 0.70,
              ),
              itemBuilder: (BuildContext context, int index) {
                final Product product = results[index];
                // Cards arrive on the app's 55ms step. Row 157.
                return FadeSlideIn(
                  delay: AppMotion.staggerAt(index),
                  child: ProductCard(
                    product: product,
                    insetImage: true,
                    onTap: () => Navigator.of(context).push(
                      fadeThroughRoute<void>(
                        builder: (BuildContext context) =>
                            ProductDetailsScreen(product: product),
                      ),
                    ),
                    onAdd: () => _addToCart(product),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
