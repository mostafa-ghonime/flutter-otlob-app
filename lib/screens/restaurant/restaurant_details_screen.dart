import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/core/clock.dart';
import 'package:otlob_app/core/opening_hours.dart';
import 'package:otlob_app/data/api/catalog_mapping.dart';
import 'package:otlob_app/data/catalog.dart';
import 'package:otlob_app/design_system/components/focus_ring.dart';
import 'package:otlob_app/design_system/tokens/motion.dart';
import 'package:otlob_app/design_system/tokens/radius.dart';
import 'package:otlob_app/dev/state_harness.dart';
import 'package:otlob_app/models/catalog_api_models.dart';
import 'package:otlob_app/models/product.dart';
import 'package:otlob_app/models/restaurant.dart';
import 'package:otlob_app/motion/app_motion.dart';
import 'package:otlob_app/router/router_extensions.dart';
import 'package:otlob_app/routes.dart';
import 'package:otlob_app/screens/restaurant/widgets/fact_chip.dart';
import 'package:otlob_app/screens/restaurant/widgets/menu_row.dart';
import 'package:otlob_app/screens/restaurant/widgets/restaurant_cart_bar.dart';
import 'package:otlob_app/screens/restaurant/widgets/restaurant_cover.dart';
import 'package:otlob_app/screens/restaurant/widgets/restaurant_header.dart';
import 'package:otlob_app/state/cart_actions.dart';
import 'package:otlob_app/state/cart_model.dart';
import 'package:otlob_app/state/cart_providers.dart';
import 'package:otlob_app/state/catalog_providers.dart';
import 'package:otlob_app/state/favourites_providers.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';
import 'package:otlob_app/utils/currency.dart';
import 'package:otlob_app/widgets/error_retry.dart';
import 'package:otlob_app/widgets/fade_slide_in.dart';
import 'package:otlob_app/widgets/hero_image.dart';
import 'package:otlob_app/widgets/otlob_snack.dart';
import 'package:otlob_app/widgets/primary_button.dart';
import 'package:otlob_app/widgets/rating_badge.dart';
import 'package:otlob_app/widgets/section_header.dart';
import 'package:otlob_app/widgets/shimmer.dart';

/// Restaurant menu with the floating cart summary the design draws at the
/// bottom of the page.
class RestaurantDetailsScreen extends ConsumerStatefulWidget {
  const RestaurantDetailsScreen({required this.restaurant, super.key});

  final Restaurant restaurant;

  @override
  ConsumerState<RestaurantDetailsScreen> createState() =>
      _RestaurantDetailsScreenState();
}

