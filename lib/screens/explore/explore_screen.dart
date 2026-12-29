import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/data/api/catalog_mapping.dart';
import 'package:otlob_app/data/api/error_copy.dart';
import 'package:otlob_app/design_system/design_system.dart';
import 'package:otlob_app/models/catalog_api_models.dart';
import 'package:otlob_app/models/category_item.dart';
import 'package:otlob_app/models/product.dart';
import 'package:otlob_app/motion/app_motion.dart';
import 'package:otlob_app/router/app_router.dart';
import 'package:otlob_app/routes.dart';
import 'package:otlob_app/state/catalog_providers.dart';
import 'package:otlob_app/state/store_providers.dart';
import 'package:otlob_app/utils/currency.dart';
import 'package:otlob_app/widgets/app_bottom_nav.dart';
import 'package:otlob_app/widgets/browse_all_button.dart';
import 'package:otlob_app/widgets/category_bento.dart';
import 'package:otlob_app/widgets/category_tile.dart';
import 'package:otlob_app/widgets/error_retry.dart';
import 'package:otlob_app/widgets/fade_slide_in.dart';
import 'package:otlob_app/widgets/page_title.dart';
import 'package:otlob_app/widgets/scene/search_empty_scene.dart';
import 'package:otlob_app/widgets/section_header.dart';
import 'package:otlob_app/widgets/shop_session_notice.dart';

/// Explore: everything the catalog holds, and one field that searches it.
///
/// The screen is two states, not two screens. Empty query: the categories and
/// the brands, in the same order the frames draw them. A query: what matches,
/// counted, with the field's own clear button, and an empty state that says
/// what was searched rather than leaving a blank page.
class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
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

  /// The order the search results are asked for in. Only the two the shop
  /// applies: its name sorts are ignored on the server.
  String? _sort;

  /// The categories and brands the shop sent, filtered by the word typed.
  ///
  /// The shop has no category or brand search of its own, and these are two
  /// short lists it already sent: matching them here is reading the answer,
  /// not filtering a catalogue in memory.
  List<CategoryItem> _categoriesFrom(List<CategoryItem> all) => _searching
      ? all.where((c) => _hits(c.name, _needle)).toList()
      : all;

  List<Brand> _brandsFrom(List<Brand> all) =>
      _searching ? all.where((b) => _hits(b.name, _needle)).toList() : all;

  void _clear() {
    _search.clear();
    setState(() => _query = '');
  }

  void _openProduct(Product product) {
    unawaited(context.push(AppRoutes.productPath(product.id)));
  }

  /// A brand opens its own menu, which is already the API's.
  void _openBrand(Brand brand) {
    final id = int.tryParse(brand.id);
    if (id != null) context.go(AppRoutes.brandPath(id));
  }

  /// A category opens the filter screen over the shop's own answer for that
  /// category, fetched at the tap rather than filtered from a page in memory.
  Future<void> _openCategory(CategoryItem category) async {
    final id = int.tryParse(category.id);
    if (id == null) return;
    final api = ref.read(catalogApiProvider);
    final found = await api.allProducts(categoryId: id);
    if (!mounted) return;
    unawaited(
      context.push(
        AppRoutes.filterCategory,
        extra: FilterArgs(
          category.name,
          CatalogMapping.products(found),
          categoryId: id,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Everything on this screen is the shop's answer: the eight categories,
    // the seven brands, and - while a word is typed - the dishes it matches.
    final categoriesAnswer = ref.watch(categoriesProvider);
    final brandsAnswer = ref.watch(brandsProvider);
    final categories = _categoriesFrom(
      (categoriesAnswer.asData?.value ?? const <ApiCategory>[])
          .map(CatalogMapping.category)
          .toList(growable: false),
    );
    final brands = _brandsFrom(
      (brandsAnswer.asData?.value ?? const <ApiBrand>[])
          .map(CatalogMapping.brand)
          .toList(growable: false),
    );
    final search = _searching
        ? ref.watch(exploreSearchProvider(ExploreQuery(search: _query.trim(), sort: _sort)))
        : null;
    final dishes = search?.asData?.value ?? const <Product>[];
    final matches = categories.length + brands.length + dishes.length;
    final loading = categoriesAnswer.isLoading || brandsAnswer.isLoading || (search?.isLoading ?? false);
    final failure = categoriesAnswer.error ?? brandsAnswer.error ?? search?.error;

    if (failure != null) {
      return SafeArea(
        bottom: false,
        child: ErrorRetry(
          subject: 'Explore',
          message: errorSentence(failure, subject: 'The catalogue'),
          onRetry: () {
            ref.invalidate(categoriesProvider);
            ref.invalidate(brandsProvider);
            if (_searching) {
              ref.invalidate(exploreSearchProvider(ExploreQuery(search: _query.trim(), sort: _sort)));
            }
          },
        ),
      );
    }

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          20,
          16,
          20,
          26 + AppBottomNav.clearance,
        ),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        children: <Widget>[
          // An editorial header: what this screen holds, in numbers, rather
          // than a line that only repeats the title.
          PageTitle(
            title: 'Explore',
            // Categories and brands are what this screen lists, so those are
            // the two numbers it can stand behind. It used to add a dish count
            // taken from the whole catalogue, which included two dishes that
            // live in cuisine categories this screen does not list - a total
            // that did not add up against the grid under it.
            subtitle: loading
                ? 'Reading the catalogue…'
                : '${categories.length} categories · ${brands.length} brands',
          ),
          if (ref.watch(shopSessionLostProvider))
            Padding(
              padding: const EdgeInsets.only(top: 14),
              child: ShopSessionNotice(
                onSignIn: () => context.go(AppRoutes.login),
              ),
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
                    categories: categories,
                    brands: brands,
                    dishes: dishes,
                    matches: matches,
                    loading: loading,
                    sort: _sort,
                    onSort: (value) => setState(() => _sort = value),
                    onClear: _clear,
                    onProduct: _openProduct,
                  )
                : _Browse(
                    key: const ValueKey<String>('browse'),
                    categories: categories,
                    brands: brands,
                    brandCounts: ref.watch(brandCountsProvider).asData?.value ?? const <int, int>{},
                    counts: ref.watch(categoryCountsProvider).asData?.value ?? const <String, int>{},
                    loading: loading,
                  ),
          ),
        ],
      ),
    );
  }
}

