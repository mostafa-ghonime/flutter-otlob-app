import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/design_system/components/focus_ring.dart';
import 'package:otlob_app/design_system/tokens/radius.dart';
import 'package:otlob_app/dev/state_harness.dart';
import 'package:otlob_app/features/product/product_providers.dart';
import 'package:otlob_app/models/option_group.dart';
import 'package:otlob_app/models/product.dart';
import 'package:otlob_app/motion/app_motion.dart';
import 'package:otlob_app/router/router_extensions.dart';
import 'package:otlob_app/state/cart_actions.dart';
import 'package:otlob_app/state/favourites_providers.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';
import 'package:otlob_app/widgets/meta_chip.dart';
import 'package:otlob_app/utils/currency.dart';
import 'package:otlob_app/widgets/error_retry.dart';
import 'package:otlob_app/widgets/fade_slide_in.dart';
import 'package:otlob_app/widgets/hero_image.dart';
import 'package:otlob_app/widgets/lift_fade_in.dart';
import 'package:otlob_app/widgets/option_group_view.dart';
import 'package:otlob_app/widgets/otlob_snack.dart';
import 'package:otlob_app/widgets/cart_flight.dart';
import 'package:otlob_app/widgets/primary_button.dart';
import 'package:otlob_app/widgets/qty_stepper.dart';
import 'package:otlob_app/widgets/rating_badge.dart';

/// Product page. The design draws two versions of it, with and without the
/// option groups; this one screen handles both, because the groups are simply
/// absent when the product has none.
class ProductDetailsScreen extends ConsumerStatefulWidget {
  const ProductDetailsScreen({required this.product, super.key});

  final Product product;

