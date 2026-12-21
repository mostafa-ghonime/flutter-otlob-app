import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/data/catalog.dart';
import 'package:otlob_app/design_system/design_system.dart';
import 'package:otlob_app/models/category_item.dart';
import 'package:otlob_app/models/product.dart';
import 'package:otlob_app/motion/app_motion.dart';
import 'package:otlob_app/router/app_router.dart';
import 'package:otlob_app/routes.dart';
import 'package:otlob_app/utils/currency.dart';
import 'package:otlob_app/widgets/browse_all_button.dart';
import 'package:otlob_app/widgets/category_bento.dart';
import 'package:otlob_app/widgets/category_tile.dart';
import 'package:otlob_app/widgets/fade_slide_in.dart';
import 'package:otlob_app/widgets/nearby_places_section.dart';
import 'package:otlob_app/widgets/page_title.dart';
import 'package:otlob_app/widgets/primary_button.dart';
import 'package:otlob_app/widgets/section_header.dart';

/// Explore: everything the catalog holds, and one field that searches it.
///
/// The screen is two states, not two screens. Empty query: the categories and
/// the brands, in the same order the frames draw them. A query: what matches,
/// counted, with the field's own clear button, and an empty state that says
/// what was searched rather than leaving a blank page.
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final TextEditingController _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool get _searching => _query.trim().isNotEmpty;

  String get _needle => _query.trim().toLowerCase();

  /// A word starts with the query, rather than merely containing it: "latte"
  /// finds the Latte category and not the sushi platter.
  static bool _hits(String text, String needle) => text
      .toLowerCase()
      .split(RegExp('[^a-z0-9]+'))
      .any((word) => word.startsWith(needle));

  List<CategoryItem> get _categories => _searching
      ? Catalog.categories.where((c) => _hits(c.name, _needle)).toList()
      : Catalog.categories;

  List<Brand> get _brands => _searching
      ? Catalog.brands.where((b) => _hits(b.name, _needle)).toList()
      : Catalog.brands;

  /// Dishes, because a search for "latte" should reach the drink and not only
  /// the category it sits in.
  List<Product> get _dishes => _searching
      ? Catalog.products
            .where(
              (p) =>
                  _hits(p.name, _needle) ||
                  _hits(p.brand, _needle) ||
                  _hits(p.category, _needle),
            )
            .toList()
      : const <Product>[];

  int get _matches => _categories.length + _brands.length + _dishes.length;

  void _clear() {
    _search.clear();
    setState(() => _query = '');
  }

  void _openProduct(Product product) {
    unawaited(context.push(AppRoutes.productPath(product.id)));
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 26),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        children: <Widget>[
          // An editorial header: what this screen holds, in numbers, rather
          // than a line that only repeats the title.
          PageTitle(
            title: 'Explore',
            subtitle:
                '${Catalog.categories.length} categories · '
                '${Catalog.brands.length} brands · '
                '${Catalog.products.length} dishes',
          ),
          const SizedBox(height: 18),
          OtlobField(
            hint: 'Search dishes, brands, categories',
            controller: _search,
            textInputAction: TextInputAction.search,
            onChanged: (value) => setState(() => _query = value),
            onClear: _clear,
          ),
          const SizedBox(height: 20),
          AnimatedSwitcher(
            duration: OtlobMotion.base,
            switchInCurve: OtlobMotion.enter,
            switchOutCurve: OtlobMotion.exit,
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.02),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            ),
            child: _searching
                ? _Results(
                    key: const ValueKey<String>('results'),
                    query: _query.trim(),
                    categories: _categories,
                    brands: _brands,
                    dishes: _dishes,
                    matches: _matches,
                    onClear: _clear,
                    onProduct: _openProduct,
                  )
                : _Browse(
                    key: const ValueKey<String>('browse'),
                    categories: _categories,
                    brands: _brands,
                  ),
          ),
        ],
      ),
    );
  }
}

/// The screen with no query: the two grids, on the stagger the frames use.
class _Browse extends StatelessWidget {
  const _Browse({required this.categories, required this.brands, super.key});

  final List<CategoryItem> categories;
  final List<Brand> brands;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const SectionHeader(title: 'Categories', eyebrow: true),
        const SizedBox(height: 12),
        // The categories are composed, not tiled: the bento gives the block a
        // shape and lets size and colour carry the grouping.
        CategoryBento(
          categories: categories,
          onTap: (category) => context.push(
            AppRoutes.filterCategory,
            extra: FilterArgs(
              category.name,
              Catalog.productsForCategory(category.id),
            ),
          ),
        ),
        const SizedBox(height: 24),
        // The brands get a rule and a count: they are a different kind of
        // thing from a category, and the rule is where the reader feels that.
        const Divider(height: 28, color: OtlobColors.line),
        SectionHeader(
          title: 'Brands',
          eyebrow: true,
          subtitle: '${brands.length} brands in this build',
        ),
        const SizedBox(height: 12),
        for (int i = 0; i < brands.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: FadeSlideIn(
              delay: AppMotion.staggerAt(categories.length + i),
              child: BrandListRow(
                brand: brands[i],
                productCount: Catalog.productsForBrand(brands[i].name).length,
                onTap: () => context.push(
                  AppRoutes.filterCategory,
                  extra: FilterArgs(
                    brands[i].name,
                    Catalog.productsForBrand(brands[i].name),
                  ),
                ),
              ),
            ),
          ),
        const SizedBox(height: 24),
        const NearbyPlacesSection(),
        const SizedBox(height: 16),
        // The same widget as home, so the same action never looks like two
        // different buttons on two screens a tap apart.
        BrowseAllButton(onTap: () => context.push(AppRoutes.restaurants)),
      ],
    );
  }
}