/// The screen with no query: the two grids, on the stagger the frames use.
class _Browse extends StatelessWidget {
  const _Browse({
    required this.categories,
    required this.brands,
    required this.brandCounts,
    required this.counts,
    required this.loading,
    super.key,
  });

  final List<CategoryItem> categories;
  final List<Brand> brands;

  /// Dishes per brand, from the shop's own count.
  final Map<int, int> brandCounts;

  /// Dishes per category id, also the shop's own count.
  final Map<String, int> counts;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const SectionHeader(title: 'Categories', eyebrow: true),
        const SizedBox(height: 12),
        // The categories are composed, not tiled: the bento gives the block a
        // shape and lets size and colour carry the grouping.
        if (loading && categories.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(child: CircularProgressIndicator()),
          )
        else
          CategoryBento(
            categories: categories,
            counts: counts,
            onTap: (category) => context.findAncestorStateOfType<_ExploreScreenState>()?._openCategory(category),
          ),
        const SizedBox(height: 24),
        // The brands get a rule and a count: they are a different kind of
        // thing from a category, and the rule is where the reader feels that.
        const Divider(height: 28, color: OtlobColors.line),
        SectionHeader(
          title: 'Brands',
          eyebrow: true,
          subtitle: '${brands.length} brands',
        ),
        const SizedBox(height: 12),
        for (int i = 0; i < brands.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: FadeSlideIn(
              delay: AppMotion.staggerAt(categories.length + i),
              child: BrandListRow(
                brand: brands[i],
                productCount: brandCounts[int.tryParse(brands[i].id)] ?? 0,
                onTap: () => context.findAncestorStateOfType<_ExploreScreenState>()?._openBrand(brands[i]),
              ),
            ),
          ),
        const SizedBox(height: 24),
        // The shop is the only source on this screen. The Around You strip
        // read from OpenStreetMap, a second source with its own failures and
        // its own status codes, so it is off the screen until the shop has
        // places to offer.
        const SizedBox(height: 16),
        // The same widget as home, so the same action never looks like two
        // different buttons on two screens a tap apart.
        BrowseAllButton(onTap: () => context.go(AppRoutes.restaurants)),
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
    required this.loading,
    required this.sort,
    required this.onSort,
    required this.onClear,
    required this.onProduct,
    super.key,
  });

  final String query;
  final List<CategoryItem> categories;
  final List<Brand> brands;
  final List<Product> dishes;
  final int matches;
  final bool loading;
  final String? sort;
  final ValueChanged<String?> onSort;
  final VoidCallback onClear;
  final ValueChanged<Product> onProduct;

  @override
  Widget build(BuildContext context) {
    if (matches == 0) {
      return SearchEmptyScene(query: query, onClear: onClear);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                loading
                    ? 'Searching for "$query"…'
                    : matches == 1
                    ? '1 result for "$query"'
                    : '$matches results for "$query"',
                style: OtlobType.meta.copyWith(color: OtlobColors.muted),
              ),
            ),
            // Only the two orders the shop applies. Its name sorts are ignored
            // on the server, and a control that does nothing is worse than none.
            PopupMenuButton<String?>(
              initialValue: sort,
              tooltip: 'Sort the results',
              onSelected: onSort,
              itemBuilder: (context) => const <PopupMenuEntry<String?>>[
                PopupMenuItem<String?>(child: Text('Menu order')),
                PopupMenuItem<String?>(
                  value: BrandMenuQuery.priceLowToHigh,
                  child: Text('Price: low to high'),
                ),
                PopupMenuItem<String?>(
                  value: BrandMenuQuery.priceHighToLow,
                  child: Text('Price: high to low'),
                ),
              ],
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Icon(Icons.swap_vert_rounded, size: 18, color: OtlobColors.muted),
                    const SizedBox(width: 4),
                    Text('Sort', style: OtlobType.meta.copyWith(color: OtlobColors.muted)),
                  ],
                ),
              ),
            ),
          ],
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
                    onTap: () => context.findAncestorStateOfType<_ExploreScreenState>()?._openCategory(categories[i]),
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
                  productCount: 0,
                  onTap: () => context.findAncestorStateOfType<_ExploreScreenState>()?._openBrand(brands[i]),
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
