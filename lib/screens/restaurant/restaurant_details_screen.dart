import 'package:flutter/material.dart';

import '../../app.dart';
import '../../data/catalog.dart';
import '../../models/product.dart';
import '../../motion/app_motion.dart';
import '../../models/restaurant.dart';
import '../../routes.dart';
import '../../dev/state_harness.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../utils/currency.dart';
import '../../widgets/error_retry.dart';
import '../../widgets/hero_image.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/product_thumb.dart';
import '../../widgets/rating_badge.dart';
import '../../widgets/fade_slide_in.dart';
import '../../widgets/section_header.dart';

/// Restaurant menu with the floating cart summary the design draws at the
/// bottom of the page.
class RestaurantDetailsScreen extends StatefulWidget {
  const RestaurantDetailsScreen({required this.restaurant, super.key});

  final Restaurant restaurant;

  @override
  State<RestaurantDetailsScreen> createState() => _RestaurantDetailsScreenState();
}

String _thousands(int value) {
  final String digits = value.toString();
  final StringBuffer out = StringBuffer();
  for (int i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) {
      out.write(',');
    }
    out.write(digits[i]);
  }
  return out.toString();
}

class _RestaurantDetailsScreenState extends State<RestaurantDetailsScreen> {
  static const List<String> _tabs = <String>['Popular', 'Burgers', 'Meals', 'Chicken'];

  final Map<String, int> _basket = <String, int>{'truffle-smash': 1, 'caramel-shake': 1};
  final ScrollController _scroll = ScrollController();
  bool _loading = true;
  bool _error = false;
  bool _headerUp = false;
  int _tabIndex = 0;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    _loadMenu();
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

  /// The header comes up once the cover has left the top of the screen, and
  /// goes away when the cover comes back, so both directions read the same.
  void _onScroll() {
    final bool up = _scroll.hasClients && _scroll.offset > 168;
    if (up != _headerUp) {
      setState(() => _headerUp = up);
    }
  }

  @override
  void dispose() {
    _scroll
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }
  bool _favourite = false;

  List<Product> get _menu => Catalog.burgerHouseMenu;

  num get _subtotal {
    return _basket.entries.fold<num>(0, (num sum, MapEntry<String, int> entry) {
      final Product product = _menu.firstWhere((Product item) => item.id == entry.key);
      return sum + product.price * entry.value;
    });
  }

  int get _itemCount => _basket.values.fold<int>(0, (int sum, int value) => sum + value);

