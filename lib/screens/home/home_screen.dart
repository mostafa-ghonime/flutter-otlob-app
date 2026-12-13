import 'dart:async';

import 'package:flutter/material.dart';

import '../../dev/state_harness.dart';
import '../../app.dart';
import '../../data/catalog.dart';
import '../../models/category_item.dart';
import '../../models/saved_address.dart';
import '../../models/product.dart';
import '../../motion/app_motion.dart';
import '../../routes.dart';
import '../../services/app_services.dart';
import '../../services/auth_service.dart';
import '../../services/notification_repository.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../utils/currency.dart';
import '../../widgets/category_chip.dart';
import '../../widgets/error_retry.dart';
import '../../widgets/fade_slide_in.dart';
import '../../widgets/product_card.dart';
import '../../widgets/promo_banner.dart';
import '../../widgets/search_field.dart';
import '../../widgets/section_header.dart';
import '../filter/filter_screen.dart';
import '../product/product_details_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _loading = true;
  bool _error = false;
  String? _address;
  String _query = '';
  StreamSubscription<List<AppNotification>>? _feed;
  /// The wait for Firebase's first answer, held so the screen can let it go
  /// when it closes instead of leaving a listener behind.
  Completer<void>? _readyWait;
  void Function()? _readyListener;
  String? _uid;
  int? _unread;

  @override
  void initState() {
    super.initState();
    // The showcase has no backend, so the catalog "loads" once to exercise the
    // loading state that the design left out.
    _load();
    _loadAddress();
    if (forcedState('home') == 'noresults') {
      _query = 'saffron tonic';
    }
  }

  /// The catalog is local, so this stands in for the fetch a real menu would
  /// make, including the failure that fetch can have. Row 143.
  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = false;
    });
    try {
      if (forcedState('home') == 'error') {
        throw StateError('forced');
      }
      await Future<void>.delayed(const Duration(milliseconds: 400));
      if (!mounted) {
        return;
      }
      setState(() => _loading = false);
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _loading = false;
        _error = true;
      });
    }
  }

  /// The address on the header is the account's own, and a new account has
  /// none, so the header asks for one instead of borrowing the design's.
  /// Row 147.
  Future<void> _loadAddress() async {
    String? uid = AppServices.auth?.user?.uid;
    if (uid == null && !AppServices.ready.value) {
      // The app draws before Firebase answers, so on a cold start there is no
      // session here yet. Wait for the answer, then read the address, instead
      // of leaving a returning customer looking at "Set your location".
      final Completer<void> answered = Completer<void>();
      void onReady() {
        if (!answered.isCompleted) {
          answered.complete();
        }
      }
      _readyWait = answered;
      _readyListener = onReady;
      AppServices.ready.addListener(onReady);
      // No timeout here: a timer would outlive the screen in a test and in a
      // session that closes early. If the answer never comes the header simply
      // keeps asking for an address, which is the state a visitor sees anyway.
      await answered.future;
      _readyWait = null;
      _readyListener = null;
      AppServices.ready.removeListener(onReady);
      if (!mounted) {
        return;
      }
      uid = AppServices.auth?.user?.uid;
    }
    if (uid == null) {
      return;
    }
    try {
      final List<SavedAddress> saved =
          await AppServices.profile?.loadAddresses(uid) ?? const <SavedAddress>[];
      if (!mounted) {
        return;
      }
      setState(() => _address = saved.isEmpty ? null : saved.first.line);
    } catch (_) {
      // A missing address is a state, not an error: the header asks for one.
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The bell counts the signed-in account's unread notifications. Signed out,
    // or with no Firestore behind the app, it keeps the number the frame draws.
    final String? uid = AuthScope.maybeOf(context)?.user?.uid;
    if (uid != _uid) {
      _uid = uid;
      _watchNotifications();
    }
  }

  void _watchNotifications() {
    _feed?.cancel();
    _feed = null;
    final NotificationRepository? notifications = AppServices.notifications;
    final String? uid = _uid;
    if (notifications == null || uid == null) {
      if (_unread != null) {
        setState(() => _unread = null);
      }
      return;
    }
    _feed = notifications.watch(uid).listen((List<AppNotification> items) {
      if (!mounted) {
        return;
      }
      setState(
        () =>
            _unread = items.where((AppNotification item) => !item.read).length,
      );
    });
  }

  @override
  void dispose() {
    final void Function()? listener = _readyListener;
    if (listener != null) {
      AppServices.ready.removeListener(listener);
    }
    final Completer<void>? wait = _readyWait;
    if (wait != null && !wait.isCompleted) {
      wait.complete();
    }
    _feed?.cancel();
    super.dispose();
  }

  List<Product> get _visibleProducts {
    if (_query.trim().isEmpty) {
      return Catalog.products.take(6).toList(growable: false);
    }
    final String query = _query.toLowerCase();
    return Catalog.products
        .where(
          (Product product) =>
              product.name.toLowerCase().contains(query) ||
              product.brand.toLowerCase().contains(query),
        )
        .toList(growable: false);
  }

  void _openProduct(Product product) {
    Navigator.of(context).push(
      fadeThroughRoute<void>(
        builder: (BuildContext context) =>
            ProductDetailsScreen(product: product),
      ),
    );
  }

  /// Home's cards carry the category chip, the way the frame labels them.
  String _categoryLabel(Product product) {
    for (final CategoryItem category in Catalog.categories) {
      if (category.id == product.category) {
        return category.name;
      }
    }
    return product.brand;
  }

  void _addToCart(Product product) {
    CartScope.of(context).add(product);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('${product.name} added to cart')));
  }

  void _openFilter({CategoryItem? category, Brand? brand}) {
    Navigator.of(context).push(
      fadeThroughRoute<void>(
        builder: (BuildContext context) => FilterScreen(
          title: category?.name ?? brand?.name ?? 'All items',
          products: category != null
              ? Catalog.productsForCategory(category.id)
              : brand != null
              ? Catalog.productsForBrand(brand.name)
              : Catalog.products,
        ),
      ),
    );
  }

  /// One staggered slot: the header arrives first, then the search, then the
  /// banner, then each section in reading order.
  Widget _slot(int index, Widget child) {
    return FadeSlideIn(delay: AppMotion.staggerAt(index), child: child);
  }

  @override
  Widget build(BuildContext context) {

    final List<Product> products = _visibleProducts;

    // The greeting is the signed-in account when there is one, so the home
    // screen and the profile never name two different people.
    final AuthService? auth = AuthScope.maybeOf(context);
    final String? signedIn = auth?.user?.displayName?.trim();
    // Signed out, the screen greets nobody by name: a visitor is not the demo
    // account, and the address row shows no address it cannot vouch for.
    // Row 145.
    final String? firstName = (signedIn != null && signedIn.isNotEmpty)
        ? signedIn.split(' ').first
        : null;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 26),
        children: <Widget>[
          _slot(
            0,
            Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Text(
                            greetingFor(DateTime.now()),
                            style: AppTextStyles.meta.copyWith(
                              color: AppColors.mutedBlue,
                            ),
                          ),
                          const SizedBox(width: 5),
                          const Icon(
                            Icons.waving_hand_rounded,
                            size: 14,
                            color: Color(0xFFF5A524),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      if (firstName != null)
                        Text(
                          firstName,
                          // The frame sets the name at 28: its glyph box runs
                          // 28 tall where the build's ran 20. Row 142.
                          style: AppTextStyles.display.copyWith(fontSize: 28),
                        )
                      else
                        GestureDetector(
                          onTap: () =>
                              Navigator.of(context).pushNamed(AppRoutes.login),
                          child: Text(
                            'Sign in to order',
                            style: AppTextStyles.display.copyWith(
                              fontSize: 24,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                _BellButton(
                  count: _unread ?? 0,
                  onTap: () =>
                      Navigator.of(context).pushNamed(AppRoutes.notifications),
                ),
              ],
            ),
          ),
          // Frame gaps measured off the crop: the name block to the address pill
          // is 14. Row 142.
          const SizedBox(height: 20),
          _slot(
            1,
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                // The frame sets the address row in a pale pink pill. Row 141.
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: AppColors.primaryTint,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Icon(
                  Icons.place_outlined,
                  size: 16,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 6),
                Text(
                  _address ?? 'Set your location',
                  style: AppTextStyles.meta.copyWith(
                    color: _address == null ? AppColors.primary : AppColors.inkSoft,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 18,
                  color: AppColors.inkSoft,
                ),
              ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          _slot(
            2,
            SearchField(
              // The home frame draws a rounded rectangle of radius 16 with no
              // stroke; the field used to be 12 with a hairline. Row 140.
              radius: 16,
              showBorder: false,
              hint: 'Search coffee, cakes, donuts...',
              onChanged: (String value) => setState(() => _query = value),
              onFilter: () => _openFilter(),
            ),
          ),
          // The frame leaves 43 between the field and the banner. Row 142.
          if (_loading || forcedState('home') == 'loading')
            const Padding(
              padding: EdgeInsets.only(top: 46),
              // The header stays; only what sits under it waits. Row 143.
              // Each block is the size and radius of the component it stands
              // in for, so the swap does not jump when the data lands.
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  _SkeletonBlock(height: 183, radius: 20),
                  SizedBox(height: 30),
                  _SkeletonBlock(width: 110, height: 22, radius: 6),
                  SizedBox(height: 28),
                  // The real rail scrolls and its fourth card sits just past
                  // the margin, so the skeleton scrolls the same way rather
                  // than overflowing.
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: NeverScrollableScrollPhysics(),
                    child: Row(
                      children: <Widget>[
                        _SkeletonBlock(width: 73, height: 73, radius: 22),
                        SizedBox(width: 20),
                        _SkeletonBlock(width: 73, height: 73, radius: 22),
                        SizedBox(width: 20),
                        _SkeletonBlock(width: 73, height: 73, radius: 22),
                        SizedBox(width: 20),
                        _SkeletonBlock(width: 73, height: 73, radius: 22),
                      ],
                    ),
                  ),
                  SizedBox(height: 40),
                  _SkeletonBlock(width: 80, height: 22, radius: 6),
                  SizedBox(height: 30),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: NeverScrollableScrollPhysics(),
                    child: Row(
                      children: <Widget>[
                        _SkeletonBlock(width: 110, height: 46, radius: 12),
                        SizedBox(width: 15),
                        _SkeletonBlock(width: 90, height: 46, radius: 12),
                        SizedBox(width: 15),
                        _SkeletonBlock(width: 100, height: 46, radius: 12),
                      ],
                    ),
                  ),
                  SizedBox(height: 30),
                  _SkeletonBlock(width: 150, height: 22, radius: 6),
                  SizedBox(height: 16),
                  Row(
                    children: <Widget>[
                      _SkeletonBlock(width: 169, height: 216, radius: 18),
                      SizedBox(width: 12),
                      _SkeletonBlock(width: 169, height: 216, radius: 18),
                    ],
                  ),
                ],
              ),
            )
          else if (_error)
            Padding(
              padding: const EdgeInsets.only(top: 46),
              child: ErrorRetry(
                message: 'The menu could not be loaded just now.',
                onRetry: _load,
              ),
            )
          else ...<Widget>[
          const SizedBox(height: 46),
          _slot(3, const PromoBanner()),
          const SizedBox(height: 30),
          _slot(
            4,
            SectionHeader(
              title: 'Categories',
              actionLabel: 'See all',
              onAction: () => _openFilter(),
            ),
          ),
          const SizedBox(height: 28),
          _slot(
            5,
            SizedBox(
              // The frame fits four cards across: 73 wide, 20 apart, with the
              // label below the card. Row 141.
              height: 100,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: Catalog.categories.length,
                separatorBuilder: (BuildContext context, int index) =>
                    const SizedBox(width: 20),
                itemBuilder: (BuildContext context, int index) {
                  final CategoryItem category = Catalog.categories[index];
                  return CategorySquareTile(
                    category: category,
                    onTap: () => _openFilter(category: category),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 40),
          _slot(6, const SectionHeader(title: 'Brands')),
          const SizedBox(height: 30),
          _slot(
            7,
            SizedBox(
              // The frame's brand pills are 46 tall and 15 apart. Row 141.
              height: 46,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: Catalog.brands.length,
                separatorBuilder: (BuildContext context, int index) =>
                    const SizedBox(width: 15),
                itemBuilder: (BuildContext context, int index) {
                  final Brand brand = Catalog.brands[index];
                  return BrandChip(
                    brand: brand,
                    onTap: () => _openFilter(brand: brand),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 22),
          _slot(
            8,
            SectionHeader(
              // The frame draws no item count under this heading. Row 141.
              title: 'Popular right now',
            ),
          ),
          const SizedBox(height: 12),
          if (products.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 28),
              child: Column(
                children: <Widget>[
                  const Icon(
                    Icons.search_off_rounded,
                    size: 34,
                    color: AppColors.muted,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Nothing matches "$_query"',
                    style: AppTextStyles.cardTitle,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Try a brand name, or browse the categories above.',
                    style: AppTextStyles.meta,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: products.length,
              // A fixed extent rather than an aspect ratio: the card's own
              // layout needs a bounded height, and a ratio leaves it unbounded
              // when the grid is asked to shrink-wrap. Row 146.
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                mainAxisExtent: 217,
              ),
              itemBuilder: (BuildContext context, int index) {
                final Product product = products[index];
                return FadeSlideIn(
                  key: ValueKey<String>(product.id),
                  delay: AppMotion.staggerAt(index + 9),
                  offset: 18,
                  child: ProductCard(
                    product: product,
                    badgeLabel: _categoryLabel(product),
                    showBrandLine: false,
                    onTap: () => _openProduct(product),
                    onAdd: () => _addToCart(product),
                  ),
                );
              },
            ),
          const SizedBox(height: 18),
          _slot(
            10,
            _RestaurantsTeaser(
              onTap: () =>
                  Navigator.of(context).pushNamed(AppRoutes.restaurants),
            ),
          ),
          ],
        ],
      ),
    );
  }
}

/// A grey block standing in for content that has not arrived.
class _SkeletonBlock extends StatelessWidget {
  const _SkeletonBlock({
    required this.height,
    this.width = double.infinity,
    this.radius = 16,
  });

  final double height;
  final double width;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.surfaceSoft,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

class _BellButton extends StatelessWidget {
  const _BellButton({required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Notifications',
      child: GestureDetector(
        onTap: onTap,
        child: Stack(
          clipBehavior: Clip.none,
          children: <Widget>[
            Container(
              // The frame draws the bell in a plain white circle 48 across,
              // no border. Row 141.
              width: 48,
              height: 48,
              decoration: const BoxDecoration(
                color: AppColors.surface,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.notifications_none_rounded,
                size: 22,
                color: AppColors.ink,
              ),
            ),
            // The frame's badge is a plain dot, not a count, and it only
            // appears when there is something unread. Row 141.
            if (count > 0)
              Positioned(
                right: 7,
                top: 7,
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _RestaurantsTeaser extends StatelessWidget {
  const _RestaurantsTeaser({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.ink,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: <Widget>[
            const Icon(Icons.storefront_rounded, size: 26, color: Colors.white),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Browse all restaurants',
                    style: AppTextStyles.cardTitle.copyWith(
                      color: Colors.white,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_rounded,
              color: Colors.white,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}