  @override
  ConsumerState<ProductDetailsScreen> createState() =>
      _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends ConsumerState<ProductDetailsScreen> {
  final TextEditingController _instructions = TextEditingController();
  final Map<String, String> _selected = <String, String>{};
  int _quantity = 1;

  @override
  void initState() {
    super.initState();
    for (final group in widget.product.optionGroups) {
      _selected[group.id] = group.defaultOption.id;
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
        group.options.firstWhere((option) => option.id == _selected[group.id]),
    ];
  }

  /// What the add control is saying. The cart takes the dish at the tap, but
  /// the control is not allowed to say the dish arrived until it has: while
  /// the disc is in the air it says `Adding`, and it says `Added` only when
  /// the disc lands. A confirmation that runs ahead of the arrival is the
  /// one detail that gives the whole movement away.
  _AddStage _stage = _AddStage.idle;

  num get _unitPrice =>
      widget.product.price +
      _selectedOptions.fold<num>(0, (sum, option) => sum + option.extraPrice);

  num get _total => _unitPrice * _quantity;

  /// Where the add button is, so the thing that flies to the cart leaves from
  /// the control the reader actually pressed.
  final GlobalKey _addKey = GlobalKey();

  Future<void> _addToCart() async {
    if (_stage != _AddStage.idle) {
      return;
    }
    setState(() => _stage = _AddStage.adding);
    final Offset? from = _addButtonCentre();
    final added = await addProductToCart(
      context,
      ref,
      widget.product,
      quantity: _quantity,
      options: _selectedOptions,
    );
    if (!mounted) {
      return;
    }
    if (!added) {
      setState(() => _stage = _AddStage.idle);
      return;
    }
    // The tap is honest about what has happened: the dish is on its way, not
    // in the cart. The copy says so, and it says so on the screen the reader
    // is looking at, then on the one they land on.
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        OtlobSnack.message('Adding ${widget.product.name} to cart'),
      );
    if (from != null) {
      unawaited(CartFlight.launch(context, from: from));
    }
    // The disc's own duration: the word changes when the thing lands, not on
    // a timer of its own.
    await Future<void>.delayed(
      AppMotion.of(context, AppMotion.page),
    );
    if (!mounted) {
      return;
    }
    setState(() => _stage = _AddStage.added);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        // Floating, and clear of the bottom bar: a snackbar pinned to the
        // bottom sits exactly on top of the next screen's primary button and
        // swallows the tap for as long as it lives.
        OtlobSnack.message('${widget.product.name} added'),
      );
    context.popIfPossible();
  }

  Offset? _addButtonCentre() {
    final RenderObject? box = _addKey.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.hasSize) {
      return null;
    }
    return box.localToGlobal(box.size.center(Offset.zero));
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;

    final details = ref.watch(productDetailsProvider(product.id));
    final failed =
        details.hasError ||
        details.value?.isFailure == true ||
        forcedState('product') == 'error';
    if (details.isLoading || forcedState('product') == 'loading') {
      return const _ProductDetailsSkeleton();
    }
    if (failed) {
      return Scaffold(
        backgroundColor: AppColors.surfaceAlt,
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
          subject: product.name,
          message: 'This product could not be loaded just now.',
          onRetry: () => ref.invalidate(productDetailsProvider(product.id)),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.surfaceAlt,
      body: ListView(
        // Room at the foot for the sticky cart bar, which is drawn over the
        // list: without it the last thing on the page, the allergy sentence,
        // sat behind the bar and could not be read.
        padding: const EdgeInsets.only(bottom: 96),
        children: <Widget>[
          HeroImage(
            heroTag: 'product-image-${product.id}',
            icon: product.icon,
            tint: product.tint,
            imageAsset: product.imageAsset,
            height: 240,
            tags: product.tags,
            isFavourite: ref
                .watch(favouritesProvider)
                .isFavouriteProduct(product.id),
            onBack: () => context.popIfPossible(),
            onFavourite: () =>
                ref.read(favouritesProvider).toggleProduct(product.id),
            onShare: () => ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                OtlobSnack.message('Sharing is not part of this build.'),
              ),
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
                  Text(
                    product.name,
                    style: AppTextStyles.screenTitle.copyWith(fontSize: 22),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      Flexible(
                        child: Text(
                          formatEgp(_unitPrice),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.price.copyWith(
                            fontSize: 20,
                            color: AppColors.primaryStrong,
                          ),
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
                  const Text('ABOUT THIS ITEM', style: AppTextStyles.label),
                  const SizedBox(height: 7),
                  Text(
                    product.description,
                    style: AppTextStyles.body.copyWith(
                      color: AppColors.mutedBlue,
                    ),
                  ),
                  const SizedBox(height: 22),
                  for (final OptionGroup group in product.optionGroups)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 18),
                      child: OptionGroupView(
                        group: group,
                        selectedOptionId: _selected[group.id]!,
                        onSelected: (option) =>
                            setState(() => _selected[group.id] = option.id),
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
                        const Icon(
                          Icons.info_outline_rounded,
                          size: 16,
                          color: AppColors.muted,
                        ),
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
                  const SizedBox(height: 14),
                  const Row(
                    children: <Widget>[
                      Flexible(
                        child: Text(
                          'Special instructions',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.cardTitle,
                        ),
                      ),
                      SizedBox(width: 8),
                      MetaChip('Freeform'),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _instructions,
                    maxLines: 3,
                    style: AppTextStyles.body.copyWith(color: AppColors.ink),
                    decoration: const InputDecoration(
                      // Neutral on purpose: this page is the same for a coffee,
                      // a cake and a burger, and "no onions" on a caramel
                      // frappuccino is the kind of detail that tells a person
                      // the app was not looked at.
                      hintText: 'Anything the kitchen should know?',
                    ),
                  ),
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
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(top: BorderSide(color: AppColors.line)),
            ),
            child: Row(
              children: <Widget>[
                QtyStepper(
                  quantity: _quantity,
                  canDecrement: _quantity > 1,
                  onDecrement: () {
                    if (_quantity > 1) {
                      setState(() => _quantity--);
                    }
                  },
                  onIncrement: () => setState(() => _quantity++),
                ),
                const SizedBox(width: 12),
                Expanded(
                  key: _addKey,
                  child: AnimatedSwitcher(
                    duration: AppMotion.of(context, AppMotion.base),
                    switchInCurve: AppMotion.enter,
                    switchOutCurve: AppMotion.exit,
                    child: _stage != _AddStage.idle
                        ? Container(
                            key: ValueKey<String>(_stage.name),
                            height: 54,
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(
                                OtlobRadius.field,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: <Widget>[
                                if (_stage == _AddStage.added) ...<Widget>[
                                  const Icon(
                                    Icons.check_rounded,
                                    size: 20,
                                    color: Colors.white,
                                  ),
                                  const SizedBox(width: 8),
                                ],
                                Text(
                                  _stage == _AddStage.added
                                      ? 'Added'
                                      : 'Adding',
                                  style: const TextStyle(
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
      backgroundColor: AppColors.surfaceAlt,
      body: ListView(
        // Room at the foot for the sticky cart bar, which is drawn over the
        // list: without it the last thing on the page, the allergy sentence,
        // sat behind the bar and could not be read.
        padding: const EdgeInsets.only(bottom: 96),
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

/// The add control's three states. The cart takes the dish on the first one;
/// the words follow the disc, not the tap.
enum _AddStage { idle, adding, added }