  void _add(Product product) {
    setState(() => _basket[product.id] = (_basket[product.id] ?? 0) + 1);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('${product.name} added to your order')));
  }

  void _viewCart() {
    for (final MapEntry<String, int> entry in _basket.entries) {
      final Product product = _menu.firstWhere((Product item) => item.id == entry.key);
      CartScope.of(context).add(product, quantity: entry.value);
    }
    setState(_basket.clear);
    Navigator.of(context).pushNamed(AppRoutes.cart);
  }

  @override
  Widget build(BuildContext context) {
    final Restaurant restaurant = widget.restaurant;

    if (_loading || forcedState('restaurant') == 'loading') {
      return Scaffold(
        backgroundColor: AppColors.surface,
        body: ListView(
          padding: EdgeInsets.zero,
          children: <Widget>[
            Container(height: 210, color: AppColors.surfaceSoft),
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 18, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  _MenuBar(width: 190, height: 26),
                  SizedBox(height: 12),
                  _MenuBar(width: 240, height: 16),
                  SizedBox(height: 26),
                  _MenuBar(width: double.infinity, height: 40, radius: 12),
                  SizedBox(height: 20),
                  _MenuBar(width: double.infinity, height: 96, radius: 18),
                  SizedBox(height: 16),
                  _MenuBar(width: double.infinity, height: 96, radius: 18),
                ],
              ),
            ),
          ],
        ),
      );
    }
    if (_error) {
      return Scaffold(
        backgroundColor: AppColors.surface,
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            tooltip: 'Back',
            onPressed: () => Navigator.of(context).maybePop(),
          ),
        ),
        body: ErrorRetry(
          message: 'This restaurant could not be loaded just now.',
          onRetry: _loadMenu,
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Stack(
        children: <Widget>[
          ListView(
            controller: _scroll,
            padding: EdgeInsets.zero,
            children: <Widget>[
          HeroImage(
            icon: restaurant.icon,
            tint: restaurant.tint,
            imageAsset: restaurant.imageAsset,
            height: 210,
            isFavourite: _favourite,
            onBack: () => Navigator.of(context).maybePop(),
            onFavourite: () => setState(() => _favourite = !_favourite),
            onShare: () => ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(const SnackBar(content: Text('Sharing is not part of this build.'))),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        restaurant.name,
                        style: AppTextStyles.screenTitle.copyWith(fontSize: 22),
                      ),
                    ),
                    RatingBadge(rating: restaurant.rating),
                    const SizedBox(width: 6),
                    Text(
                      '(${_thousands(restaurant.reviews)})',
                      style: AppTextStyles.meta.copyWith(fontSize: 12),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  restaurant.tags.join(' • '),
                  style: AppTextStyles.meta,
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    _Fact(icon: Icons.schedule_rounded, text: restaurant.deliveryTime),
                    _Fact(
                      icon: Icons.delivery_dining_rounded,
                      text: restaurant.deliveryFee == 0
                          ? 'Free delivery'
                          : '${formatEgp(restaurant.deliveryFee)} delivery',
                    ),
                    _Fact(
                      icon: Icons.shopping_basket_outlined,
                      text: 'Min. ${formatEgp(restaurant.minimumOrder)}',
                    ),
                    _Fact(icon: Icons.circle, text: restaurant.hours, small: true),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  restaurant.description,
                  style: AppTextStyles.body.copyWith(color: AppColors.mutedBlue),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.primaryTint,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
                  ),
                  child: Row(
                    children: <Widget>[
                      const Icon(Icons.local_offer_rounded, size: 18, color: AppColors.primary),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'Use code BITE10',
                              style: AppTextStyles.cardTitle.copyWith(
                                fontSize: 13,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '10% off your entire order',
                              style: AppTextStyles.meta.copyWith(fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: () => ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(const SnackBar(content: Text('BITE10 applied at checkout.'))),
                        style: TextButton.styleFrom(foregroundColor: AppColors.primary),
                        child: Text('Apply', style: AppTextStyles.meta.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        )),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  height: 38,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _tabs.length,
                    separatorBuilder: (BuildContext context, int index) => const SizedBox(width: 8),
                    itemBuilder: (BuildContext context, int index) {
                      final bool selected = index == _tabIndex;
                      return GestureDetector(
                        onTap: () => setState(() => _tabIndex = index),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: selected ? AppColors.primary : AppColors.surface,
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(
                              color: selected ? AppColors.primary : AppColors.line,
                            ),
                          ),
                          child: Text(
                            _tabs[index],
                            style: AppTextStyles.meta.copyWith(
                              color: selected ? Colors.white : AppColors.inkSoft,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 18),
                const SectionHeader(title: 'Popular Items', subtitle: '4 curated dishes'),
                const SizedBox(height: 10),
                for (int i = 0; i < _menu.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    // Menu rows arrive on the app's 55ms step. Row 160.
                    child: FadeSlideIn(
                      delay: AppMotion.staggerAt(i),
                      child: _MenuRow(
                        product: _menu[i],
                        quantity: _basket[_menu[i].id] ?? 0,
                        onAdd: () => _add(_menu[i]),
                      ),
                    ),
                  ),
                const SizedBox(height: 150),
              ],
            ),
          ),
            ],
          ),
          _ScrollHeader(
            visible: _headerUp,
            title: restaurant.name,
            onBack: () => Navigator.of(context).maybePop(),
          ),
        ],
      ),
      bottomNavigationBar: _itemCount == 0
          ? null
          : SafeArea(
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
                    Row(
                      children: <Widget>[
                        Text(
                          'Your cart',
                          style: AppTextStyles.cardTitle.copyWith(color: Colors.white, fontSize: 14),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '$_itemCount ${_itemCount == 1 ? 'item' : 'items'}',
                          style: AppTextStyles.meta.copyWith(
                            color: Colors.white.withValues(alpha: 0.7),
                            fontSize: 11.5,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          formatEgp(_subtotal),
                          style: AppTextStyles.price.copyWith(color: Colors.white, fontSize: 15),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            'Delivery ${formatEgp(restaurant.deliveryFee)} · Total '
                            '${formatEgp(_subtotal + restaurant.deliveryFee)}',
                            style: AppTextStyles.meta.copyWith(
                              color: Colors.white.withValues(alpha: 0.8),
                              fontSize: 11.5,
                            ),
                          ),
                        ),
                        SizedBox(
                          width: 140,
                          child: PrimaryButton(label: 'View Cart', onPressed: _viewCart),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.icon, required this.text, this.small = false});

  final IconData icon;
  final String text;
  final bool small;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surfaceSoft,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: small ? 7 : 13, color: AppColors.success),
          const SizedBox(width: 5),
          Text(text, style: AppTextStyles.meta.copyWith(fontSize: 11)),
        ],
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({required this.product, required this.quantity, required this.onAdd});

  final Product product;
  final int quantity;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: <Widget>[
          ProductThumb(icon: product.icon, tint: product.tint, size: 56),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.cardTitle.copyWith(fontSize: 13.5),
                ),
                const SizedBox(height: 2),
                Text(
                  product.description,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.meta.copyWith(fontSize: 11),
                ),
                const SizedBox(height: 6),
                Text(formatEgp(product.price), style: AppTextStyles.price.copyWith(fontSize: 13)),
              ],
            ),
          ),
          Semantics(
            button: true,
            label: 'Add ${product.name}',
            child: GestureDetector(
              onTap: onAdd,
              child: Container(
                width: 30,
                height: 30,
                decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                child: Icon(
                  quantity > 0 ? Icons.check_rounded : Icons.add_rounded,
                  size: 18,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The bar that comes up as the cover scrolls away. Its height is fixed, so
/// nothing under it shifts when it arrives.
class _ScrollHeader extends StatelessWidget {
  const _ScrollHeader({
    required this.visible,
    required this.title,
    required this.onBack,
  });

  final bool visible;
  final String title;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: IgnorePointer(
        ignoring: !visible,
        child: AnimatedOpacity(
          opacity: visible ? 1 : 0,
          duration: AppMotion.of(context, AppMotion.fast),
          curve: AppMotion.enter,
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: AppColors.ink.withValues(alpha: 0.08),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: SafeArea(
              bottom: false,
              child: SizedBox(
                height: 56,
                child: Row(
                  children: <Widget>[
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: onBack,
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: const BoxDecoration(
                          color: AppColors.surfaceSoft,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.arrow_back_rounded, size: 19, color: AppColors.ink),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.cardTitle.copyWith(fontSize: 16),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MenuBar extends StatelessWidget {
  const _MenuBar({required this.width, required this.height, this.radius = 10});

  final double width;
  final double height;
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