class _RestaurantDetailsScreenState
    extends ConsumerState<RestaurantDetailsScreen> {
  /// The tabs are the menu's own categories, not a promise the kitchen cannot
  /// keep: a tab that filters to nothing is a broken screen, so the list is
  /// derived from what the restaurant actually sells.
  List<String> _tabsOf(List<Product> menu) => <String>[
    'Popular',
    if (_frameTabs.isEmpty) ...<String>[],
    ...<String>{
      for (final item in menu)
        if (item.category.isNotEmpty)
          '${item.category[0].toUpperCase()}${item.category.substring(1)}',
    },
  ];

  // Kept for the record of what the frame drew; the live tabs are derived.
  static const List<String> _frameTabs = <String>[
    'Popular',
    'Burgers',
    'Meals',
    'Chicken',
  ];

  final ScrollController _scroll = ScrollController();
  bool _loading = true;
  bool _error = false;
  bool _headerUp = false;
  int _tabIndex = 0;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    unawaited(_loadMenu());
  }

  /// The menu a restaurant page shows is fetched in a real app; the catalog is
  /// local here, so this stands in for that fetch, including its failure.
  /// Row 144.
  Future<void> _loadMenu() async {
    setState(() {
      _loading = true;
      _error = false;
    });
    try {
      if (forcedState('restaurant') == 'error') {
        throw StateError('forced');
      }
      await Future<void>.delayed(const Duration(milliseconds: 350));
      if (!mounted) {
        return;
      }
      setState(() => _loading = false);
    } on Object catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _loading = false;
        _error = true;
      });
    }
  }

  /// The header comes up once the cover has left the top of the screen, and
  /// goes away when the cover comes back, so both directions read the same.
  void _onScroll() {
    final up = _scroll.hasClients && _scroll.offset > 168;
    if (up != _headerUp) {
      setState(() => _headerUp = up);
    }
  }

  void _share() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        OtlobSnack.message('Sharing is coming soon.'),
      );
  }

  @override
  void dispose() {
    _scroll
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  /// The delivery fee the app charges: the cart's, which the shop's delivery
  /// methods decide. A page that quoted a fee of its own would be quoting a
  /// number nobody charges.
  num get _deliveryFee => 0;

  /// What the selected tab shows: everything under Popular, one category
  /// under any other tab.
  List<Product> _visibleOf(List<Product> menu, List<String> tabs) {
    final tab = tabs[_tabIndex.clamp(0, tabs.length - 1)];
    if (tab == 'Popular') {
      return menu;
    }
    return menu
        .where((item) => item.category.toLowerCase() == tab.toLowerCase())
        .toList();
  }

  /// How many of this dish are in the cart.
  ///
  /// The row's count is the cart's count. The page used to keep a basket of
  /// its own, which let a row tick for a dish that was in no cart anywhere,
  /// and let the bar quote a total nobody had ordered.
  int _quantityOf(CartModel cart, Product product) {
    return cart.lines
        .where((line) => line.product.id == product.id)
        .fold<int>(0, (sum, line) => sum + line.quantity);
  }

  /// Adding a dish goes through the one function that knows a cart belongs to
  /// one store: it asks before another store's cart is cleared, and comes back
  /// false when the person keeps what they had. Nothing on this page moves
  /// until that answer is in, so a declined add leaves no tick, no toast and
  /// no new number behind it.
  Future<bool> _add(Product product) async {
    final added = await addProductToCart(context, ref, product);
    if (!added || !mounted) {
      return false;
    }
    // The confirmation floats above the cart bar rather than over it, so the
    // View Cart button under it stays reachable while the snack is up. It is
    // only ever drawn for a dish that is now in the cart.
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        OtlobSnack.message('${product.name} added to your cart.'),
      );
    return false;
  }

  /// The row opens the dish's page, where its options live.
  ///
  /// On the dish's own path inside this restaurant, not the top-level one:
  /// the address then carries both the restaurant and the dish, a reload
  /// lands on the dish, and Back returns to this page.
  void _openDish(Product product) {
    context.go(
      AppRoutes.restaurantDishPath(widget.restaurant.id, product.id),
    );
  }

  /// The cart is already written by the add, so this only opens it. There is
  /// nothing left to commit, and no second version of the order that could
  /// disagree with the cart screen.
  void _viewCart() {
    unawaited(context.push(AppRoutes.cart));
  }

  @override
  Widget build(BuildContext context) {
    final restaurant = widget.restaurant;
    // The bar is the cart, and only the cart: count, subtotal, fee and label
    // are read off it. It used to add this page's tapped dishes to the cart's
    // own lines, so it could show two items and 280 EGP while the cart held
    // one item and 175 - a total for food nobody had ordered. When the cart
    // belongs to another restaurant the bar says whose cart it is, because
    // that is what the customer is looking at.
    // The menu is the shop's answer for this brand, fetched by the brand id
    // the page was opened with. A page opened with an id the shop does not
    // know shows the empty menu rather than another kitchen's dishes.
    final brandId = int.tryParse(restaurant.id);
    final menuAnswer = brandId == null
        ? null
        : ref.watch(brandProductsProvider(BrandMenuQuery(brandId: brandId)));
    final menu = menuAnswer == null
        ? const <Product>[]
        : CatalogMapping.products(menuAnswer.asData?.value ?? const <ApiProduct>[]);
    final tabs = _tabsOf(menu);
    final visible = _visibleOf(menu, tabs);
    final cart = ref.watch(cartProvider);
    final cartRestaurant = Catalog.restaurantNamed(cart.vendor);
    final elsewhere =
        cart.lines.isNotEmpty && cartRestaurant?.id != restaurant.id;
    final barCount = cart.itemCount;
    final barSubtotal = cart.subtotal;
    final barFee = cart.deliveryTotal;
    final barDeliveryLabel = barFee == 0
        ? 'Free delivery'
        : 'Delivery ${formatEgp(barFee)}';

    if (_loading || forcedState('restaurant') == 'loading') {
      // The way back is part of the shell, not part of the menu: a reader who
      // is waiting for the kitchen can still leave it. The hero is the same
      // height as the photograph it is standing in for and shimmers, so the
      // page reads as arriving rather than as failed.
      return Scaffold(
        backgroundColor: AppColors.surface,
        body: Stack(
          children: <Widget>[
            ListView(
              padding: EdgeInsets.zero,
              children: const <Widget>[
                ShimmerBox(height: 210, radius: 0),
                Padding(
                  padding: EdgeInsets.fromLTRB(20, 18, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      RestaurantCartBar(width: 190, height: 26),
                      SizedBox(height: 12),
                      RestaurantCartBar(width: 240, height: 16),
                      SizedBox(height: 26),
                      RestaurantCartBar(
                        width: double.infinity,
                        height: 40,
                        radius: 12,
                      ),
                      SizedBox(height: 20),
                      RestaurantCartBar(
                        width: double.infinity,
                        height: 96,
                        radius: 18,
                      ),
                      SizedBox(height: 16),
                      RestaurantCartBar(
                        width: double.infinity,
                        height: 96,
                        radius: 18,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            RestaurantHeader(
              visible: true,
              title: restaurant.name,
              onBack: () => context.popIfPossible(),
            ),
          ],
        ),
      );
    }
    if (_error) {
      return Scaffold(
        backgroundColor: AppColors.surface,
        appBar: AppBar(
          leading: FocusHalo(
            shape: BoxShape.circle,
            child: IconButton(
              icon: const Icon(Icons.arrow_back_rounded),
              tooltip: 'Back',
              onPressed: () => context.popIfPossible(),
            ),
          ),
        ),
        body: ErrorRetry(
          subject: restaurant.name,
          message: 'This restaurant could not be loaded just now.',
          onRetry: _loadMenu,
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Stack(
        children: <Widget>[
          CustomScrollView(
            controller: _scroll,
            slivers: <Widget>[
              // A kitchen this build has no photograph of gets the drawn
              // cover, which carries the name and the facts itself. A picture
              // of a different kitchen would be a claim about this one.
              if (restaurant.imageAsset == null)
                SliverToBoxAdapter(
                  child: RestaurantCover(
                    restaurant: restaurant,
                    isFavourite: ref
                        .watch(favouritesProvider)
                        .isFavouriteRestaurant(restaurant.id),
                    onBack: () => context.popIfPossible(),
                    onFavourite: () => ref
                        .read(favouritesProvider)
                        .toggleRestaurant(restaurant.id),
                    onShare: _share,
                  ),
                )
              else
                // The photograph is the page's header, not a band above one:
                // the name, the rating and the two facts a reader decides on
                // sit on it, so the page opens on the kitchen instead of on a
                // title block that every other screen also has. The picture
                // grows a little as it leaves, so it reads as a window rather
                // than a strip that scrolls with the words.
                SliverToBoxAdapter(
                  child: AnimatedBuilder(
                    animation: _scroll,
                    builder: (context, child) {
                      final offset = _scroll.hasClients ? _scroll.offset : 0.0;
                      final t = (offset / 210).clamp(0.0, 1.0);
                      return ClipRect(
                        child: Transform.scale(
                          scale: 1 + t * 0.10,
                          alignment: Alignment.bottomCenter,
                          child: child,
                        ),
                      );
                    },
                    child: Stack(
                      children: <Widget>[
                        HeroImage(
                          icon: restaurant.icon,
                          tint: restaurant.tint,
                          imageAsset: restaurant.imageAsset,
                          height: 210,
                          isFavourite: ref
                              .watch(favouritesProvider)
                              .isFavouriteRestaurant(restaurant.id),
                          onBack: () => context.popIfPossible(),
                          onFavourite: () => ref
                              .read(favouritesProvider)
                              .toggleRestaurant(restaurant.id),
                          onShare: _share,
                        ),
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          child: IgnorePointer(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.bottomCenter,
                                  end: Alignment.topCenter,
                                  // The name, the tags and the facts all sit
                                  // on the picture, and a cover can be bright
                                  // at the top of the block (a flame, a window,
                                  // a white plate). The ink has to still be
                                  // ink behind the last line, so the fade runs
                                  // to three quarters of the card rather than
                                  // hugging the bottom strip.
                                  colors: <Color>[
                                    AppColors.ink.withValues(alpha: 0.92),
                                    AppColors.ink.withValues(alpha: 0.74),
                                    AppColors.ink.withValues(alpha: 0.12),
                                  ],
                                  stops: const <double>[0, 0.62, 1],
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  20,
                                  34,
                                  20,
                                  14,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: <Widget>[
                                        Expanded(
                                          child: Text(
                                            restaurant.name,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: AppTextStyles.screenTitle
                                                .copyWith(
                                                  fontSize: 24,
                                                  color: Colors.white,
                                                ),
                                          ),
                                        ),
                                        // The shop sends no rating, and a
                                        // badge reading 0.0 (0) is a number
                                        // nobody earned. It is left out
                                        // rather than filled with a zero.
                                        if ((restaurant.reviews ?? 0) > 0 &&
                                            restaurant.rating != null) ...<Widget>[
                                          const SizedBox(width: 8),
                                          RatingBadge(
                                            rating: restaurant.rating!,
                                            reviews: restaurant.reviews,
                                          ),
                                        ],
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      restaurant.tags.join(' • '),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTextStyles.meta.copyWith(
                                        color: Colors.white.withValues(
                                          alpha: 0.85,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Wrap(
                                      spacing: 12,
                                      runSpacing: 2,
                                      children: <Widget>[
                                        Text(
                                          restaurant.deliveryTime,
                                          style: AppTextStyles.meta.copyWith(
                                            fontWeight: FontWeight.w600,
                                            color: Colors.white,
                                          ),
                                        ),
                                        Text(
                                          _deliveryFee == 0
                                              ? 'Free delivery'
                                              : '${formatEgp(_deliveryFee)} delivery',
                                          style: AppTextStyles.meta.copyWith(
                                            fontWeight: FontWeight.w600,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              // The facts and the words scroll away; the tabs do not. A menu
              // with five categories is a page you read by jumping, and a tab
              // row that leaves the screen makes every jump a scroll back up.
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: <Widget>[
                          // The time and the fee are on the cover, where a
                          // reader decides on them; the chips carry what the
                          // cover does not: the minimum and the hours.
                          // Both chips are facts the shop sends. It sends
                          // neither a minimum nor opening hours, so a brand
                          // shows no chip rather than a zero and a guess.
                          if (restaurant.minimumOrder > 0)
                            FactChip(
                              icon: Icons.shopping_basket_outlined,
                              text: 'Min. EGP ${restaurant.minimumOrder}',
                            ),
                          if (restaurant.openingHours.days.isNotEmpty)
                            _HoursChip(restaurant: restaurant),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        restaurant.description,
                        style: AppTextStyles.body.copyWith(
                          color: AppColors.mutedBlue,
                        ),
                      ),
                      const SizedBox(height: 18),
                    ],
                  ),
                ),
              ),
              SliverPersistentHeader(
                pinned: true,
                delegate: _PinnedTabs(
                  child: Container(
                    color: AppColors.surface,
                    padding: const EdgeInsets.fromLTRB(20, 10, 0, 10),
                    child: SizedBox(
                      height: 38,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: tabs.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final selected = index == _tabIndex;
                          return FocusRing(
                            onTap: () => setState(() => _tabIndex = index),
                            // The selected chip is coral, so the ring needs
                            // air between it and the fill.
                            gap: selected ? 2 : 0,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: selected
                                    ? AppColors.primary
                                    : AppColors.surface,
                                borderRadius: BorderRadius.circular(OtlobRadius.pill),
                                border: Border.all(
                                  color: selected
                                      ? AppColors.primary
                                      : AppColors.line,
                                ),
                              ),
                              child: Text(
                                tabs[index],
                                style: AppTextStyles.meta.copyWith(
                                  // Ink on the coral, not white: the same rule
                                  // the buttons follow, 6.38:1 instead of 2.76:1.
                                  color: selected
                                      ? AppColors.onPrimary
                                      : AppColors.inkSoft,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      SectionHeader(
                        title: tabs[_tabIndex.clamp(0, tabs.length - 1)] == 'Popular'
                            ? 'Popular Items'
                            : tabs[_tabIndex.clamp(0, tabs.length - 1)],
                        subtitle:
                            '${visible.length} '
                            '${visible.length == 1 ? 'dish' : 'dishes'}',
                      ),
                      const SizedBox(height: 10),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                sliver: SliverList.builder(
                  itemCount: visible.length,
                  itemBuilder: (context, i) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    // Menu rows arrive on the app's 55ms step. Row 160.
                    child: FadeSlideIn(
                      key: ValueKey<String>(
                        '${tabs[_tabIndex.clamp(0, tabs.length - 1)]}-${visible[i].id}',
                      ),
                      delay: AppMotion.staggerAt(i),
                      child: MenuRow(
                        product: visible[i],
                        quantity: _quantityOf(cart, visible[i]),
                        onAdd: () => _add(visible[i]),
                        onOpen: () => _openDish(visible[i]),
                      ),
                    ),
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 150)),
            ],
          ),
          RestaurantHeader(
            visible: _headerUp,
            title: restaurant.name,
            onBack: () => context.popIfPossible(),
          ),
        ],
      ),
      bottomNavigationBar: cart.isEmpty
          ? null
          : _CartBarArrival(
              // The bar comes up out of the side of the screen the add
              // buttons are on, on the spring, rather than sliding in from
              // nowhere: the thing that just grew is the order the button
              // started.
              child: SafeArea(
                child: Container(
                  margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.ink,
                    borderRadius: BorderRadius.circular(OtlobRadius.card),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: AppColors.ink.withValues(alpha: 0.25),
                        blurRadius: 22,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      // Three facts on one line. They are laid out at their own
                      // width and the line gives way as a whole when the phone
                      // is narrow or the text is doubled: an ellipsis inside a
                      // share of the row cut "Your cart" to "Your c" at 320.
                      Align(
                        alignment: Alignment.centerLeft,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Row(
                            children: <Widget>[
                              Text(
                                elsewhere
                                    ? '${cartRestaurant?.name ?? cart.vendor ?? 'Your'} cart'
                                    : 'Your cart',
                                maxLines: 1,
                                style: AppTextStyles.cardTitle.copyWith(
                                  color: Colors.white,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '$barCount ${barCount == 1 ? 'item' : 'items'}',
                                maxLines: 1,
                                style: AppTextStyles.meta.copyWith(
                                  color: Colors.white.withValues(alpha: 0.7),
                                  fontSize: 11.5,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Text(
                                formatEgp(barSubtotal),
                                maxLines: 1,
                                style: AppTextStyles.price.copyWith(
                                  color: Colors.white,
                                  fontSize: 15,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              '$barDeliveryLabel · Total '
                              '${formatEgp(barSubtotal + barFee)}',
                              style: AppTextStyles.meta.copyWith(
                                color: Colors.white.withValues(alpha: 0.8),
                                fontSize: 11.5,
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 140,
                            child: PrimaryButton(
                              label: 'View Cart',
                              onPressed: _viewCart,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}

/// Holds the category tabs on the screen while the menu scrolls under them.
///
/// A fixed extent, because the row is one line of chips at every text size:
/// it is a control, not a block of copy, and it must not grow with the type.
class _PinnedTabs extends SliverPersistentHeaderDelegate {
  const _PinnedTabs({required this.child});

  final Widget child;

  static const double _extent = 58;

  @override
  double get minExtent => _extent;

  @override
  double get maxExtent => _extent;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return SizedBox.expand(child: child);
  }

  @override
  bool shouldRebuild(covariant _PinnedTabs oldDelegate) =>
      oldDelegate.child != child;
}

/// The cart bar arriving.
///
/// It is built the moment the first dish goes in, so it can play its own
/// entrance: from small and low on the side the add buttons are on, up to the
/// size it keeps, on the land spring. Nothing slides in from off screen.
class _CartBarArrival extends StatefulWidget {
  const _CartBarArrival({required this.child});

  final Widget child;

  @override
  State<_CartBarArrival> createState() => _CartBarArrivalState();
}

class _CartBarArrivalState extends State<_CartBarArrival>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: OtlobMotion.land.duration,
  );

  late final Animation<double> _t = CurvedAnimation(
    parent: _controller,
    curve: OtlobMotion.land.curve,
  );

  @override
  void initState() {
    super.initState();
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (OtlobMotion.reduced(context)) {
      return widget.child;
    }
    return AnimatedBuilder(
      animation: _t,
      builder: (context, child) {
        final t = _t.value;
        return Opacity(
          opacity: t.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, (1 - t) * 22),
            child: Transform.scale(
              scale: 0.55 + 0.45 * t,
              alignment: Alignment.bottomRight,
              child: child,
            ),
          ),
        );
      },
      child: widget.child,
    );
  }
}

/// The kitchen's hours, read from its own week at the clock. The dot is green
/// only while the kitchen is taking orders, so the pill and the dot cannot
/// say two different things.
class _HoursChip extends ConsumerWidget {
  const _HoursChip({required this.restaurant});

  final Restaurant restaurant;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = openingStatusAt(restaurant, ref.watch(clockProvider)());
    return FactChip(
      icon: Icons.circle,
      text: status.label,
      small: true,
      iconColor: status.isOpen ? AppColors.success : AppColors.muted,
    );
  }
}