/// The screen with a query: a count, the dishes that match, then the
/// categories and brands that match, or one empty state that names the query.
class _Results extends StatelessWidget {
  const _Results({
    required this.query,
    required this.categories,
    required this.brands,
    required this.dishes,
    required this.matches,
    required this.onClear,
    required this.onProduct,
    super.key,
  });

  final String query;
  final List<CategoryItem> categories;
  final List<Brand> brands;
  final List<Product> dishes;
  final int matches;
  final VoidCallback onClear;
  final ValueChanged<Product> onProduct;

  @override
  Widget build(BuildContext context) {
    if (matches == 0) {
      return _EmptyState(query: query, onClear: onClear);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          matches == 1
              ? '1 result for "$query"'
              : '$matches results for "$query"',
          style: OtlobType.meta.copyWith(color: OtlobColors.muted),
        ),
        if (dishes.isNotEmpty) ...<Widget>[
          const SizedBox(height: 16),
          const SectionHeader(title: 'Dishes', eyebrow: true),
          const SizedBox(height: 8),
          for (int i = 0; i < dishes.length; i++)
            FadeSlideIn(
              delay: AppMotion.staggerAt(i),
              child: _DishRow(
                product: dishes[i],
                onTap: () => onProduct(dishes[i]),
              ),
            ),
        ],
        if (categories.isNotEmpty) ...<Widget>[
          const SizedBox(height: 16),
          const SectionHeader(title: 'Categories', eyebrow: true),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: <Widget>[
              for (int i = 0; i < categories.length; i++)
                FadeSlideIn(
                  delay: AppMotion.staggerAt(i),
                  child: CategoryTile(
                    category: categories[i],
                    onTap: () => context.push(
                      AppRoutes.filterCategory,
                      extra: FilterArgs(
                        categories[i].name,
                        Catalog.productsForCategory(categories[i].id),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
        if (brands.isNotEmpty) ...<Widget>[
          const SizedBox(height: 16),
          const SectionHeader(title: 'Brands', eyebrow: true),
          const SizedBox(height: 8),
          for (int i = 0; i < brands.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: FadeSlideIn(
                delay: AppMotion.staggerAt(i),
                child: BrandListRow(
                  brand: brands[i],
                  productCount: Catalog.productsForBrand(brands[i].name).length,
                  onTap: () => context.push(
                    AppRoutes.filterCategory,
                    extra: FilterArgs(
                      brands[i].name,
                      Catalog.productsForBrand(brands[i].name),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ],
    );
  }
}

class _DishRow extends StatelessWidget {
  const _DishRow({required this.product, required this.onTap});

  final Product product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Row(
          children: <Widget>[
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color:
                    OtlobColors.tints[product.tint % OtlobColors.tints.length],
                borderRadius: BorderRadius.circular(OtlobRadius.chip),
              ),
              child: Icon(product.icon, size: 22, color: OtlobColors.ink),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(product.name, style: OtlobType.cardTitle),
                  Text(
                    '${product.brand} · ${product.category}',
                    style: OtlobType.meta.copyWith(color: OtlobColors.muted),
                  ),
                ],
              ),
            ),
            Text(formatEgp(product.price), style: OtlobType.price),
          ],
        ),
      ),
    );
  }
}

/// Nothing matched: say what was searched, and give the way back out.
class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.query, required this.onClear});

  final String query;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 40),
      child: Column(
        children: <Widget>[
          Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(
              color: OtlobColors.brandSoft,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.search_off_rounded,
              color: OtlobColors.brandStrong,
              size: 28,
            ),
          ),
          const SizedBox(height: 16),
          Text('Nothing matches "$query"', style: OtlobType.cardTitle),
          const SizedBox(height: 6),
          Text(
            'Try a dish, a brand, or a category.',
            style: OtlobType.meta.copyWith(color: OtlobColors.muted),
          ),
          const SizedBox(height: 20),
          PrimaryButton(
            label: 'Clear the search',
            tone: ButtonTone.soft,
            expanded: false,
            onPressed: onClear,
          ),
        ],
      ),
    );
  }
}
