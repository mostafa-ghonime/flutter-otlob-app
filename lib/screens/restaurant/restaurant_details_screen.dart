import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/core/clock.dart';
import 'package:otlob_app/core/opening_hours.dart';
import 'package:otlob_app/data/catalog.dart';
import 'package:otlob_app/design_system/components/focus_ring.dart';
import 'package:otlob_app/design_system/tokens/motion.dart';
import 'package:otlob_app/dev/state_harness.dart';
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
import 'package:otlob_app/state/cart_providers.dart';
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
  List<String> get _tabs => <String>[
    'Popular',
    if (_frameTabs.isEmpty) ...<String>[],
    ...<String>{
      for (final item in _menu)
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

  // The basket starts empty: arriving at a restaurant is not an order, and a
  // seeded basket put two dishes in the cart that nobody chose.
  final Map<String, int> _basket = <String, int>{};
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
        OtlobSnack.message('Sharing is not part of this build.'),
      );
  }

  @override
  void dispose() {
    _scroll
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  /// This restaurant's own menu. A page never lists another kitchen's dishes.
  List<Product> get _menu => Catalog.menuFor(widget.restaurant.id);

  /// The one delivery fee the app knows: the catalog's, read here and in the
  /// cart, so the bar and the summary can never quote two numbers.
  num get _deliveryFee => Catalog.deliveryFeeFor(widget.restaurant.name);

  String get _deliveryLabel => _deliveryFee == 0
      ? 'Free delivery'
      : 'Delivery ${formatEgp(_deliveryFee)}';

  /// What the selected tab shows: everything under Popular, one category
  /// under any other tab.
  List<Product> get _visibleMenu {
    final tab = _tabs[_tabIndex];
    if (tab == 'Popular') {
      return _menu;
    }
    return _menu
        .where((item) => item.category.toLowerCase() == tab.toLowerCase())
        .toList();
  }

  num get _subtotal {
    return _basket.entries.fold<num>(0, (sum, entry) {
      final product = _menu.firstWhere((item) => item.id == entry.key);
      return sum + product.price * entry.value;
    });
  }

  int get _itemCount =>
      _basket.values.fold<int>(0, (sum, value) => sum + value);

  /// Returns false on purpose: this page builds its own basket before anything
  /// reaches the cart, so nothing should fly to the cart in the bar. The card
  /// still answers the tap; it just has nowhere true to throw the dish yet.
  Future<bool> _add(Product product) async {
    setState(() => _basket[product.id] = (_basket[product.id] ?? 0) + 1);
    // The confirmation floats above the cart bar rather than over it, so the
    // View Cart button under it stays reachable while the snack is up.
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(OtlobSnack.message('${product.name} added to your order'));
    return false;
  }

  /// The row opens the dish's page, where its options live.
  void _openDish(Product product) {
    unawaited(context.push(AppRoutes.productPath(product.id)));
  }

  Future<void> _viewCart() async {
    // Everything in this basket is from this one restaurant, so the whole set
    // goes in or none of it does: a half-committed basket would be a cart that
    // no longer matches what the person picked.
    final cart = ref.read(cartProvider);
    final products = <(Product, int)>[
      for (final entry in _basket.entries)
        (_menu.firstWhere((item) => item.id == entry.key), entry.value),
    ];
    final blocked = products.any((entry) => !cart.holds(entry.$1));
    if (blocked) {
      final current = cart.vendor;
      final startNew = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: AppColors.surface,
          title: const Text('Start a new cart?', style: AppTextStyles.section),
          content: Text(
            'Your cart is from $current. Starting a new cart with this '
            'restaurant will clear it.',
            style: AppTextStyles.bodyMuted,
          ),
          actions: <Widget>[
            FocusHalo(
              radius: 10,
              child: TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Keep my cart'),
              ),
            ),
            FocusHalo(
              radius: 10,
              child: TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('Start new cart'),
              ),
            ),
          ],
        ),
      );
      if (startNew != true || !mounted) {
        return;
      }
      for (final (product, quantity) in products) {
        cart.add(product, quantity: quantity, replaceVendor: true);
      }
    } else {
      for (final (product, quantity) in products) {
        cart.add(product, quantity: quantity);
      }
    }
    setState(_basket.clear);
    unawaited(context.push(AppRoutes.cart));
  }

  @override
  Widget build(BuildContext context) {
    final restaurant = widget.restaurant;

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
                                        const SizedBox(width: 8),
                                        RatingBadge(
                                          rating: restaurant.rating,
                                          reviews: restaurant.reviews,
                                        ),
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
                          FactChip(
                            icon: Icons.shopping_basket_outlined,
                            text: 'Min. EGP ${restaurant.minimumOrder}',
                          ),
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
                        itemCount: _tabs.length,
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
                                borderRadius: BorderRadius.circular(30),
                                border: Border.all(
                                  color: selected
                                      ? AppColors.primary
                                      : AppColors.line,
                                ),
                              ),
                              child: Text(
                                _tabs[index],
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
                        title: _tabs[_tabIndex] == 'Popular'
                            ? 'Popular Items'
                            : _tabs[_tabIndex],
                        subtitle:
                            '${_visibleMenu.length} '
                            '${_visibleMenu.length == 1 ? 'dish' : 'dishes'}',
                      ),
                      const SizedBox(height: 10),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                sliver: SliverList.builder(
                  itemCount: _visibleMenu.length,
                  itemBuilder: (context, i) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    // Menu rows arrive on the app's 55ms step. Row 160.
                    child: FadeSlideIn(
                      key: ValueKey<String>(
                        '${_tabs[_tabIndex]}-${_visibleMenu[i].id}',
                      ),
                      delay: AppMotion.staggerAt(i),
                      child: MenuRow(
                        product: _visibleMenu[i],
                        quantity: _basket[_visibleMenu[i].id] ?? 0,
                        onAdd: () => _add(_visibleMenu[i]),
                        onOpen: () => _openDish(_visibleMenu[i]),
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
      bottomNavigationBar: _itemCount == 0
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
                    borderRadius: BorderRadius.circular(20),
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
                                'Your cart',
                                maxLines: 1,
                                style: AppTextStyles.cardTitle.copyWith(
                                  color: Colors.white,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '$_itemCount ${_itemCount == 1 ? 'item' : 'items'}',
                                maxLines: 1,
                                style: AppTextStyles.meta.copyWith(
                                  color: Colors.white.withValues(alpha: 0.7),
                                  fontSize: 11.5,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Text(
                                formatEgp(_subtotal),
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
                              '$_deliveryLabel · Total '
                              '${formatEgp(_subtotal + _deliveryFee)}',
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
