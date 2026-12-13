import 'package:flutter/material.dart';

import '../../app.dart';
import '../../models/option_group.dart';
import '../../models/product.dart';
import '../../motion/app_motion.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../utils/currency.dart';
import '../../dev/state_harness.dart';
import '../../widgets/error_retry.dart';
import '../../widgets/fade_slide_in.dart';
import '../../widgets/hero_image.dart';
import '../../widgets/option_group_view.dart';
import '../../widgets/lift_fade_in.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/qty_stepper.dart';
import '../../widgets/rating_badge.dart';

/// Product page. The design draws two versions of it, with and without the
/// option groups; this one screen handles both, because the groups are simply
/// absent when the product has none.
class ProductDetailsScreen extends StatefulWidget {
  const ProductDetailsScreen({required this.product, super.key});

  final Product product;

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  final TextEditingController _instructions = TextEditingController();
  bool _loading = true;
  bool _error = false;
  final Map<String, String> _selected = <String, String>{};
  int _quantity = 1;
  bool _favourite = false;

  @override
  void initState() {
    super.initState();
    for (final OptionGroup group in widget.product.optionGroups) {
      _selected[group.id] = group.defaultOption.id;
    }
    _loadDetails();
  }

  /// A product page in a real app fetches the options and the price before it
  /// can be ordered. The catalog is local here, so this stands in for that
  /// fetch, including its failure. Row 144.
  Future<void> _loadDetails() async {
    setState(() {
      _loading = true;
      _error = false;
    });
    try {
      if (forcedState('product') == 'error') {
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

  @override
  void dispose() {
    _instructions.dispose();
    super.dispose();
  }

  List<ProductOption> get _selectedOptions {
    return <ProductOption>[
      for (final OptionGroup group in widget.product.optionGroups)
        group.options.firstWhere((ProductOption option) => option.id == _selected[group.id]),
    ];
  }

  bool _added = false;

  num get _unitPrice =>
      widget.product.price +
      _selectedOptions.fold<num>(0, (num sum, ProductOption option) => sum + option.extraPrice);

  num get _total => _unitPrice * _quantity;

  Future<void> _addToCart() async {
    CartScope.of(context).add(
      widget.product,
      quantity: _quantity,
      options: _selectedOptions,
    );
    setState(() => _added = true);
    await Future<void>.delayed(AppMotion.of(context, const Duration(milliseconds: 520)));
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('${widget.product.name} added to cart')));
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final Product product = widget.product;

    if (_loading || forcedState('product') == 'loading') {
      return const _ProductDetailsSkeleton();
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
          message: 'This product could not be loaded just now.',
          onRetry: _loadDetails,
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: ListView(
        padding: EdgeInsets.zero,
        children: <Widget>[
          HeroImage(
            heroTag: 'product-image-${product.id}',
            icon: product.icon,
            tint: product.tint,
            imageAsset: product.imageAsset,
            height: 240,
            tags: product.tags,
            isFavourite: _favourite,
            onBack: () => Navigator.of(context).maybePop(),
            onFavourite: () => setState(() => _favourite = !_favourite),
            onShare: () => ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(const SnackBar(content: Text('Sharing is not part of this build.'))),
          ),
          FadeSlideIn(
            delay: AppMotion.staggerAt(1),
            child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    RatingBadge(rating: product.rating ?? 4.5),
                    if (product.reviewCount != null) ...<Widget>[
                      const SizedBox(width: 6),
                      Text(
                        '(${product.reviewCount} reviews)',
                        style: AppTextStyles.meta.copyWith(fontSize: 11.5),
                      ),
                    ],
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '· ${product.brand}',
                        style: AppTextStyles.meta.copyWith(
                          color: AppColors.inkSoft,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(product.name, style: AppTextStyles.screenTitle.copyWith(fontSize: 22)),
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    Text(
                      formatEgp(_unitPrice),
                      style: AppTextStyles.price.copyWith(
                        fontSize: 20,
                        color: AppColors.primary,
                      ),
                    ),
                    if (product.isDiscounted) ...<Widget>[
                      const SizedBox(width: 10),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 2),
                        child: Text(
                          formatEgp(product.oldPrice!),
                          style: AppTextStyles.meta.copyWith(
                            fontSize: 13,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 18),
                Text('ABOUT THIS ITEM', style: AppTextStyles.label),
                const SizedBox(height: 7),
                Text(product.description, style: AppTextStyles.body.copyWith(color: AppColors.mutedBlue)),
                const SizedBox(height: 22),
                for (final OptionGroup group in product.optionGroups)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 18),
                    child: OptionGroupView(
                      group: group,
                      selectedOptionId: _selected[group.id]!,
                      onSelected: (ProductOption option) =>
                          setState(() => _selected[group.id] = option.id),
                    ),
                  ),
                Row(
                  children: <Widget>[
                    Flexible(
                      child: Text(
                        'Special instructions',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.cardTitle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'Freeform',
                        style: AppTextStyles.meta.copyWith(
                          fontSize: 9.5,
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _instructions,
                  maxLines: 3,
                  style: AppTextStyles.body.copyWith(color: AppColors.ink),
                  decoration: const InputDecoration(
                    hintText:
                        'e.g. No onions, sauce on the side, extra crispy edges...',
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceAlt,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: <Widget>[
                      const Icon(Icons.info_outline_rounded, size: 16, color: AppColors.muted),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Allergies? Call the kitchen after you place the order.',
                          style: AppTextStyles.meta.copyWith(fontSize: 11.5),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 110),
              ],
            ),
          ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: LiftFadeIn(
          child: Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            border: const Border(top: BorderSide(color: AppColors.line)),
          ),
          child: Row(
            children: <Widget>[
              QtyStepper(
                quantity: _quantity,
                onDecrement: () {
                  if (_quantity > 1) {
                    setState(() => _quantity--);
                  }
                },
                onIncrement: () => setState(() => _quantity++),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AnimatedSwitcher(
                  duration: AppMotion.of(context, AppMotion.base),
                  switchInCurve: AppMotion.enter,
                  switchOutCurve: AppMotion.exit,
                  child: _added
                      ? Container(
                          key: const ValueKey<String>('added'),
                          height: 54,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: <Widget>[
                              Icon(Icons.check_rounded, size: 20, color: Colors.white),
                              SizedBox(width: 8),
                              Text(
                                'Added',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        )
                      : PrimaryButton(
                          key: const ValueKey<String>('add'),
                          label: 'Add to cart',
                          trailingLabel: formatEgp(_total),
                          onPressed: _addToCart,
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }
}

/// The product page while its details are still arriving.
class _ProductDetailsSkeleton extends StatelessWidget {
  const _ProductDetailsSkeleton();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: ListView(
        padding: EdgeInsets.zero,
        children: <Widget>[
          Container(height: 240, color: AppColors.surfaceSoft),
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 18, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                _Bar(width: 120, height: 22),
                SizedBox(height: 12),
                _Bar(width: 220, height: 26),
                SizedBox(height: 10),
                _Bar(width: 160, height: 16),
                SizedBox(height: 26),
                _Bar(width: double.infinity, height: 96, radius: 18),
                SizedBox(height: 18),
                _Bar(width: double.infinity, height: 96, radius: 18),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.width, required this.height, this.radius = 10});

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
